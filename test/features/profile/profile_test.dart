import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_theme.dart';
import 'package:tripquickly/features/authentication/screens/login_screen.dart';
import 'package:tripquickly/features/bookings/screens/trips_tab.dart';
import 'package:tripquickly/features/offers/screens/refer_screen.dart';
import 'package:tripquickly/features/profile/screens/edit_profile_screen.dart';
import 'package:tripquickly/features/profile/screens/wallet_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/services/app_session.dart';

void main() {
  // The blue headers never stop moving, so pumpAndSettle can't be used.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, Widget screen) async {
    session.signIn(phone: '9876543210', name: 'Asha Roy');
    tester.view
      ..physicalSize = const Size(400, 850)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: screen));
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // A field that was just typed in may still be scrolling into view.
    await settle(tester);
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await settle(tester);
    await tester.tap(finder);
    await settle(tester);
  }

  Finder field(String hint) => find.widgetWithText(TextFormField, hint);

  testWidgets('the profile is checked, then saved', (tester) async {
    await open(tester, const EditProfileScreen());
    expect(find.text('Verified'), findsOneWidget);
    await tester.enterText(field('Your first name'), '');
    await tester.enterText(field('name@example.com'), 'asha');
    await tap(tester, find.text('Save Changes'));
    expect(find.text('Please enter your first name.'), findsOneWidget);
    expect(find.text('Please enter a valid email address.'), findsOneWidget);
    expect(session.profile.firstName, 'Asha');

    await tester.enterText(field('Your first name'), 'Usha');
    await tester.enterText(field('name@example.com'), 'usha@example.com');
    await tap(tester, find.text('Female'));
    await tap(tester, find.text('Save Changes'));
    expect(session.profile.fullName, 'Usha Roy');
    expect(session.profile.email, 'usha@example.com');
    expect(session.profile.gender, 'Female');
  });

  testWidgets('discard brings back what was saved', (tester) async {
    await open(tester, const EditProfileScreen());
    await tester.enterText(field('Your first name'), '');
    await tap(tester, find.text('Other'));
    expect(find.byIcon(Icons.radio_button_checked_rounded), findsOneWidget);
    await tap(tester, find.text('Save Changes'));
    await tap(tester, find.text('Discard'));
    expect(find.text('Please enter your first name.'), findsNothing);
    expect(field('Asha'), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_checked_rounded), findsNothing);
  });

  for (final (button, action) in [
    ('Log out everywhere', 'Log out'),
    ('Delete my account', 'Delete account'),
  ]) {
    testWidgets('$button asks first', (tester) async {
      await open(tester, const EditProfileScreen());
      await tap(tester, find.text(button));
      await tester.tap(find.text('Not now'));
      await settle(tester);
      expect(find.byType(EditProfileScreen), findsOneWidget);
      await tap(tester, find.text(button));
      await tester.tap(find.widgetWithText(TextButton, action));
      await settle(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(session.profile.phone, isEmpty);
    });
  }

  testWidgets('the wallet adds up, filters and links', (tester) async {
    await open(tester, const WalletScreen());
    final history = session.coinHistory;
    expect(find.text(session.coinBalance.grouped), findsOneWidget);
    expect(find.text('Worth ${session.coinBalance.rupees}'), findsOneWidget);
    expect(find.text('Used on booking'), findsOneWidget);
    expect(find.text('Referral bonus'), findsNWidgets(2));

    await tap(tester, find.text('Debit'));
    expect(find.text('Used on booking'), findsOneWidget);
    expect(find.text('Referral bonus'), findsNothing);
    await tap(tester, find.text('Credit'));
    expect(find.text('Used on booking'), findsNothing);
    expect(history.first.coins, AppSession.referralCoins);

    await tap(tester, find.text('Go to My Trips →'));
    expect(find.byType(TripsTab), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await settle(tester);
    await tap(tester, find.text('Get your referral code →'));
    expect(find.byType(ReferScreen), findsOneWidget);
    expect(find.text('Friends Joined'), findsOneWidget);
    expect(find.text('+400'), findsOneWidget);
  });
}
