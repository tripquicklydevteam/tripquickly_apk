import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';

typedef FlightStop = ({IconData icon, String label});

/// The page navigation: a straight flight line with one stop per page.
///
/// Tapping a stop flies there, and dragging anywhere along the line pulls the
/// plane and the pages with it. The plane hops from stop to stop leaving a
/// trail, stops grow as it comes near, and tapping the current stop makes it
/// fly a loop.
class FlightProgress extends StatefulWidget {
  const FlightProgress({
    super.key,
    required this.stops,
    required this.page,
    required this.onSelected,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  final List<FlightStop> stops;

  /// The page position. Fractions put the plane between two stops.
  final double page;

  final ValueChanged<int> onSelected;
  final VoidCallback onDragStart;

  /// Called with how far the plane was dragged, in pages.
  final ValueChanged<double> onDragUpdate;
  final VoidCallback onDragEnd;

  static const height = 56.0;
  static const width = 264.0;

  /// Tap area of each stop. The first and last are centred this far in.
  static const _stopWidth = 48.0;
  static const _lineY = 38.0;

  @override
  State<FlightProgress> createState() => _FlightProgressState();
}

class _FlightProgressState extends State<FlightProgress>
    with TickerProviderStateMixin {
  /// Draws the line and pops the stops up when the screen opens.
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  /// Keeps the plane hovering and the next stop pulsing.
  late final AnimationController _hover = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );

  /// The opening animation of the screen this is on.
  Animation<double>? _entrance;

  bool _isGoingBack = false;
  bool _isDragging = false;
  int? _pressed;

  double get _spacing =>
      (FlightProgress.width - FlightProgress._stopWidth) /
      (widget.stops.length - 1);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
      _loop.reset();
      _hover.reset();
    } else if (!_hover.isAnimating) {
      _hover.repeat();
      _entrance = ModalRoute.of(context)?.animation
        ?..addStatusListener(_startIntro);
      // On its first frame a new screen reports that it has already opened.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _startIntro(_entrance?.status ?? AnimationStatus.completed);
        }
      });
    }
  }

  /// Waits for the screen to finish opening, so the intro is seen.
  void _startIntro(AnimationStatus status) {
    if (status.isCompleted) _intro.forward();
  }

  @override
  void didUpdateWidget(FlightProgress old) {
    super.didUpdateWidget(old);
    final isAtStop = (widget.page - widget.page.round()).abs() < 0.01;
    if (isAtStop) {
      _isGoingBack = false;
    } else if (widget.page != old.page) {
      _isGoingBack = widget.page < old.page;
    }
  }

  @override
  void dispose() {
    _entrance?.removeStatusListener(_startIntro);
    _intro.dispose();
    _hover.dispose();
    _loop.dispose();
    super.dispose();
  }

  void _tap(int index) {
    final isHere = (widget.page - index).abs() < 0.01;
    if (!isHere) {
      widget.onSelected(index);
    } else if (!MediaQuery.disableAnimationsOf(context)) {
      _loop.forward(from: 0);
    }
  }

  void _endDrag() {
    setState(() => _isDragging = false);
    widget.onDragEnd();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return RepaintBoundary(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onHorizontalDragStart: (_) {
          setState(() => _isDragging = true);
          widget.onDragStart();
        },
        onHorizontalDragUpdate: (details) =>
            widget.onDragUpdate(details.delta.dx / _spacing),
        onHorizontalDragEnd: (_) => _endDrag(),
        onHorizontalDragCancel: () {
          if (_isDragging) _endDrag();
        },
        child: SizedBox(
          width: FlightProgress.width,
          height: FlightProgress.height,
          child: TweenAnimationBuilder(
            tween: Tween<double>(end: _isGoingBack ? 1 : 0),
            duration: const Duration(milliseconds: 250),
            builder: (_, turn, _) => TweenAnimationBuilder(
              tween: Tween<double>(end: _isDragging ? 1 : 0),
              duration: const Duration(milliseconds: 180),
              builder: (_, held, _) => AnimatedBuilder(
                animation: Listenable.merge([_intro, _hover, _loop]),
                builder: (_, _) => CustomPaint(
                  painter: _LinePainter(
                    spacing: _spacing,
                    flown: widget.page.clamp(0, widget.stops.length - 1),
                    drawn: _introPart(0, 0.6),
                    color: colors.primary,
                    trackColor: colors.outlineVariant,
                  ),
                  foregroundPainter: _PlanePainter(
                    spacing: _spacing,
                    page: widget.page,
                    turn: turn,
                    held: held,
                    hover: _hover.value,
                    loop: _loop.value,
                    scale: _introPart(0.5, 1, Curves.easeOutBack),
                    color: colors.primary,
                    outline: colors.surface,
                  ),
                  child: Row(
                    children: [
                      for (var i = 0; i < widget.stops.length; i++) ...[
                        if (i > 0) const Spacer(),
                        _stop(i, colors),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _introPart(double begin, double end, [Curve curve = Curves.easeOut]) =>
      Interval(begin, end, curve: curve).transform(_intro.value);

  Widget _stop(int index, ColorScheme colors) {
    final near = (1 - (widget.page - index).abs()).clamp(0.0, 1.0);
    final reached = (widget.page - index + 1).clamp(0.0, 1.0);
    final isDark = colors.brightness == Brightness.dark;
    final (here, onHere) = index == widget.stops.length - 1
        ? (AppColors.gold, AppColors.navy)
        : isDark
        ? (Colors.white, AppColors.navy)
        : (AppColors.navy, Colors.white);
    final fill = Color.lerp(
      Color.lerp(colors.surface, colors.primary, reached),
      here,
      near,
    );
    final iconColor = Color.lerp(
      Color.lerp(colors.onSurfaceVariant, colors.onPrimary, reached),
      onHere,
      near,
    );
    final begin = 0.15 * index;
    final popped = _introPart(begin, begin + 0.5, Curves.easeOutBack);
    // The stop after the plane sends out a ring, inviting a tap.
    final isNext = index == widget.page.round() + 1;

    return Semantics(
      button: true,
      selected: index == widget.page.round(),
      label: widget.stops[index].label,
      excludeSemantics: true,
      onTap: () => _tap(index),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _tap(index),
        onTapDown: (_) => setState(() => _pressed = index),
        onTapUp: (_) => setState(() => _pressed = null),
        onTapCancel: () => setState(() => _pressed = null),
        child: SizedBox(
          width: FlightProgress._stopWidth,
          height: FlightProgress.height,
          // Centres the badge on the line.
          child: Padding(
            padding: const EdgeInsets.only(
              top: FlightProgress._lineY * 2 - FlightProgress.height,
            ),
            child: Center(
              child: AnimatedScale(
                scale: _pressed == index ? 0.75 : 1,
                duration: Duration(milliseconds: _pressed == index ? 90 : 400),
                curve: _pressed == index ? Curves.easeOut : Curves.elasticOut,
                child: Transform.scale(
                  scale: popped * (1 + 0.25 * near),
                  child: CustomPaint(
                    painter: isNext && _hover.isAnimating
                        ? _RingPainter(_hover.value, colors.primary)
                        : null,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: fill,
                        border: Border.all(
                          width: 1.5,
                          color: Color.lerp(
                            colors.outlineVariant,
                            fill,
                            reached,
                          )!,
                        ),
                      ),
                      child: Transform.rotate(
                        angle: 0.25 * math.sin(near * math.pi),
                        child: Icon(
                          widget.stops[index].icon,
                          size: 15,
                          color: iconColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.time, this.color);

  final double time;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      size.center(Offset.zero),
      size.width / 2 + 7 * time,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = color.withValues(alpha: 0.6 * (1 - time)),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.time != time || old.color != color;
}

/// The straight line behind the stops, filled up to the plane.
class _LinePainter extends CustomPainter {
  const _LinePainter({
    required this.spacing,
    required this.flown,
    required this.drawn,
    required this.color,
    required this.trackColor,
  });

  final double spacing;

  /// How many stops along the line the plane is.
  final double flown;

  /// How much of the line has appeared, from 0 to 1.
  final double drawn;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (drawn == 0) return;
    const start = Offset(FlightProgress._stopWidth / 2, FlightProgress._lineY);
    final length = size.width - FlightProgress._stopWidth;
    final paint = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      start,
      start.translate(length * drawn, 0),
      paint..color = trackColor,
    );
    if (flown > 0) {
      canvas.drawLine(
        start,
        start.translate(math.min(spacing * flown, length * drawn), 0),
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.spacing != spacing ||
      old.flown != flown ||
      old.drawn != drawn ||
      old.color != color ||
      old.trackColor != trackColor;
}

/// The plane above the line, and the trail it leaves between stops.
class _PlanePainter extends CustomPainter {
  const _PlanePainter({
    required this.spacing,
    required this.page,
    required this.turn,
    required this.held,
    required this.hover,
    required this.loop,
    required this.scale,
    required this.color,
    required this.outline,
  });

  final double spacing;
  final double page;

  /// 0 when the plane faces forward, 1 when it faces back.
  final double turn;

  /// 1 while a finger is dragging the plane.
  final double held;
  final double hover;

  /// Position in the loop flown when the current stop is tapped.
  final double loop;
  final double scale;
  final Color color;
  final Color outline;

  static const _restY = 10.0;
  static const _hop = 9.0;

  /// Where the plane is at [page]: resting over stops, higher between them.
  Offset _at(double page) => Offset(
    FlightProgress._stopWidth / 2 + spacing * page,
    _restY - _hop * math.sin((page - page.floor()) * math.pi),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final airborne = math.sin((page - page.floor()) * math.pi);
    final behind = lerpDouble(-1, 1, turn)!;

    for (var i = 1; i <= 6; i++) {
      final point = _at(page + behind * (0.12 + i * 0.07));
      if (point.dx < 0 || point.dx > size.width) continue;
      final fade = 1 - i / 7;
      canvas.drawCircle(
        point,
        2.4 * fade,
        Paint()..color = color.withValues(alpha: 0.7 * airborne * fade),
      );
    }

    // Starting at the bottom of the circle keeps the loop above the stops.
    final around = Curves.easeInOut.transform(loop % 1) * 2 * math.pi;
    final position =
        _at(page) +
        Offset(11 * math.sin(around), 11 * (math.cos(around) - 1)) +
        Offset(0, 1.5 * math.sin(hover * 2 * math.pi));
    final slope = _at(page + 0.01) - _at(page - 0.01);
    // At a stop the two sides cancel out, so the plane lands level.
    final tilt = math.atan2(slope.dy, slope.dx);

    canvas.save();
    canvas.translate(position.dx, position.dy);
    canvas.rotate(math.pi / 2 + tilt - around - math.pi * turn);
    canvas.scale(scale * (1 + 0.3 * held));
    _plane(
      canvas,
      Paint()
        ..color = outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeJoin = StrokeJoin.round,
    );
    _plane(canvas, Paint()..color = color);
    canvas.restore();
  }

  void _plane(Canvas canvas, Paint paint) {
    const icon = Icons.flight_rounded;
    final plane = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: 22,
          foreground: paint,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    plane.paint(canvas, Offset(-plane.width / 2, -plane.height / 2));
    plane.dispose();
  }

  @override
  bool shouldRepaint(_PlanePainter old) =>
      old.spacing != spacing ||
      old.page != page ||
      old.turn != turn ||
      old.held != held ||
      old.hover != hover ||
      old.loop != loop ||
      old.scale != scale ||
      old.color != color ||
      old.outline != outline;
}
