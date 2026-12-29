import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/widgets/travel_backdrop.dart';

/// Opens [screen] behind a plane that flies across, drawing the new screen in
/// after it. For moving to a new part of the app, such as from login to home.
Route<void> flightRoute(Widget screen) {
  return PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 1000),
    pageBuilder: (_, _, _) => screen,
    transitionsBuilder: (context, animation, _, child) {
      if (MediaQuery.disableAnimationsOf(context)) {
        return FadeTransition(opacity: animation, child: child);
      }
      final progress = animation.drive(
        CurveTween(curve: Curves.easeInOutCubic),
      );
      return CustomPaint(
        foregroundPainter: _FlightPainter(progress),
        child: ClipPath(clipper: _FlightClipper(progress), child: child),
      );
    },
  );
}

/// Room for the ribbon and plane to start and finish out of sight.
const _margin = 120.0;

/// Everything left of a curved edge that crosses the screen, moved [behind]
/// pixels back.
Path _flownArea(Size size, double progress, {double behind = 0}) {
  final x = -_margin + (size.width + _margin * 2) * progress - behind;
  final bulge = 70 * math.sin(progress * math.pi);
  return Path()
    ..moveTo(-_margin * 2, 0)
    ..lineTo(x - bulge, 0)
    ..quadraticBezierTo(x + bulge, size.height / 2, x - bulge, size.height)
    ..lineTo(-_margin * 2, size.height)
    ..close();
}

class _FlightClipper extends CustomClipper<Path> {
  const _FlightClipper(this.progress) : super(reclip: progress);

  final Animation<double> progress;

  @override
  Path getClip(Size size) => progress.isCompleted
      ? (Path()..addRect(Offset.zero & size))
      : _flownArea(size, progress.value);

  @override
  bool shouldReclip(_FlightClipper old) => old.progress != progress;
}

class _FlightPainter extends CustomPainter {
  const _FlightPainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (!progress.isAnimating) return;
    final t = progress.value;
    void ribbon(double from, double to, Paint paint) => canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        _flownArea(size, t, behind: from),
        _flownArea(size, t, behind: to),
      ),
      paint,
    );
    canvas.clipRect(Offset.zero & size);
    ribbon(
      -1,
      46,
      Paint()..shader = AppGradients.hero.createShader(Offset.zero & size),
    );
    ribbon(46, 54, Paint()..color = AppColors.cyan);

    // The curve's furthest point is halfway down the screen.
    final x = -_margin + (size.width + _margin * 2) * t;
    paintPlane(
      canvas,
      Offset(x + 6, size.height / 2),
      angle: 0,
      size: 68,
      color: AppColors.cyan,
    );
  }

  @override
  bool shouldRepaint(_FlightPainter old) => old.progress != progress;
}
