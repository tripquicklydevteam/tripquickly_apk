import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/error/app_exception.dart';
import 'package:tripquickly/core/theme/app_theme.dart';
import 'package:tripquickly/features/authentication/screens/login_screen.dart';
import 'package:tripquickly/features/home/home_screen.dart';
import 'package:tripquickly/features/payments/data/payment_repository.dart';
import 'package:tripquickly/shared/models/booking.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/slide_button.dart';
import 'package:tripquickly/shared/widgets/listing_tickets.dart';

class _FakePayments implements PaymentRepository {
  final List<int> paid = [];
  bool isFailing = false;

  @override
  Future<void> pay(int amount) async {
    if (isFailing) throw const AppException('Your bank declined this.');
    paid.add(amount);
  }
}

// The blue headers never stop moving, so pumpAndSettle can't be used.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late _FakePayments payments;

  setUp(() {
    paymentRepository = payments = _FakePayments();
    session.signIn(phone: '9876543210', name: 'Asha Roy');
  });

  Future<void> open(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
    );
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // In the middle, as the bar above a list covers the top.
    await Scrollable.ensureVisible(
      tester.element(finder.first),
      alignment: 0.5,
    );
    await _settle(tester);
    await tester.tap(finder.first);
    await _settle(tester);
  }

  Future<void> slide(WidgetTester tester, String label) async {
    final button = find.widgetWithText(SlideButton, label);
    await tester.ensureVisible(button);
    await _settle(tester);
    await tester.drag(button, const Offset(400, 0));
    await _settle(tester);
  }

  Future<void> addTraveller(
    WidgetTester tester,
    String name,
    String age,
  ) async {
    await tap(tester, find.text('Add Traveller'));
    await tester.enterText(find.byType(TextFormField).at(0), name);
    await tester.enterText(find.byType(TextFormField).at(1), age);
    await tap(tester, find.byType(DropdownButtonFormField<String>));
    await tester.tap(find.text('Female').last);
    await _settle(tester);
    await slide(tester, 'Save Traveller');
  }

  Future<void> openBeachTours(WidgetTester tester) async {
    await tap(tester, find.text('Explore'));
    await tap(tester, find.text('Personal Package'));
    await tap(tester, find.text('Holidays'));
  }

  Future<void> toPayment(WidgetTester tester) async {
    await openBeachTours(tester);
    await tap(tester, find.text('Goa Beach Holiday'));
    await tap(tester, find.text('Confirm Booking'));

    await tap(tester, find.text('Continue'));
    expect(find.text('Please select your dates.'), findsOneWidget);
    await tap(tester, find.text('Select date'));
    await tap(tester, find.text('OK'));
    await tap(tester, find.text('Continue'));

    await addTraveller(tester, 'Asha Roy', '34');
    await tap(tester, find.text('Continue'));
    expect(find.textContaining('You have selected 1 adult'), findsOneWidget);
    await addTraveller(tester, 'Mina Roy', '61');
    await tap(tester, find.text('Continue'));

    expect(find.text('Asha Roy, Mina Roy'), findsOneWidget);
    await tap(tester, find.text('Continue'));
  }

  testWidgets('books a package from the Explore tab', (tester) async {
    await open(tester);
    await toPayment(tester);
    // The trip starts in 3 days, so every instalment is already due.
    expect(find.text('Pay in parts'), findsNothing);
    await slide(tester, 'Pay ₹51,980');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Pack your bags!'), findsOneWidget);
    expect(payments.paid, [51980]);
    expect(session.bookings.first.status, BookingStatus.confirmed);

    await tester.tap(find.text('Back to Home'));
    await _settle(tester);
    await tester.tap(find.text('Trips'));
    await _settle(tester);
    expect(find.textContaining(session.bookings.first.id), findsOneWidget);
  });

  testWidgets('a declined payment books nothing', (tester) async {
    payments.isFailing = true;
    await open(tester);
    await toPayment(tester);
    final before = session.bookings.length;
    await slide(tester, 'Pay ₹51,980');
    await _settle(tester);
    expect(find.text('Your bank declined this.'), findsOneWidget);
    expect(session.bookings.length, before);
  });

  testWidgets('hearts fill the wishlist', (tester) async {
    await open(tester);
    await openBeachTours(tester);
    await tap(tester, find.byTooltip('Save to wishlist'));
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await _settle(tester);
    await tap(tester, find.text('Home').last);
    await tap(tester, find.byTooltip('Wishlist').first);
    expect(session.wishlist, hasLength(1));
    expect(
      find
          .widgetWithText(ListingTicket, session.wishlist.first.title)
          .hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('logging out clears the session', (tester) async {
    await open(tester);
    await tap(tester, find.text('Account'));
    await tap(tester, find.text('Log Out'));
    await tap(tester, find.text('Log out'));
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(session.profile.phone, isEmpty);
  });
}
