import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/constants/app_images.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/widgets/travel_backdrop.dart';

/// The TripQuickly logo with a plane circling it.
class FlyingLogo extends StatelessWidget {
  const FlyingLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) =>
      LogoOrbit(size: size, child: const _Logo());
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Image.asset(
        AppImages.logo,
        filterQuality: FilterQuality.medium,
        semanticLabel: 'TripQuickly',
      ),
    );
  }
}

/// A plane circling a round logo on a tilted oval path.
///
/// It crosses in front of the logo from lower left to upper right, the way the
/// plane inside the logo flies, and goes back behind it, out of sight.
class LogoOrbit extends StatefulWidget {
  const LogoOrbit({super.key, required this.size, required this.child});

  /// Width and height of the logo. The path reaches about as far again on each
  /// side.
  final double size;
  final Widget child;

  @override
  State<LogoOrbit> createState() => _LogoOrbitState();
}

class _LogoOrbitState extends State<LogoOrbit>
    with SingleTickerProviderStateMixin {
  /// Shared, so the next screen carries on where this one is. Starts with the
  /// plane in front.
  static double _clock = 4.4;

  late final Ticker _ticker = createTicker(_tick);
  final _time = ValueNotifier<double>(_clock);
  Duration _last = Duration.zero;

  void _tick(Duration elapsed) {
    // Skips the time spent hidden, so nothing jumps on return.
    final step = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    _time.value += math.min(step, 0.1);
    _clock = _time.value;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ticker.stop();
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _OrbitPainter(_time, isFront: false),
      foregroundPainter: _OrbitPainter(_time, isFront: true),
      child: SizedBox.square(dimension: widget.size, child: widget.child),
    ),
  );
}

/// Draws the half of the path in front of the logo, or the half behind it.
class _OrbitPainter extends CustomPainter {
  _OrbitPainter(this.time, {required this.isFront}) : super(repaint: time);

  /// In seconds.
  final ValueNotifier<double> time;
  final bool isFront;

  static const _seconds = 7.0;
  static const _tilt = -28 * math.pi / 180;

  /// Half the length and height of the oval, in logo radiuses.
  static const _length = 2.15;
  static const _height = 0.63;

  @override
  void paint(Canvas canvas, Size size) {
    if (!isFront) {
      _draw(canvas, size, AppColors.cyan, Colors.white);
      return;
    }
    // Light on the blue header, and dark where it crosses the white logo.
    final logo = Path()..addOval(Offset.zero & size);
    final around = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect((Offset.zero & size).inflate(size.width * 2))
      ..addPath(logo, Offset.zero);
    canvas
      ..save()
      ..clipPath(around);
    _draw(canvas, size, AppColors.cyan, Colors.white);
    canvas
      ..restore()
      ..save()
      ..clipPath(logo);
    _draw(canvas, size, AppColors.blue, AppColors.blue);
    canvas.restore();
  }

  void _draw(Canvas canvas, Size size, Color planeColor, Color trailColor) {
    final center = size.center(Offset.zero);
    final a = size.width / 2 * _length;
    final b = size.width / 2 * _height;
    Offset at(double angle) {
      final flat = Offset(a * math.cos(angle), b * math.sin(angle));
      return center +
          Offset(
            flat.dx * math.cos(_tilt) - flat.dy * math.sin(_tilt),
            flat.dx * math.sin(_tilt) + flat.dy * math.cos(_tilt),
          );
    }

    bool isHere(double angle) => (math.sin(angle) >= 0) == isFront;

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(_tilt)
      ..drawArc(
        Rect.fromCenter(center: Offset.zero, width: a * 2, height: b * 2),
        isFront ? 0 : math.pi,
        math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = trailColor.withValues(alpha: isFront ? 0.35 : 0.2),
      )
      ..restore();

    final now = -time.value / _seconds * 2 * math.pi;
    const dots = 24;
    for (var i = 1; i <= dots; i++) {
      final angle = now + 0.14 + i * 0.065;
      if (!isHere(angle)) continue;
      final fade = 1 - i / (dots + 1);
      canvas.drawCircle(
        at(angle),
        1.5 * fade + 0.4,
        Paint()..color = trailColor.withValues(alpha: 0.85 * fade),
      );
    }
    if (!isHere(now)) return;
    paintPlane(
      canvas,
      at(now),
      angle: (at(now - 0.01) - at(now)).direction,
      // Larger when nearer.
      size: 22 + 5 * math.sin(now),
      color: planeColor,
    );
  }

  @override
  bool shouldRepaint(_OrbitPainter old) =>
      old.time != time || old.isFront != isFront;
}
