import 'package:material_ui/material_ui.dart';

/// Dissolves the splash into [screen]. The background arrives first, then
/// anything wrapped in [RouteEntrance] rises into place.
Route<void> splashRoute(Widget screen) {
  return PageRouteBuilder<void>(
    transitionDuration: splashExitDuration,
    pageBuilder: (_, _, _) => screen,
    transitionsBuilder: (_, animation, _, child) => FadeTransition(
      opacity: animation.drive(
        CurveTween(curve: const Interval(0, 0.55, curve: Curves.easeInOut)),
      ),
      child: child,
    ),
  );
}

const splashExitDuration = Duration(milliseconds: 1600);

/// Fades and lifts [child] into place during the part of its route's opening
/// animation from [begin] to [end].
class RouteEntrance extends StatelessWidget {
  const RouteEntrance({
    super.key,
    required this.begin,
    required this.end,
    this.rise = 48,
    required this.child,
  });

  final double begin;
  final double end;

  /// How far below its place [child] starts.
  final double rise;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    final curve = Interval(begin, end, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: animation,
      builder: (_, child) {
        final t = curve.transform(animation.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, rise * (1 - t)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
