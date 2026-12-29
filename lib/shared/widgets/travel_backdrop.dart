import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/constants/app_images.dart';
import 'package:tripquickly/core/theme/app_colors.dart';

/// The app's blue gradient with a living travel scene behind [child].
class TravelBackdrop extends StatelessWidget {
  const TravelBackdrop({
    super.key,
    this.borderRadius = BorderRadius.zero,
    this.hasPlane = true,
    required this.child,
  });

  final BorderRadius borderRadius;
  final bool hasPlane;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: borderRadius,
    child: DecoratedBox(
      decoration: const BoxDecoration(gradient: AppGradients.hero),
      child: Stack(
        children: [
          Positioned.fill(child: TravelScenery(hasPlane: hasPlane)),
          child,
        ],
      ),
    ),
  );
}

/// Drifting clouds, a line drawing of famous places around the world gliding
/// past, and a plane crossing from side to side. Meant for blue surfaces.
///
/// Stands still when animations are turned off, and pauses while hidden.
class TravelScenery extends StatefulWidget {
  const TravelScenery({super.key, this.hasPlane = true});

  /// Off where a plane already circles the logo.
  final bool hasPlane;

  @override
  State<TravelScenery> createState() => _TravelSceneryState();
}

class _TravelSceneryState extends State<TravelScenery>
    with SingleTickerProviderStateMixin {
  /// Shared by every scene, so the next screen carries on where this one is.
  /// Starts with the plane in view.
  static double _clock = 2;

  late final Ticker _ticker = createTicker(_tick);
  final _time = ValueNotifier<double>(_clock);
  Duration _last = Duration.zero;

  ImageStream? _stream;
  late final _listener = ImageStreamListener(
    (info, _) => setState(() {
      _art?.dispose();
      _art = info.image;
    }),
    onError: (_, _) {},
  );
  ui.Image? _art;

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
    final stream = const AssetImage(AppImages.worldPlaces)
        .resolve(createLocalImageConfiguration(context));
    if (stream.key != _stream?.key) {
      _stream?.removeListener(_listener);
      _stream = stream..addListener(_listener);
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _ticker.stop();
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _art?.dispose();
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _SceneryPainter(
        time: _time,
        art: _art,
        hasPlane: widget.hasPlane,
      ),
    ),
  );
}

class _SceneryPainter extends CustomPainter {
  _SceneryPainter({
    required this.time,
    required this.art,
    required this.hasPlane,
  }) : super(repaint: time);

  /// In seconds.
  final ValueNotifier<double> time;
  final ui.Image? art;
  final bool hasPlane;

  static const _flightSeconds = 9.0;
  static const _flightEvery = 13.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.clipRect(Offset.zero & size);
    _sparkles(canvas, size);
    _clouds(canvas, size);
    _landscape(canvas, size);
    if (hasPlane) _flight(canvas, size);
  }

  void _sparkles(Canvas canvas, Size size) {
    final random = math.Random(5);
    for (var i = 0; i < 18; i++) {
      final center = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height * 0.6,
      );
      final twinkle = 0.5 + 0.5 * math.sin(time.value * 1.6 + i * 1.9);
      canvas.drawCircle(
        center,
        0.8 + random.nextDouble() * 0.8,
        Paint()..color = Colors.white.withValues(alpha: 0.1 + 0.45 * twinkle),
      );
    }
  }

  void _clouds(Canvas canvas, Size size) {
    // Start, height, size and speed in pixels a second. Bigger is nearer.
    const clouds = [
      (0.10, 0.34, 0.6, 6.0),
      (0.55, 0.22, 0.45, 4.0),
      (0.85, 0.52, 0.9, 10.0),
    ];
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.13);
    for (final (start, y, scale, speed) in clouds) {
      final margin = 70 * scale;
      final x =
          (start * size.width + time.value * speed) %
              (size.width + margin * 2) -
          margin;
      canvas.save();
      canvas.translate(x, size.height * y);
      canvas.scale(scale);
      canvas.drawPath(_cloud, paint);
      canvas.restore();
    }
  }

  static final _cloud = Path()
    ..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-58, -13, 58, 13),
        const Radius.circular(13),
      ),
    )
    ..addOval(Rect.fromCircle(center: const Offset(-18, -12), radius: 20))
    ..addOval(Rect.fromCircle(center: const Offset(16, -16), radius: 26));

  void _landscape(Canvas canvas, Size size) {
    final art = this.art;
    if (art == null) return;
    final height = math.min(size.height * 0.62, 110.0);
    final width = height * art.width / art.height;
    final paint = Paint()
      ..filterQuality = FilterQuality.medium
      ..colorFilter = ColorFilter.mode(
        Colors.white.withValues(alpha: 0.42),
        BlendMode.srcIn,
      );
    final source = Rect.fromLTWH(
      0,
      0,
      art.width.toDouble(),
      art.height.toDouble(),
    );
    final travelled = time.value * 14;
    // Every other copy is mirrored, so the drawing joins up with itself.
    for (
      var i = (travelled / width).floor();
      i * width - travelled < size.width;
      i++
    ) {
      canvas.save();
      canvas.translate(i * width - travelled, size.height - height);
      if (i.isOdd) {
        canvas.translate(width, 0);
        canvas.scale(-1, 1);
      }
      canvas.drawImageRect(
        art,
        source,
        Rect.fromLTWH(0, 0, width, height),
        paint,
      );
      canvas.restore();
    }
  }

  void _flight(Canvas canvas, Size size) {
    final progress = (time.value % _flightEvery) / _flightSeconds;
    if (progress > 1.3) return;
    Offset at(double t) => Offset(
      -30 + (size.width + 60) * t,
      size.height * (0.42 - 0.22 * math.sin(t * math.pi * 0.9)),
    );

    for (var i = 1; i <= 16; i++) {
      canvas.drawCircle(
        at(progress - 0.03 - i * 0.017),
        1.3,
        Paint()..color = Colors.white.withValues(alpha: 0.5 * (1 - i / 17)),
      );
    }
    final position = at(progress);
    final ahead = at(progress + 0.01) - position;
    paintPlane(
      canvas,
      position,
      angle: ahead.direction,
      size: 22,
      color: AppColors.cyan,
    );
  }

  @override
  bool shouldRepaint(_SceneryPainter old) =>
      old.time != time || old.art != art || old.hasPlane != hasPlane;
}

/// Draws a plane centred on [position], flying towards [angle].
void paintPlane(
  Canvas canvas,
  Offset position, {
  required double angle,
  required double size,
  required Color color,
}) {
  const icon = Icons.flight_rounded;
  final plane = TextPainter(
    text: TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        fontSize: size,
        color: color,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  canvas.save();
  canvas.translate(position.dx, position.dy);
  // The icon points up.
  canvas.rotate(angle + math.pi / 2);
  plane.paint(canvas, Offset(-plane.width / 2, -plane.height / 2));
  canvas.restore();
  plane.dispose();
}
