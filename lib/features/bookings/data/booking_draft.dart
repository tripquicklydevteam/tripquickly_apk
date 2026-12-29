import 'dart:math';

import 'package:tripquickly/features/bookings/data/booking_rules.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/account.dart';
import 'package:tripquickly/shared/models/booking.dart';
import 'package:tripquickly/shared/models/hotel_details.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/models/trip_plan.dart';

/// The booking being filled in, passed from step to step.
class BookingDraft {
  /// Starts with the dates and guests of [trip], when they were searched for.
  BookingDraft(this.listing, {this.room, TripPlan? trip}) {
    if (trip == null) return;
    start = trip.start.isBefore(earliest) ? earliest : trip.start;
    stayNights = trip.nights;
    adults = trip.adults;
    children = trip.children;
    rooms = trip.rooms;
    if (room case final room?) choose(room);
  }

  final Listing listing;
  RoomType? room;

  /// Changes the room, keeping the guests within the rooms there are.
  void choose(RoomType type) {
    room = type;
    if (rooms > maxRooms) rooms = maxRooms;
    if (adults > maxAdults) adults = maxAdults;
  }

  int get maxRooms => room?.inventory ?? 20;
  int get maxAdults => min(20, maxRooms * BookingRules.adultsPerRoom);

  /// The first day that can be booked. Tickets and hotels for a package need a
  /// little time to arrange.
  DateTime get earliest => DateTime.now().dateOnly.addDays(isPackage ? 3 : 0);

  DateTime? start;
  int stayNights = 1;
  int adults = 2;
  int children = 0;
  int rooms = 1;
  List<Traveller> travellers = [];
  Coupon? coupon;
  bool useCoins = false;

  /// How many of each extra were added.
  Map<StayExtra, int> extras = {};

  int get people => adults + children;
  int get nights => switch (listing) {
    TourPackage(:final nights) => nights,
    Stay() => stayNights,
  };
  DateTime get end => start!.addDays(nights);
  bool get isPackage => listing is TourPackage;
  int get minRooms => (adults / BookingRules.adultsPerRoom).ceil();

  int get base => switch (listing) {
    TourPackage(:final price) => price * people,
    Stay(:final price) => _nightly(price) * rooms,
  };

  /// One room for the whole stay. Weekend nights can cost more.
  int _nightly(int fallback) {
    final (room, start) = (this.room, this.start);
    if (room == null || start == null) {
      return (room?.price ?? fallback) * nights;
    }
    return [for (var i = 0; i < nights; i++) room.priceOn(start.addDays(i))]
        .fold(0, (sum, price) => sum + price);
  }

  /// Whether every night costs the same.
  bool get hasOnePrice => room == null || base == room!.price * nights * rooms;

  int get taxPercent => switch (listing) {
    Stay(:final taxPercent?) => taxPercent,
    _ => BookingRules.stayTaxPercent,
  };

  int amountOf(StayExtra extra) =>
      extra.price *
      extra.charge.units(nights: nights, guests: people, rooms: rooms) *
      (extras[extra] ?? 0);

  int get extrasTotal =>
      extras.keys.fold(0, (sum, extra) => sum + amountOf(extra));

  /// [balance] is the number of TQ Coins in the wallet.
  PriceBreakdown price({required int balance}) {
    final offer = coupon;
    final discount = offer != null && base >= offer.minimum ? offer.amount : 0;
    final taxes = isPackage
        ? 0
        : extras.keys.fold(
            ((base - discount) * taxPercent / 100).round(),
            (sum, extra) =>
                sum + (amountOf(extra) * extra.taxPercent / 100).round(),
          );
    // Coupons are for the room only.
    final total = base - discount + extrasTotal + taxes;
    return PriceBreakdown(
      base: base,
      discount: discount,
      extras: extrasTotal,
      taxes: taxes,
      coins: useCoins ? (balance < total ? balance : total) : 0,
    );
  }
}
