import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';

/// Opens [screen] with the app's page change.
Route<void> smoothRoute(Widget screen) =>
    MaterialPageRoute<void>(builder: (_) => screen);

/// The app's page change: the new page glides in from the right like a card,
/// while the old one sinks back, rounds its corners and dims. Going back
/// reverses it.
///
/// Set in the theme, so every [MaterialPageRoute] uses it.
class SmoothPageTransitionsBuilder extends PageTransitionsBuilder {
  const SmoothPageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 450);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    return _SmoothPageTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
    );
  }
}

class _SmoothPageTransition extends StatefulWidget {
  const _SmoothPageTransition({
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  @override
  State<_SmoothPageTransition> createState() => _SmoothPageTransitionState();
}

class _SmoothPageTransitionState extends State<_SmoothPageTransition> {
  static final _enterOffset = Tween(
    begin: const Offset(1, 0),
    end: Offset.zero,
  );
  static final _leaveOffset = Tween(
    begin: Offset.zero,
    end: const Offset(-0.12, 0),
  );
  static final _sink = Tween<double>(begin: 1, end: 0.88);
  static final _enterCorners = BorderRadiusTween(
    begin: BorderRadius.circular(36),
    end: BorderRadius.zero,
  );
  static final _leaveCorners = BorderRadiusTween(
    begin: BorderRadius.zero,
    end: BorderRadius.circular(28),
  );
  static final _shadow = DecorationTween(
    begin: const BoxDecoration(
      boxShadow: [BoxShadow(color: Color(0x40000000), blurRadius: 24)],
    ),
    end: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x00000000))]),
  );
  static final _dim = DecorationTween(
    begin: const BoxDecoration(color: Color(0x00000000)),
    end: const BoxDecoration(color: Color(0x33000000)),
  );

  late CurvedAnimation _enter;
  late CurvedAnimation _leave;

  @override
  void initState() {
    super.initState();
    _createCurves();
  }

  @override
  void didUpdateWidget(_SmoothPageTransition old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation ||
        old.secondaryAnimation != widget.secondaryAnimation) {
      _disposeCurves();
      _createCurves();
    }
  }

  @override
  void dispose() {
    _disposeCurves();
    super.dispose();
  }

  /// Both directions start quickly and settle gently.
  void _createCurves() {
    CurvedAnimation curved(Animation<double> parent) => CurvedAnimation(
      parent: parent,
      curve: Curves.fastEaseInToSlowEaseOut,
      reverseCurve: Curves.fastEaseInToSlowEaseOut.flipped,
    );
    _enter = curved(widget.animation);
    _leave = curved(widget.secondaryAnimation);
  }

  void _disposeCurves() {
    _enter.dispose();
    _leave.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _leave,
      // Navy shows around the old page as it sinks back.
      builder: (_, child) => ColoredBox(
        color: _leave.isDismissed ? Colors.transparent : AppColors.navy,
        child: child,
      ),
      child: SlideTransition(
        position: _leave.drive(_leaveOffset),
        child: ScaleTransition(
          scale: _leave.drive(_sink),
          child: SlideTransition(
            position: _enter.drive(_enterOffset),
            child: DecoratedBoxTransition(
              decoration: _enter.drive(_shadow),
              child: AnimatedBuilder(
                animation: Listenable.merge([_enter, _leave]),
                builder: (_, child) {
                  final corners =
                      _enterCorners.evaluate(_enter)! +
                      _leaveCorners.evaluate(_leave)!;
                  return ClipRRect(
                    borderRadius: corners,
                    clipBehavior: corners == BorderRadius.zero
                        ? Clip.none
                        : Clip.antiAlias,
                    child: child,
                  );
                },
                child: DecoratedBoxTransition(
                  decoration: _leave.drive(_dim),
                  position: DecorationPosition.foreground,
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
