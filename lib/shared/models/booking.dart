import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/account.dart';
import 'package:tripquickly/shared/models/hotel_details.dart';
import 'package:tripquickly/shared/models/listing.dart';

enum BookingStatus {
  confirmed('Confirmed'),

  /// Reserved, with nothing paid yet.
  onHold('Payment pending'),
  completed('Completed'),
  cancelled('Cancelled');

  const BookingStatus(this.label);

  final String label;
}

class PriceBreakdown {
  const PriceBreakdown({
    required this.base,
    required this.discount,
    required this.taxes,
    required this.coins,
    this.extras = 0,
  });

  final int base;
  final int discount;

  /// Things added to a stay, before tax.
  final int extras;

  /// Added on top. Zero for packages, whose price already includes taxes.
  final int taxes;
  final int coins;

  int get total => base - discount + extras + taxes;

  /// What is left to pay in money after TQ Coins.
  int get payable => total - coins;
}

/// Money received for a booking.
class Payment {
  const Payment({
    required this.amount,
    required this.on,
    this.method = 'Online',
  });

  final int amount;
  final DateTime on;

  /// Such as "UPI" or "Debit Card".
  /// TODO(backend): Razorpay tells which one was used.
  final String method;
}

class Booking {
  const Booking({
    required this.id,
    required this.listing,
    required this.start,
    required this.end,
    required this.bookedOn,
    required this.adults,
    required this.children,
    required this.travellers,
    required this.price,
    this.payments = const [],
    this.rooms = 0,
    this.room,
    this.extras = const {},
    this.isCancelled = false,
    this.refund = 0,
  });

  final String id;
  final Listing listing;
  final DateTime start;
  final DateTime end;
  final DateTime bookedOn;
  final int adults;
  final int children;
  final List<Traveller> travellers;
  final PriceBreakdown price;

  /// The first one comes first.
  final List<Payment> payments;
  final int rooms;
  final RoomType? room;
  final Map<StayExtra, int> extras;
  final bool isCancelled;

  /// Credited as TQ Coins when cancelled.
  final int refund;

  bool get isPackage => listing.kind == ListingKind.package;

  /// Money paid so far, without TQ Coins.
  int get paid => payments.fold(0, (sum, payment) => sum + payment.amount);

  /// Whether to show the four payments: a package that is not paid at once.
  bool get hasPlan =>
      isPackage &&
      !isCancelled &&
      price.payable > 0 &&
      (balance > 0 || payments.length > 1);

  int get balance => price.payable - paid;

  BookingStatus statusOn(DateTime today) {
    if (isCancelled) return BookingStatus.cancelled;
    if (end.isBefore(today.dateOnly)) return BookingStatus.completed;
    if (paid == 0 && price.payable > 0) return BookingStatus.onHold;
    return BookingStatus.confirmed;
  }

  BookingStatus get status => statusOn(DateTime.now());

  bool get canCancel => !isCancelled && DateTime.now().dateOnly.isBefore(start);

  Booking copyWith({List<Payment>? payments, bool? isCancelled, int? refund}) =>
      Booking(
        id: id,
        listing: listing,
        start: start,
        end: end,
        bookedOn: bookedOn,
        adults: adults,
        children: children,
        travellers: travellers,
        price: price,
        payments: payments ?? this.payments,
        rooms: rooms,
        room: room,
        extras: extras,
        isCancelled: isCancelled ?? this.isCancelled,
        refund: refund ?? this.refund,
      );
}
