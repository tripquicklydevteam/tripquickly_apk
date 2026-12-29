import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_theme.dart';
import 'package:tripquickly/features/bookings/data/booking_draft.dart';
import 'package:tripquickly/features/bookings/screens/booking_detail_screen.dart';
import 'package:tripquickly/features/bookings/screens/cancel_booking_screen.dart';
import 'package:tripquickly/features/bookings/screens/invoice_screen.dart';
import 'package:tripquickly/features/bookings/widgets/trip_card.dart';
import 'package:tripquickly/features/packages/screens/package_detail_screen.dart';
import 'package:tripquickly/features/payments/screens/payment_screen.dart';
import 'package:tripquickly/features/reviews/screens/write_review_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/services/catalog.dart';

import '../../screens.dart';

void main() {
  // The header never stops moving, so pumpAndSettle can't be used.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // In the middle, clear of the tabs above.
    await Scrollable.ensureVisible(
      tester.element(finder.first),
      alignment: 0.5,
    );
    await tester.pump();
    await tester.tap(finder.first);
    await settle(tester);
  }

  /// Taps a button on a card, checks the page it opens, and goes back.
  Future<void> opens(WidgetTester tester, String label, Type page) async {
    await tap(tester, find.text(label));
    expect(find.byType(page), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await settle(tester);
  }

  Future<void> open(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(400, 850)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: sampleScreens()['trips']),
    );
  }

  Finder section(String label) => find.widgetWithText(Tab, label);

  testWidgets('each section and tab has its own trips and buttons', (
    tester,
  ) async {
    await open(tester);
    // The newest open booking is of a hotel.
    expect(find.text('Calangute Bay Inn'), findsOneWidget);
    expect(find.text('Mall Road Heritage'), findsOneWidget);
    expect(find.text('Payment pending'), findsOneWidget);
    await opens(tester, 'Cancel Booking', CancelBookingScreen);
    await opens(tester, 'Calangute Bay Inn', BookingDetailScreen);
    await opens(tester, 'Invoice', InvoiceScreen);

    await tap(tester, section('Homestay'));
    expect(find.byType(TripCard), findsOneWidget);
    expect(find.text('Confirmed'), findsOneWidget);
    await tap(tester, find.text('Completed'));
    expect(find.text('Nothing completed'), findsOneWidget);

    await tap(tester, section('Package'));
    await tap(tester, find.text('Personal Package'));
    expect(find.text('Goa Beach Holiday'), findsOneWidget);
    await opens(tester, 'Write Review', WriteReviewScreen);

    await tap(tester, find.text('Group Package'));
    await tap(tester, find.text('Cancelled'));
    expect(find.text('Spiti Valley'), findsOneWidget);
    expect(find.text('Cancel Booking'), findsNothing);
    await opens(tester, 'Book Again', PackageDetailScreen);
  });

  testWidgets('a package shows its payments, and the next can be paid', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, section('Package'));
    await tap(tester, find.text('Personal Package'));
    final booking = session.bookingById('TQP-SAMPLE-1');
    final part = (booking.price.payable ~/ 4).rupees;
    expect(find.text('Part paid'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('Paid'), findsNWidgets(2));
    expect(find.text('Due'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.textContaining('Debit\u00A0Card'), findsOneWidget);

    await opens(tester, 'Invoice', InvoiceScreen);
    await opens(tester, 'Pay $part', PaymentScreen);
    await tap(tester, find.text('View payment & cancellation policy'));
    expect(find.text('Payment policy'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await settle(tester);

    session.addPayment(booking, booking.price.payable ~/ 4);
    await settle(tester);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('Paid'), findsNWidgets(3));
    expect(find.text('Upcoming'), findsNothing);
  });

  testWidgets('a new booking opens its section', (tester) async {
    await open(tester);
    final homestay = Catalog.byId('homestay-curio') as Stay;
    session.book(
      BookingDraft(homestay, room: homestay.rooms.first)
        ..start = DateTime.now().dateOnly.addDays(5),
      paid: 100,
    );
    await settle(tester);
    expect(find.text(homestay.title), findsNWidgets(2));
    final tabs = tester.widget<TabBar>(find.byType(TabBar)).controller!;
    expect(tabs.index, 2);
  });

  testWidgets('search looks in every section', (tester) async {
    await open(tester);
    await tap(tester, find.byTooltip('Search trips'));
    await tester.enterText(find.byType(TextField), 'spiti');
    await settle(tester);
    expect(find.byType(TripCard), findsNWidgets(2));
    await tester.enterText(find.byType(TextField), 'nowhere');
    await settle(tester);
    expect(find.text('No trips found'), findsOneWidget);
    await tap(tester, find.byTooltip('Close search'));
    expect(find.text('Mall Road Heritage'), findsOneWidget);
  });
}
