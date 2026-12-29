import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/constants/lottie_assets.dart';
import 'package:tripquickly/features/onboarding/onboarding_screen.dart';
import 'package:tripquickly/features/splash/splash_screen.dart';
import 'package:tripquickly/main.dart';

/// Decodes the splash artwork into the image cache. This needs real time, which
/// the test clock doesn't provide, plus pumps to deliver the first frame.
Future<void> _loadArtwork(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  final context = tester.element(find.byType(SizedBox));
  var loaded = false;
  await tester.runAsync(() async {
    precacheImage(
      const AssetImage('assets/splash/splash_light.gif'),
      context,
    ).then((_) => loaded = true);
  });
  for (var i = 0; i < 100 && !loaded; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
  expect(loaded, isTrue, reason: 'splash artwork did not load');
}

void main() {
  for (final duration in SplashDuration.values) {
    final seconds = duration.value.inSeconds;

    testWidgets('splash opens onboarding after $seconds seconds', (
      tester,
    ) async {
      await _loadArtwork(tester);

      await tester.pumpWidget(
        MaterialApp(home: SplashScreen(duration: duration)),
      );
      await tester.pump();

      await tester.pump(duration.value - const Duration(milliseconds: 100));
      expect(find.byType(OnboardingScreen), findsNothing);

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
    });
  }

  testWidgets('countdown waits for the artwork to load', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    await tester.pump(const Duration(seconds: 30));
    expect(find.byType(OnboardingScreen), findsNothing);
  });

  for (final (brightness, asset) in [
    (Brightness.light, 'assets/splash/splash_light.gif'),
    (Brightness.dark, 'assets/splash/splash_dark.gif'),
  ]) {
    testWidgets('follows the ${brightness.name} system setting', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      await tester.pumpWidget(const TripQuicklyApp());

      final image = tester.widget<Image>(find.byType(Image));
      expect((image.image as AssetImage).assetName, asset);

      final theme = Theme.of(tester.element(find.byType(SplashScreen)));
      expect(theme.brightness, brightness);
      expect(theme.textTheme.bodyMedium?.fontFamily, 'Lato');
    });
  }

  testWidgets('bundles the splash, Lottie and Lato files', (tester) async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    expect(
      manifest.listAssets(),
      containsAll([
        'assets/splash/splash_light.gif',
        'assets/splash/splash_dark.gif',
        LottieAssets.globeFlight,
        LottieAssets.tripMap,
        LottieAssets.tripPackage,
        LottieAssets.tripHotel,
        LottieAssets.tripEnjoy,
        LottieAssets.iconHoliday,
        LottieAssets.iconHotel,
        LottieAssets.iconHomestay,
        LottieAssets.iconVisa,
        LottieAssets.authLogin,
        LottieAssets.authRegister,
        LottieAssets.authOtp,
        LottieAssets.authForgot,
        LottieAssets.authReset,
        LottieAssets.authSuccess,
      ]),
    );
    final fonts = await rootBundle.loadString('FontManifest.json');
    expect(fonts, contains('"Lato"'));
  });
}
