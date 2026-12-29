import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/routing/flight_route.dart';
import 'package:tripquickly/core/routing/splash_route.dart';
import 'package:tripquickly/core/theme/app_theme.dart';
import 'package:tripquickly/features/explore/screens/explore_tab.dart';
import 'package:tripquickly/features/home/home_screen.dart';
import 'package:tripquickly/features/home/home_tab.dart';
import 'package:tripquickly/features/home/widgets/home_nav_bar.dart';
import 'package:tripquickly/features/onboarding/onboarding_screen.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/widgets/travel_backdrop.dart';

Widget _app(Widget home) => MaterialApp(theme: AppTheme.light, home: home);

Widget _opener(void Function(BuildContext) onPressed) => Scaffold(
  body: Builder(
    builder: (context) => Center(
      child: TextButton(
        onPressed: () => onPressed(context),
        child: const Text('Open'),
      ),
    ),
  ),
);

void main() {
  testWidgets('a new page glides in from the right, and back out', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _opener(
          (context) => context.open<void>(
            const Scaffold(body: SizedBox.expand(child: Text('Second'))),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getTopLeft(find.text('Second')).dx, greaterThan(0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Second')).dx, 0);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsNothing);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
  });

  testWidgets('the plane draws the new screen in from the left', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _opener(
          (context) => Navigator.of(context).pushReplacement(
            flightRoute(
              const Scaffold(body: SizedBox.expand(child: Text('Second'))),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final clip = tester.widget<ClipPath>(find.byType(ClipPath).first);
    final shown = clip.clipper!.getClip(const Size(800, 600));
    expect(shown.contains(const Offset(10, 300)), isTrue);
    expect(shown.contains(const Offset(790, 300)), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Open'), findsNothing);
    expect(find.text('Second').hitTestable(), findsOneWidget);
  });

  testWidgets('the blue scene stands still with animations off', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      _app(const TravelBackdrop(child: SizedBox.expand())),
    );
    // Times out if the scene keeps moving.
    await tester.pumpAndSettle();
  });

  testWidgets('onboarding rises into place after the splash', (tester) async {
    await tester.pumpWidget(
      _app(
        _opener(
          (context) =>
              Navigator.of(context)
                  .pushReplacement(splashRoute(const OnboardingScreen())),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final title = find.text('Plan your trip\non the map');
    final start = tester.getTopLeft(title).dy;
    await tester.pump(const Duration(seconds: 2));
    expect(tester.getTopLeft(title).dy, lessThan(start));
  });

  testWidgets('tabs slide side by side, and stay put with animations off', (
    tester,
  ) async {
    const width = 412.0;
    tester.view
      ..physicalSize = const Size(width, 915)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const HomeScreen()));
    double left(Type tab) => tester.getTopLeft(find.byType(tab)).dx;
    Future<void> tap(String label) async {
      await tester.tap(
        find.descendant(
          of: find.byType(HomeNavBar),
          matching: find.text(label),
        ),
      );
      await tester.pump();
    }

    await tap('Explore');
    await tester.pump(const Duration(milliseconds: 240));
    expect(left(ExploreTab), inExclusiveRange(0, width));
    expect(left(HomeTab), closeTo(left(ExploreTab) - width, 0.01));

    // Going back halfway carries on from the same place.
    final before = left(HomeTab);
    await tap('Home');
    expect(left(HomeTab), closeTo(before, 0.01));
    await tester.pump(const Duration(seconds: 1));
    expect(left(HomeTab), 0);
    expect(find.byType(ExploreTab), findsNothing);

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pump();
    await tap('Explore');
    expect(left(ExploreTab), 0);
    expect(find.byType(HomeTab), findsNothing);
  });
}
