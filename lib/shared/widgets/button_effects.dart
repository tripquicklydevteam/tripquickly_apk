/// The moving parts shared by the onboarding Next button and the main button.
library;

import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';

/// Two arrows that light up one after the other while nudging forward.
class RunningArrows extends StatelessWidget {
  const RunningArrows({super.key, required this.color, required this.time});

  final Color color;

  /// Position in the idle loop, from 0 to 1. The arrows run twice per loop.
  final double time;

  @override
  Widget build(BuildContext context) {
    Widget arrow(double delay) {
      final wave = 0.5 + 0.5 * math.sin((time * 2 - delay) * 2 * math.pi);
      return Transform.translate(
        offset: Offset(3 * wave - 1.5, 0),
        child: Icon(
          Icons.chevron_right_rounded,
          color: color.withValues(alpha: color.a * (0.45 + 0.55 * wave)),
          size: 30,
        ),
      );
    }

    return SizedBox(
      width: 42,
      height: 30,
      child: Stack(
        children: [
          Positioned(left: 0, child: arrow(0)),
          Positioned(right: 0, child: arrow(0.2)),
        ],
      ),
    );
  }
}

/// The rounded-square shape of the app's animated buttons.
RRect roundedButton(Rect rect) =>
    RRect.fromRectAndRadius(rect, Radius.circular(rect.height * 0.32));

/// The button face: a circle of the next gradient growing over the last one.
class ButtonFillPainter extends CustomPainter {
  const ButtonFillPainter({
    required this.wasFlash,
    required this.flash,
    required this.gradient,
    required this.rest,
    required this.shine,
    this.base = AppGradients.button,
  });

  final bool wasFlash;

  /// The bright colour.
  final LinearGradient gradient;

  /// The resting colour.
  final LinearGradient base;

  /// How far it, and then the resting colour, have spread, from 0 to 1.
  final double flash;
  final double rest;

  /// Position in the idle loop. The shine crosses in the first part of it.
  final double shine;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = rect.bottomRight.distance / 2;
    final flashPaint = Paint()..shader = gradient.createShader(rect);
    final basePaint = Paint()..shader = base.createShader(rect);

    canvas.clipRRect(roundedButton(rect));
    // Once a circle covers the face, start from its colour. Otherwise the old
    // colour shows as a thin fringe around the edge.
    final isFlashBase = rest < 1 && (flash == 1 || wasFlash);
    canvas.drawRect(rect, isFlashBase ? flashPaint : basePaint);
    canvas.drawCircle(rect.center, radius * flash, flashPaint);
    canvas.drawCircle(rect.center, radius * rest, basePaint);

    final sweep = shine / 0.4;
    if (sweep <= 0 || sweep >= 1) return;
    final band = size.height * 0.35;
    final x = lerpDouble(-band * 2, size.width + band, sweep)!;
    canvas.drawPath(
      Path()
        ..moveTo(x + band, 0)
        ..lineTo(x + band * 2, 0)
        ..lineTo(x + band, size.height)
        ..lineTo(x, size.height)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );
  }

  @override
  bool shouldRepaint(ButtonFillPainter old) =>
      old.wasFlash != wasFlash ||
      old.flash != flash ||
      old.gradient != gradient ||
      old.base != base ||
      old.rest != rest ||
      old.shine != shine;
}

/// Sparks that fly out from under the button when it lands.
class ButtonSparksPainter extends CustomPainter {
  const ButtonSparksPainter(this.progress, this.color);

  final double progress;
  final Color color;

  static const _count = 12;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final spread = Curves.easeOutCubic.transform(progress);
    for (var i = 0; i < _count; i++) {
      final angle = 2 * math.pi * (i + 0.5) / _count;
      final start = Offset(
        size.width / 2 * math.cos(angle),
        size.height / 2 * math.sin(angle),
      );
      final reach = i.isEven ? 26.0 : 16.0;
      canvas.drawCircle(
        size.center(start + Offset.fromDirection(angle, reach * spread)),
        (i.isEven ? 3.5 : 2.5) * (1 - progress),
        Paint()..color = i.isEven ? color : AppColors.blue,
      );
    }
  }

  @override
  bool shouldRepaint(ButtonSparksPainter old) =>
      old.progress != progress || old.color != color;
}

/// An outline in [count] segments, filled clockwise from the top, with soft
/// rings spreading out from it.
class ButtonOutlinePainter extends CustomPainter {
  const ButtonOutlinePainter({
    required this.pulse,
    required this.count,
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  /// Position in the idle loop, or null when the rings are off.
  final double? pulse;
  final int count;
  final double progress;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 3.0;
    const gap = 9.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    if (pulse case final pulse?) {
      for (final delay in [0.0, 0.5]) {
        final t = (pulse + delay) % 1;
        canvas.drawRRect(
          roundedButton(rect.inflate(12 * t)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = color.withValues(alpha: 0.35 * (1 - t)),
        );
      }
    }

    final corner = Radius.circular(rect.height * 0.32);
    final path = Path()
      ..moveTo(rect.center.dx, rect.top)
      ..lineTo(rect.right - corner.x, rect.top)
      ..arcToPoint(Offset(rect.right, rect.top + corner.y), radius: corner)
      ..lineTo(rect.right, rect.bottom - corner.y)
      ..arcToPoint(Offset(rect.right - corner.x, rect.bottom), radius: corner)
      ..lineTo(rect.left + corner.x, rect.bottom)
      ..arcToPoint(Offset(rect.left, rect.bottom - corner.y), radius: corner)
      ..lineTo(rect.left, rect.top + corner.y)
      ..arcToPoint(Offset(rect.left + corner.x, rect.top), radius: corner)
      ..close();

    final metric = path.computeMetrics().first;
    final segment = metric.length / count;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < count; i++) {
      final start = segment * i + gap / 2;
      final length = segment - gap;
      canvas.drawPath(
        metric.extractPath(start, start + length),
        paint..color = trackColor,
      );
      final filled = (progress - i).clamp(0.0, 1.0);
      if (filled > 0) {
        canvas.drawPath(
          metric.extractPath(start, start + length * filled),
          paint..color = color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(ButtonOutlinePainter old) =>
      old.pulse != pulse ||
      old.count != count ||
      old.progress != progress ||
      old.color != color ||
      old.trackColor != trackColor;
}
