import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/routing/splash_route.dart';
import 'package:tripquickly/features/onboarding/onboarding_screen.dart';

/// How long the splash stays on screen. The artwork plays once, for about
/// 11 seconds, then holds its last picture.
enum SplashDuration {
  short(Duration(seconds: 5)),
  medium(Duration(seconds: 8)),
  long(Duration(seconds: 12)),
  xlong(Duration(seconds: 25));

  const SplashDuration(this.value);

  final Duration value;
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.duration = SplashDuration.long});

  /// Change the default above to use another [SplashDuration].
  final SplashDuration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // Sampled from the artwork, so the areas around it blend in.
  static const _lightSky = [
    Color(0xFF069BCC),
    Color(0xFF30B4D7),
    Color(0xFF74CEE4),
    Color(0xFFB3E0EC),
    Color(0xFFB4E1EC),
  ];
  static const _darkSky = [
    Color(0xFF081120),
    Color(0xFF0F1D32),
    Color(0xFF192F4D),
    Color(0xFF244066),
    Color(0xFF254167),
  ];

  /// Screens wider than this show the whole artwork instead of filling the
  /// screen, which would crop out the logo.
  static const _maxCoverAspectRatio = 0.6;

  /// Moves the view forward into the sky while onboarding fades in.
  late final AnimationController _exit = AnimationController(
    vsync: this,
    duration: splashExitDuration,
  );
  late final Animation<double> _zoom = _exit.drive(
    Tween<double>(
      begin: 1,
      end: 1.25,
    ).chain(CurveTween(curve: Curves.easeInOutCubic)),
  );

  Timer? _timer;
  bool? _isDark;

  AssetImage get _artwork => AssetImage(
    _isDark!
        ? 'assets/splash/splash_dark.gif'
        : 'assets/splash/splash_light.gif',
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Decided once: swapping artwork midway would restart the animation.
    if (_isDark != null) return;
    _isDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    _startTimerWhenVisible();
  }

  /// Counts from the first visible frame, so a slow start doesn't shorten the
  /// splash. Also completes if the artwork fails to load.
  Future<void> _startTimerWhenVisible() async {
    await precacheImage(_artwork, context);
    if (mounted) _timer = Timer(widget.duration.value, _openOnboarding);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _exit.dispose();
    super.dispose();
  }

  void _openOnboarding() {
    if (!MediaQuery.disableAnimationsOf(context)) _exit.forward();
    Navigator.of(context)
        .pushReplacement(splashRoute(const OnboardingScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _isDark!;
    final fit = MediaQuery.sizeOf(context).aspectRatio > _maxCoverAspectRatio
        ? BoxFit.contain
        : BoxFit.cover;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark ? _darkSky : _lightSky,
          ),
        ),
        child: SizedBox.expand(
          child: ScaleTransition(
            scale: _zoom,
            // Towards the logo, in the upper part of the sky.
            alignment: const Alignment(0, -0.6),
            child: Image(
              image: _artwork,
              fit: fit,
              semanticLabel: 'TripQuickly',
            ),
          ),
        ),
      ),
    );
  }
}
