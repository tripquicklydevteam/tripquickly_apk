import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// One continuous travel landscape that sits behind every onboarding page.
///
/// Each page is a window onto the same scene, so the hills and the
/// bridge carry on from one page to the next. Distant layers scroll more slowly
/// than near ones to give depth.
class TravelPanorama extends StatelessWidget {
  const TravelPanorama({
    super.key,
    required this.controller,
    required this.groundTop,
  });

  final PageController controller;

  /// Where the plain ground behind the text begins, as a fraction of height.
  final double groundTop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _PanoramaPainter(
          controller: controller,
          groundTop: groundTop,
          isDark: theme.brightness == Brightness.dark,
          groundColor: theme.colorScheme.surface,
        ),
      ),
    );
  }
}

class _PanoramaPainter extends CustomPainter {
  _PanoramaPainter({
    required this.controller,
    required this.groundTop,
    required this.isDark,
    required this.groundColor,
  }) : super(repaint: controller);

  final PageController controller;
  final double groundTop;
  final bool isDark;
  final Color groundColor;

  static const _pages = 4;

  // Top and horizon sky colours for each page: the day passes as you swipe.
  static const _lightSky = [
    (Color(0xFF7FD0EE), Color(0xFFE3F6FC)),
    (Color(0xFF86CDF5), Color(0xFFEAF6FF)),
    (Color(0xFFA9C4F2), Color(0xFFFDE8E0)),
    (Color(0xFFFFC48C), Color(0xFFFFF0D2)),
  ];
  static const _darkSky = [
    (Color(0xFF081120), Color(0xFF254167)),
    (Color(0xFF0A1430), Color(0xFF2C4478)),
    (Color(0xFF120F30), Color(0xFF453A72)),
    (Color(0xFF170F2C), Color(0xFF66406F)),
  ];

  late double _w, _h, _page;

  @override
  void paint(Canvas canvas, Size size) {
    _w = size.width;
    _h = size.height;
    _page = controller.hasClients && controller.position.haveDimensions
        ? (controller.page ?? 0).clamp(0.0, _pages - 1.0)
        : controller.initialPage.toDouble();

    canvas.clipRect(Offset.zero & size);
    _sky(canvas);
    _clouds(canvas);
    _mountains(canvas);
    _landmarks(canvas);
    _hills(canvas);
    _ground(canvas);
  }

  double get _groundY => _h * groundTop;

  /// Size unit for the scenery, so it keeps its proportions on any screen.
  double get _unit => _groundY / 480;

  double _x(double world, double speed) => (world - _page * speed) * _w;

  /// A filled shape whose top edge follows [top] across the visible scene.
  void _band(
    Canvas canvas,
    double speed,
    Paint paint,
    double Function(double world) top,
  ) {
    final path = Path()..moveTo(0, _h);
    for (var x = 0.0; x <= _w + 6; x += 6) {
      path.lineTo(x, top(x / _w + _page * speed));
    }
    path
      ..lineTo(_w + 6, _h)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _sky(Canvas canvas) {
    final skies = isDark ? _darkSky : _lightSky;
    final i = _page.floor().clamp(0, _pages - 2);
    final t = _page - i;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, _w, _h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(skies[i].$1, skies[i + 1].$1, t)!,
            Color.lerp(skies[i].$2, skies[i + 1].$2, t)!,
          ],
        ).createShader(Rect.fromLTWH(0, 0, _w, _groundY)),
    );

    if (isDark) {
      final random = math.Random(7);
      for (var n = 0; n < 90; n++) {
        final x = _x(random.nextDouble() * 1.6, 0.15);
        final y = random.nextDouble() * _groundY * 0.7;
        final r = 0.5 + random.nextDouble();
        canvas.drawCircle(
          Offset(x, y),
          r,
          Paint()..color = Colors.white.withValues(alpha: 0.25 + r * 0.3),
        );
      }
    }

    // The sun (or moon) climbs, then sinks towards the last page.
    final p = _page / (_pages - 1);
    final center = Offset(
      _w * (0.86 - 0.72 * p),
      _groundY * (0.42 - 0.18 * math.sin(p * math.pi)),
    );
    final color = isDark ? const Color(0xFFFFF1CF) : const Color(0xFFFFE08A);
    for (final (scale, alpha) in [(2.2, 0.15), (1.5, 0.25), (1.0, 1.0)]) {
      canvas.drawCircle(
        center,
        26 * _unit * scale,
        Paint()..color = color.withValues(alpha: alpha),
      );
    }
  }

  void _clouds(Canvas canvas) {
    final paint = Paint()
      ..color = isDark ? const Color(0x336E8FBF) : const Color(0xB3FFFFFF);
    const clouds = [
      (0.1, 0.27, 1.0),
      (0.85, 0.36, 0.8),
      (1.15, 0.24, 1.1),
      (1.6, 0.38, 0.9),
      (2.0, 0.28, 1.0),
    ];
    for (final (world, y, scale) in clouds) {
      final s = scale * _unit;
      final c = Offset(_x(world, 0.4), _groundY * y);
      // One path, so the overlapping puffs don't show through each other.
      final cloud = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: c, width: 110 * s, height: 26 * s),
            Radius.circular(13 * s),
          ),
        )
        ..addOval(
          Rect.fromCircle(center: c + Offset(-18 * s, -12 * s), radius: 20 * s),
        )
        ..addOval(
          Rect.fromCircle(center: c + Offset(14 * s, -16 * s), radius: 25 * s),
        );
      canvas.drawPath(cloud, paint);
    }
  }

  void _mountains(Canvas canvas) {
    const speed = 0.3;
    final rock = isDark ? const Color(0xFF2F4A78) : const Color(0xFFA9CFE6);
    final snow = isDark ? const Color(0xFF6D86B3) : const Color(0xFFF4FBFF);
    const peaks = [
      (0.02, 150.0),
      (0.32, 205.0),
      (0.62, 140.0),
      (0.95, 190.0),
      (1.25, 150.0),
      (1.6, 200.0),
      (1.9, 160.0),
    ];
    for (final (world, peakHeight) in peaks) {
      final x = _x(world, speed);
      final height = peakHeight * _unit;
      final half = height * 1.05;
      final top = _groundY - height;
      canvas.drawPath(
        Path()
          ..moveTo(x - half, _groundY)
          ..lineTo(x, top)
          ..lineTo(x + half, _groundY)
          ..close(),
        Paint()..color = rock,
      );
      final cap = height * 0.24;
      canvas.drawPath(
        Path()
          ..moveTo(x, top)
          ..lineTo(x + cap * 1.05, top + cap)
          ..lineTo(x + cap * 0.4, top + cap * 0.75)
          ..lineTo(x, top + cap * 1.15)
          ..lineTo(x - cap * 0.45, top + cap * 0.75)
          ..lineTo(x - cap * 1.05, top + cap)
          ..close(),
        Paint()..color = snow,
      );
    }
  }

  void _landmarks(Canvas canvas) {
    const speed = 0.7;
    final color = isDark ? const Color(0xFF3B5B92) : const Color(0xFF7DB3D3);
    final fill = Paint()..color = color;
    final base = _groundY - 40 * _unit;

    void at(double world, VoidCallback draw) {
      canvas.save();
      canvas.translate(_x(world, speed), base);
      canvas.scale(_unit);
      draw();
      canvas.restore();
    }

    // Domed palace with minarets.
    at(0.12, () {
      canvas.drawRect(const Rect.fromLTRB(-34, -46, 34, 60), fill);
      canvas.drawPath(
        Path()
          ..moveTo(-20, -46)
          ..cubicTo(-36, -74, -10, -84, 0, -104)
          ..cubicTo(10, -84, 36, -74, 20, -46)
          ..close(),
        fill,
      );
      for (final dx in [-50.0, 50.0]) {
        canvas.drawRect(Rect.fromLTRB(dx - 4, -74, dx + 4, 60), fill);
        canvas.drawCircle(Offset(dx, -76), 6, fill);
      }
    });

    // Lattice tower.
    at(0.88, () {
      canvas.drawPath(
        Path()
          ..moveTo(-34, 20)
          ..quadraticBezierTo(-8, -50, -3, -150)
          ..lineTo(3, -150)
          ..quadraticBezierTo(8, -50, 34, 20)
          ..lineTo(20, 20)
          ..quadraticBezierTo(0, -30, -20, 20)
          ..close(),
        fill,
      );
      canvas.drawRect(const Rect.fromLTRB(-20, -34, 20, -28), fill);
      canvas.drawRect(const Rect.fromLTRB(-11, -80, 11, -75), fill);
    });

    // Suspension bridge, long enough to join two pages.
    at(1.38, () {
      canvas.drawRect(const Rect.fromLTRB(-190, -22, 190, -14), fill);
      for (final dx in [-90.0, 90.0]) {
        canvas.drawRect(Rect.fromLTRB(dx - 5, -108, dx + 5, 60), fill);
      }
      canvas.drawPath(
        Path()
          ..moveTo(-190, -20)
          ..quadraticBezierTo(-120, -40, -90, -106)
          ..quadraticBezierTo(0, 40, 90, -106)
          ..quadraticBezierTo(120, -40, 190, -20),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    });

    // City skyline.
    at(2.02, () {
      const towers = [
        (-88.0, 70.0),
        (-58.0, 112.0),
        (-28.0, 84.0),
        (2.0, 140.0),
        (32.0, 96.0),
        (62.0, 64.0),
      ];
      for (final (left, height) in towers) {
        canvas.drawRect(Rect.fromLTRB(left, -height, left + 26, 60), fill);
      }
      canvas.drawRect(const Rect.fromLTRB(13, -166, 17, -140), fill);
    });

    // Sail-shaped seaside hotel.
    at(2.68, () {
      canvas.drawPath(
        Path()
          ..moveTo(-20, 60)
          ..lineTo(-20, -130)
          ..quadraticBezierTo(44, -80, 40, 60)
          ..close(),
        fill,
      );
      canvas.drawRect(const Rect.fromLTRB(-24, -150, -19, 60), fill);
    });
  }

  double _hillTop(double world) =>
      _groundY -
      (52 + 15 * math.sin(world * 4.1) + 8 * math.sin(world * 9.7 + 1)) * _unit;

  void _hills(Canvas canvas) {
    const speed = 0.85;
    // Green valley at the start of the trip, golden sand at the end.
    final colors = isDark
        ? const [Color(0xFF1C4A4F), Color(0xFF23506A), Color(0xFF6B5A63)]
        : const [Color(0xFF7CC58F), Color(0xFF69BFA6), Color(0xFFF3D08C)];
    _band(
      canvas,
      speed,
      Paint()
        ..shader = LinearGradient(
          colors: colors,
          stops: const [0, 0.55, 0.85],
        ).createShader(Rect.fromLTWH(_x(0, speed), 0, _w * 3.55, _h)),
      _hillTop,
    );

    final leaf = Paint()
      ..color = isDark ? const Color(0xFF2B6B63) : const Color(0xFF3E9C78);
    final trunk = Paint()
      ..color = isDark ? const Color(0xFF4A4250) : const Color(0xFF8A6A50)
      ..strokeWidth = 4 * _unit
      ..strokeCap = StrokeCap.round;

    for (final world in [0.05, 0.2, 0.78, 0.92, 1.04, 1.22, 1.7, 1.88]) {
      final foot = Offset(_x(world, speed), _hillTop(world) + 5 * _unit);
      canvas.drawLine(foot, foot.translate(0, -16 * _unit), trunk);
      canvas.drawPath(
        Path()
          ..moveTo(foot.dx - 13 * _unit, foot.dy - 12 * _unit)
          ..lineTo(foot.dx, foot.dy - 54 * _unit)
          ..lineTo(foot.dx + 13 * _unit, foot.dy - 12 * _unit)
          ..close(),
        leaf,
      );
    }

    final frond = Path()
      ..quadraticBezierTo(16 * _unit, -10 * _unit, 32 * _unit, 3 * _unit)
      ..quadraticBezierTo(16 * _unit, 0, 0, 3 * _unit)
      ..close();
    for (final world in [2.05, 2.52, 2.68, 3.42, 3.5]) {
      final foot = Offset(_x(world, speed), _hillTop(world) + 5 * _unit);
      final top = foot.translate(9 * _unit, -62 * _unit);
      canvas.drawLine(foot, top, trunk);
      for (final angle in [-0.2, -0.9, -2.2, -2.95, 0.5, 2.6]) {
        canvas.save();
        canvas.translate(top.dx, top.dy);
        canvas.rotate(angle);
        canvas.drawPath(frond, leaf);
        canvas.restore();
      }
    }
  }

  void _ground(Canvas canvas) {
    double wave(double world) =>
        _groundY + 12 * _unit * math.sin(world * math.pi * 1.4 + 0.6);
    _band(
      canvas,
      1,
      Paint()..color = groundColor.withValues(alpha: 0.45),
      (world) => wave(world + 0.35) - 12 * _unit,
    );
    _band(canvas, 1, Paint()..color = groundColor, wave);
  }

  @override
  bool shouldRepaint(_PanoramaPainter old) =>
      old.controller != controller ||
      old.groundTop != groundTop ||
      old.isDark != isDark ||
      old.groundColor != groundColor;
}
