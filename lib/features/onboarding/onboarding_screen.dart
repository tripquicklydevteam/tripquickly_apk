import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/constants/lottie_assets.dart';
import 'package:tripquickly/core/routing/splash_route.dart';
import 'package:tripquickly/core/routing/flight_route.dart';
import 'package:tripquickly/features/authentication/screens/login_screen.dart';
import 'package:tripquickly/features/onboarding/widgets/flight_progress.dart';
import 'package:tripquickly/features/onboarding/widgets/onboarding_next_button.dart';
import 'package:tripquickly/features/onboarding/widgets/travel_panorama.dart';
import 'package:tripquickly/shared/widgets/app_lottie.dart';

typedef _PageData = ({
  String animation,
  String title,
  String body,
  FlightStop stop,
});

const _pages = <_PageData>[
  (
    animation: LottieAssets.tripMap,
    title: 'Plan your trip\non the map',
    body: 'Pick your places, connect the stops and see your whole route.',
    stop: (icon: Icons.map_rounded, label: 'Map'),
  ),
  (
    animation: LottieAssets.tripPackage,
    title: 'Choose your\npackage',
    body: 'Find a holiday package that suits you and leave the details to us.',
    stop: (icon: Icons.luggage_rounded, label: 'Packages'),
  ),
  (
    animation: LottieAssets.tripHotel,
    title: 'Find the\nright stay',
    body: 'Hotels, homestays and villas for every kind of traveller.',
    stop: (icon: Icons.hotel_rounded, label: 'Stays'),
  ),
  (
    animation: LottieAssets.tripEnjoy,
    title: 'Enjoy every\nmoment',
    body: 'Bags packed, friends ready. Your next adventure starts here.',
    stop: (icon: Icons.beach_access_rounded, label: 'Enjoy'),
  ),
];

/// Height kept free at the bottom for the button and the flight line.
const _controlsHeight = 160.0;

/// Where the plain ground behind the text begins, as a share of the height.
const _portraitGroundTop = 0.63;
const _landscapeGroundTop = 0.9;

/// Height the title and text need at the normal text size. Short screens get a
/// higher ground, and so smaller artwork, to make room for it.
const _textHeight = 165.0;

/// Space between the ground and the title, as a share of the height.
const _textGap = 0.03;

/// Where the people stand on the grass, just above the plain ground.
const _feetAboveGround = 0.02;

/// Where the feet are inside the square artwork, as a share of its height.
const _feetInArt = 0.875;

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();

  /// The page being shown, or the one being moved to.
  int _index = 0;

  /// Counts button-driven moves, so only the latest one can finish the move.
  int _moves = 0;
  bool _isMoving = false;

  /// The scroll drag driven by pulling the plane.
  Drag? _drag;

  bool get _isLast => _index == _pages.length - 1;

  @override
  void dispose() {
    _drag?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_isLast) {
      Navigator.of(context).pushReplacement(flightRoute(const LoginScreen()));
    } else {
      _goTo(_index + 1, const Duration(milliseconds: 750));
    }
  }

  /// Skipping glides past the other pages and stops on the last one.
  void _skip() => _goTo(_pages.length - 1, const Duration(milliseconds: 1100));

  /// Flies straight to a tapped stop, taking longer for stops further away.
  void _select(int index) {
    final distance = (index - _pageOf(_controller)).abs();
    _goTo(index, Duration(milliseconds: 500 + (200 * distance).round()));
  }

  void _startDrag() {
    _drag?.cancel();
    _drag = _controller.position.drag(DragStartDetails(), () => _drag = null);
  }

  /// Scrolls by [pages], as if the pages themselves had been swiped.
  void _updateDrag(double pages) {
    final delta = -pages * _controller.position.viewportDimension;
    _drag?.update(
      DragUpdateDetails(
        globalPosition: Offset.zero,
        delta: Offset(delta, 0),
        primaryDelta: delta,
      ),
    );
  }

  /// Letting go settles on the nearest page.
  void _endDrag() => _drag?.end(DragEndDetails(primaryVelocity: 0));

  Future<void> _goTo(int index, Duration duration) async {
    final move = ++_moves;
    _isMoving = true;
    if (index != _index) HapticFeedback.selectionClick();
    setState(() => _index = index);
    await _controller.animateToPage(
      index,
      duration: duration,
      curve: Curves.easeInOutCubic,
    );
    if (!mounted || move != _moves) return;
    _isMoving = false;
    // A swipe can interrupt the move and leave it on another page.
    _onPageChanged(_pageOf(_controller).round());
  }

  void _onPageChanged(int index) {
    if (_isMoving || index == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;
    final colors = Theme.of(context).colorScheme;
    final textTop =
        size.height -
        _controlsHeight -
        MediaQuery.paddingOf(context).bottom -
        _textHeight;
    final groundTop = isLandscape
        ? _landscapeGroundTop
        : math.min(_portraitGroundTop, textTop / size.height - _textGap);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          TravelPanorama(controller: _controller, groundTop: groundTop),
          // Keeps the scenery from running behind the text beside the artwork.
          if (isLandscape)
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: size.width / 2,
                height: size.height,
                child: ColoredBox(color: colors.surface),
              ),
            ),
          PageView.builder(
            controller: _controller,
            itemCount: _pages.length,
            onPageChanged: _onPageChanged,
            itemBuilder: (_, index) => _OnboardingPage(
              data: _pages[index],
              index: index,
              controller: _controller,
              isCurrent: index == _index,
              isLandscape: isLandscape,
              groundTop: groundTop,
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _isLast ? const SizedBox.shrink() : _skipButton(),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Align(
              alignment: Alignment.bottomRight,
              child: SizedBox(
                width: isLandscape ? size.width / 2 : size.width,
                height: _controlsHeight,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (_, _) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RouteEntrance(
                          begin: 0.7,
                          end: 1,
                          child: OnboardingNextButton(
                            index: _index,
                            count: _pages.length,
                            progress: _pageOf(_controller) + 1,
                            onPressed: _next,
                          ),
                        ),
                        const SizedBox(height: 12),
                        FlightProgress(
                          stops: [for (final page in _pages) page.stop],
                          page: _pageOf(_controller),
                          onSelected: _select,
                          onDragStart: _startDrag,
                          onDragUpdate: _updateDrag,
                          onDragEnd: _endDrag,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _skipButton() {
    return TextButton(
      onPressed: _skip,
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
      child: const Text(
        'Skip',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
    );
  }
}

double _pageOf(PageController controller) =>
    controller.hasClients && controller.position.haveDimensions
    ? controller.page ?? 0
    : controller.initialPage.toDouble();

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.data,
    required this.index,
    required this.controller,
    required this.isCurrent,
    required this.isLandscape,
    required this.groundTop,
  });

  final _PageData data;
  final int index;
  final PageController controller;
  final bool isCurrent;
  final bool isLandscape;
  final double groundTop;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    final Size(:width, :height) = MediaQuery.sizeOf(context);

    if (isLandscape) {
      return Stack(
        children: [
          _standingArt(
            left: safe.left,
            width: width / 2 - safe.left,
            maxSize: height * 0.92,
            feet: height * (groundTop - _feetAboveGround),
          ),
          Positioned(
            top: safe.top + 40,
            bottom: _controlsHeight + safe.bottom,
            left: width / 2 + 28,
            right: 28 + safe.right,
            child: Center(child: _text(context)),
          ),
        ],
      );
    }

    // Placed by share of the height, so everything lines up with the scenery.
    return Stack(
      children: [
        _standingArt(
          left: 0,
          width: width,
          maxSize: height * (groundTop - 0.1),
          feet: height * (groundTop - _feetAboveGround),
        ),
        Positioned(
          top: height * (groundTop + _textGap),
          bottom: _controlsHeight + safe.bottom,
          left: 32,
          right: 32,
          child: Align(alignment: Alignment.topCenter, child: _text(context)),
        ),
      ],
    );
  }

  /// Fades [child] as its page moves away, sliding it by [drift] pixels. With
  /// [tips], it also shrinks and leans over, pivoting on its feet.
  Widget _settling({
    required double drift,
    bool tips = false,
    required Widget child,
  }) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, child) {
        final offset = (index - _pageOf(controller)).clamp(-1.0, 1.0);
        return Opacity(
          opacity: (1 - offset.abs() * 1.5).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(offset * drift, 0),
            child: tips
                ? Transform(
                    alignment: const FractionalOffset(0.5, _feetInArt),
                    transform: Matrix4.rotationZ(offset * 0.22)
                      ..scaleByDouble(
                        1 - 0.3 * offset.abs(),
                        1 - 0.3 * offset.abs(),
                        1,
                        1,
                      ),
                    child: child,
                  )
                : child,
          ),
        );
      },
      child: child,
    );
  }

  /// The artwork, centred in [width], with its feet at [feet] from the top.
  Widget _standingArt({
    required double left,
    required double width,
    required double maxSize,
    required double feet,
  }) {
    final size = math.min(width - 16, maxSize);
    return Positioned(
      left: left + (width - size) / 2,
      top: feet - size * _feetInArt,
      width: size,
      height: size,
      child: RouteEntrance(begin: 0.5, end: 0.85, rise: 72, child: _art()),
    );
  }

  Widget _art() {
    return _settling(
      drift: 40,
      tips: true,
      child: SizedBox.expand(
        child: AppLottie(data.animation, animate: isCurrent),
      ),
    );
  }

  Widget _text(BuildContext context) {
    final theme = Theme.of(context);
    // The title and text slide at different speeds, which gives them depth.
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _settling(
            drift: 60,
            child: RouteEntrance(
              begin: 0.58,
              end: 0.9,
              child: Text(
                data.title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1.2,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _settling(
            drift: 180,
            child: RouteEntrance(
              begin: 0.64,
              end: 0.95,
              child: Text(
                data.body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
