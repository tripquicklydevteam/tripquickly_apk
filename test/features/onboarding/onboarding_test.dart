import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_theme.dart';
import 'package:tripquickly/features/authentication/screens/login_screen.dart';
import 'package:tripquickly/features/onboarding/onboarding_screen.dart';
import 'package:tripquickly/features/onboarding/widgets/flight_progress.dart';
import 'package:tripquickly/features/onboarding/widgets/onboarding_next_button.dart';

const _titles = [
  'Plan your trip\non the map',
  'Choose your\npackage',
  'Find the\nright stay',
  'Enjoy every\nmoment',
];

Future<void> _open(WidgetTester tester, {double textScale = 1}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: const OnboardingScreen(),
    ),
  );
}

// The page animations loop forever, so pumpAndSettle can't be used.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void _nothing() {}
void _ignore(num _) {}

void main() {
  testWidgets("Next visits all four pages, then Let's Start opens login", (
    tester,
  ) async {
    await _open(tester);
    for (var i = 0; i < _titles.length; i++) {
      expect(find.text(_titles[i]).hitTestable(), findsOneWidget);
      final isLast = i == _titles.length - 1;
      expect(find.text("Let's Start"), isLast ? findsOneWidget : findsNothing);
      await tester.tap(find.byType(OnboardingNextButton));
      await _settle(tester);
    }
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
  });

  testWidgets('Skip goes to the last page, not login', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Skip'));
    await _settle(tester);
    expect(find.text(_titles.last).hitTestable(), findsOneWidget);
    expect(find.text("Let's Start"), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('tapping Next twice quickly moves two pages', (tester) async {
    await _open(tester);
    await tester.tap(find.byType(OnboardingNextButton));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byType(OnboardingNextButton));
    await _settle(tester);
    expect(find.text(_titles[2]).hitTestable(), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('pages can be swiped both ways', (tester) async {
    await _open(tester);
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1500);
    await _settle(tester);
    expect(find.text(_titles[1]).hitTestable(), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(300, 0), 1500);
    await _settle(tester);
    expect(find.text(_titles[0]).hitTestable(), findsOneWidget);
  });

  testWidgets('the plane flies along the line with the pages', (tester) async {
    await _open(tester);
    double page() =>
        tester.widget<FlightProgress>(find.byType(FlightProgress)).page;
    expect(page(), 0);
    await tester.tap(find.byType(OnboardingNextButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 375));
    expect(page(), inExclusiveRange(0, 1));
    await _settle(tester);
    expect(page(), 1);
  });

  testWidgets('tapping a stop flies straight to its page', (tester) async {
    await _open(tester);
    await _settle(tester);
    await tester.tap(find.byIcon(Icons.hotel_rounded));
    await _settle(tester);
    expect(find.text(_titles[2]).hitTestable(), findsOneWidget);
    await tester.tap(find.byIcon(Icons.map_rounded));
    await _settle(tester);
    expect(find.text(_titles[0]).hitTestable(), findsOneWidget);
    // Tapping the current stop only makes the plane fly a loop.
    await tester.tap(find.byIcon(Icons.map_rounded));
    await _settle(tester);
    expect(find.text(_titles[0]).hitTestable(), findsOneWidget);
  });

  testWidgets('dragging the plane moves the pages with it', (tester) async {
    await _open(tester);
    double page() =>
        tester.widget<FlightProgress>(find.byType(FlightProgress)).page;
    final gesture = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.map_rounded)),
    );
    for (var i = 0; i < 16; i++) {
      await gesture.moveBy(const Offset(10, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    // Holding still keeps the plane where it is, between two stops.
    final held = page();
    expect(held, inExclusiveRange(1.6, 2.4));
    expect(held, isNot(held.roundToDouble()));
    await tester.pump(const Duration(seconds: 1));
    expect(page(), held);
    await gesture.up();
    await _settle(tester);
    expect(page(), 2);
    expect(find.text(_titles[2]).hitTestable(), findsOneWidget);
  });

  testWidgets('stays still when animations are turned off', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      const MaterialApp(
        home: Column(
          children: [
            OnboardingNextButton(
              index: 0,
              count: 4,
              progress: 1,
              onPressed: _nothing,
            ),
            FlightProgress(
              stops: [
                (icon: Icons.map, label: 'A'),
                (icon: Icons.hotel, label: 'B'),
              ],
              page: 0,
              onSelected: _ignore,
              onDragStart: _nothing,
              onDragUpdate: _ignore,
              onDragEnd: _nothing,
            ),
          ],
        ),
      ),
    );
    // Times out if either of them keeps animating.
    await tester.pumpAndSettle();
  });

  testWidgets('a small phone shows all the text above the button', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The default test font is far wider than the real one.
    final lato = FontLoader('Lato');
    for (final weight in ['Regular', 'Black']) {
      lato.addFont(rootBundle.load('assets/fonts/lato/Lato-$weight.ttf'));
    }
    await tester.runAsync(lato.load);
    await _open(tester);
    final text = tester.getRect(find.textContaining('Pick your places'));
    final button = tester.getRect(find.byType(OnboardingNextButton));
    expect(text.bottom, lessThanOrEqualTo(button.top));
  });

  // Layout overflows are reported as test failures.
  for (final (name, size, scale) in [
    ('a small phone with large text', const Size(320, 568), 2.0),
    ('a phone in landscape', const Size(780, 360), 1.0),
    ('a tablet', const Size(820, 1180), 1.0),
  ]) {
    testWidgets('fits $name', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _open(tester, textScale: scale);
      await tester.tap(find.text('Skip'));
      await _settle(tester);
      expect(find.text("Let's Start"), findsOneWidget);
    });
  }
}
