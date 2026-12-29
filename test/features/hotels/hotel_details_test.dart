import 'package:flutter_test/flutter_test.dart';
import 'package:tripquickly/features/bookings/data/booking_draft.dart';
import 'package:tripquickly/features/bookings/data/booking_rules.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/hotel_details.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/services/sample_hotel_response.dart';

void main() {
  final stay = stayFromJson(sampleHotelResponse, destination: 'Kashmir');
  final details = stay.details!;

  test('the hotel response is read', () {
    expect(stay.area, 'Dal Lake, Srinagar');
    expect(stay.price, 9500);
    expect(stay.taxPercent, 18);
    expect(stay.discountPercent, 0);
    expect(stay.amenities, hasLength(7));
    expect(details.shortDescription, startsWith('A heritage property'));
    expect(details.description, [
      'Lake-facing rooms · Complimentary shikara ride · Kashmiri wazwan dinner.',
      'Demo hotel.',
    ]);
    expect(details.whatsapp, '+91 90000 01002');
    expect(details.rooms.map((room) => room.totalRooms), [10, 3]);
    expect(stay.rooms.first.acLabel, 'AC');
    expect((details.checkIn, details.checkOut), ('1:00 PM', '11:00 AM'));
    expect(details.nearby.first.distance, '4 km');
    expect(details.rules, hasLength(6));
    expect(details.starCounts, {1: 0, 2: 0, 3: 0, 4: 1, 5: 1});
    expect(stay.rooms.map((plan) => plan.name), [
      'Lake View Room, Room only',
      'Lake View Room, With breakfast',
      'Royal Suite, Room only',
      'Royal Suite, With breakfast',
    ]);
    expect(stay.rooms.first.payment, StayPayment.atHotel);
    expect(stay.rooms.last.payment, StayPayment.online);
  });

  test('parts that are missing are left out', () {
    final bare = stayFromJson(const <String, dynamic>{
      'slug': 'bare',
      'name': 'Bare',
      'rooms': [
        <String, dynamic>{
          'name': 'Room',
          'offers': [
            <String, dynamic>{'name': 'Room only', 'fromPerNight': 1000},
          ],
        },
      ],
    }, destination: 'Goa');
    expect(bare.price, 1000);
    expect(bare.details!.extras, isEmpty);
    expect(bare.details!.checkIn, isNull);
    expect(bare.rooms.single.freeCancelDays, isNull);
  });

  test('no more rooms can be booked than there are', () {
    final draft = BookingDraft(stay, room: stay.rooms.first)
      ..adults = 14
      ..rooms = 7
      // Of which there are only three.
      ..choose(stay.rooms.last);
    expect((draft.rooms, draft.adults), (3, 6));
  });

  test('facilities of other stays are sorted into the room card', () {
    final room = HotelRoom.simple(
      const RoomType(
        name: 'Deluxe',
        price: 1,
        oldPrice: 1,
        facilities: ['Non-AC', 'King bed', 'Pool view', 'For 3 adults', 'TV'],
      ),
    );
    expect((room.bed, room.view, room.maxAdults), ('King bed', 'Pool view', 3));
    expect(room.amenities, ['TV']);
    expect(room.plans.single.acLabel, 'Non-AC');
  });

  // 1 January 2027 is a Friday.
  BookingDraft thursdayToSunday() => BookingDraft(stay, room: stay.rooms.first)
    ..start = DateTime(2026, 12, 31)
    ..stayNights = 3;

  test('Friday and Saturday nights cost the weekend price', () {
    final draft = thursdayToSunday();
    expect(draft.base, 9500 + 11000 + 11000);
    expect(draft.hasOnePrice, isFalse);
    expect(draft.price(balance: 0).taxes, 5670);
  });

  test('extras are counted by night and guest, with their own tax', () {
    final [honeymoon, pickup, breakfast, _] = details.extras;
    final draft = thursdayToSunday()
      ..extras = {honeymoon: 1, pickup: 2, breakfast: 1};
    final price = draft.price(balance: 0);
    // Breakfast for 2 guests and 3 nights.
    expect(price.extras, 3500 + 3000 + 450 * 6);
    expect(price.taxes, 5670 + 630 + 150 + 135);
    expect(price.total, 31500 + 9200 + 6585);
  });

  test('cancelling follows the chosen plan', () {
    int percent(int days) => BookingRules.cancellationPercent(
      ListingKind.hotel,
      daysBefore: days,
      room: stay.rooms.first,
    );
    expect([3, 2, 1, 0].map(percent), [0, 0, 100, 100]);

    final session = AppSession()..signIn(phone: '9876543210', name: 'Asha Roy');
    final today = DateTime.now().dateOnly;
    final booking = session.book(
      BookingDraft(stay, room: stay.rooms.last)..start = today.addDays(2),
      paid: 1000,
    );
    expect(BookingRules.cancellation(booking, today).refund, 0);
  });
}
