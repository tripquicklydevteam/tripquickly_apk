import 'package:flutter_test/flutter_test.dart';
import 'package:tripquickly/features/bookings/data/booking_draft.dart';
import 'package:tripquickly/features/bookings/data/booking_rules.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/account.dart';
import 'package:tripquickly/shared/models/booking.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/services/catalog.dart';

void main() {
  final today = DateTime(2027, 1, 10);

  List<Instalment> plan(int daysAhead, {int payable = 1001, int paid = 0}) =>
      BookingRules.instalments(
        payable: payable,
        paid: paid,
        bookedOn: today,
        travelDate: today.addDays(daysAhead),
      );

  test('amounts use Indian grouping', () {
    expect(999.rupees, '₹999');
    expect(12345.rupees, '₹12,345');
    expect(1234567.rupees, '₹12,34,567');
  });

  test('instalments always add up to the full price', () {
    for (final payable in [1, 2, 3, 1001, 25990, 51983]) {
      final parts = plan(90, payable: payable);
      expect(parts.fold(0, (sum, part) => sum + part.amount), payable);
      expect(parts.every((part) => part.amount >= 0), isTrue);
    }
  });

  test('parts whose date has passed are due at booking', () {
    int due(int days) =>
        BookingRules.nextPayment(plan(days, payable: 1000), today);
    expect(due(90), 250);
    expect(due(45), 500);
    expect(due(20), 750);
    expect(due(5), 1000);
  });

  test('after a payment, the next part is offered', () {
    final parts = plan(90, payable: 1000, paid: 250);
    expect(parts.map((part) => part.isPaid), [true, false, false, false]);
    expect(BookingRules.nextPayment(parts, today), 250);
  });

  test('cancellation charges match the published policy', () {
    int package(int days) =>
        BookingRules.cancellationPercent(ListingKind.package, daysBefore: days);
    expect([31, 30, 16, 15, 8, 7, 4, 3, 0].map(package), [
      0, 25, 25, 50, 50, 75, 75, 100, 100, //
    ]);
    int hotel(int days) =>
        BookingRules.cancellationPercent(ListingKind.hotel, daysBefore: days);
    expect([1, 0].map(hotel), [0, 100]);
  });

  test('a stay is charged per night and room, with tax after the coupon', () {
    final stay = Catalog.byId('calangute-bay-inn') as Stay;
    final draft = BookingDraft(stay, room: stay.rooms.first)
      ..stayNights = 2
      ..rooms = 2
      ..coupon = const Coupon(code: 'X', title: '', amount: 600, minimum: 1);
    final price = draft.price(balance: 0);
    expect(price.base, 13600);
    expect(price.taxes, 1560);
    expect(price.total, 14560);
  });

  test('coins are spent on booking and come back when cancelled', () {
    final session = AppSession()
      ..signIn(phone: '9876543210', name: 'Asha Roy', referral: 'ABCD1234');
    expect(session.profile.lastName, 'Roy');
    final coins = session.coinBalance;
    expect(session.coinHistory.first.coins, 200);

    final draft = BookingDraft(Catalog.byId('darjeeling'))
      ..start = DateTime.now().dateOnly.addDays(90)
      ..useCoins = true;
    final payable = draft.price(balance: coins).payable;
    expect(payable, 15299 * 2 - coins);

    final booking = session.book(draft, paid: 7600);
    expect(session.coinBalance, 0);
    expect(booking.status, BookingStatus.confirmed);
    session.addPayment(booking, 1000);
    session.cancel(session.bookingById(booking.id));
    expect(session.coinBalance, 8600 + coins);
    expect(session.bookingById(booking.id).status, BookingStatus.cancelled);
  });
}
