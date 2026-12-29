import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/widgets/button_effects.dart';
import 'package:tripquickly/shared/widgets/button_frame.dart';
import 'package:tripquickly/shared/widgets/raised_press.dart';

/// The app's main button, for moving on to another page. Buttons that send or
/// save something use `SlideButton` instead.
///
/// It sinks when pressed, while light blue spreads from its centre and sparks fly.
class GradientButton extends StatefulWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLively = false,
  });

  final String label;
  final VoidCallback onPressed;

  /// Adds the running arrows, and keeps the rings and shine going. Without it
  /// they stop after a few passes.
  final bool isLively;

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton>
    with SingleTickerProviderStateMixin {
  late final _tap = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
    value: 1,
  );

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  void _press() {
    if (!MediaQuery.disableAnimationsOf(context)) _tap.forward(from: 0);
    widget.onPressed();
  }

  /// Progress of one part of the tap, running from [begin] to [end].
  double _part(double begin, double end, [Curve curve = Curves.easeInOut]) =>
      Interval(begin, end, curve: curve).transform(_tap.value);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradient = isDark ? AppGradients.raisedDark : AppGradients.raised;
    return ButtonFrame(
      isBusy: false,
      isLively: widget.isLively,
      builder: (context, time) => AnimatedBuilder(
        animation: _tap,
        builder: (context, _) {
          final flash = _part(0, 0.4);
          final rest = _part(0.45, 0.85);
          final color = Color.lerp(
            Color.lerp(Colors.white, AppColors.navy, flash),
            Colors.white,
            rest,
          )!;
          return CustomPaint(
            foregroundPainter: ButtonSparksPainter(
              _part(0.15, 1, Curves.linear),
              AppColors.cyan,
            ),
            child: RaisedPress(
              onPressed: _press,
              face: ShapeDecoration(
                gradient: gradient,
                shape: RaisedPress.shape,
              ),
              edge: isDark ? AppColors.navy : AppColors.royalBlue,
              shadow: isDark
                  ? const Color(0x80000000)
                  : AppColors.navy.withValues(alpha: 0.4),
              child: CustomPaint(
                painter: ButtonFillPainter(
                  wasFlash: false,
                  flash: flash,
                  gradient: AppGradients.highlight,
                  base: gradient,
                  rest: rest,
                  shine: time,
                ),
                child: _content(color, time),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _content(Color color, double time) {
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Center(
        heightFactor: 1,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                widget.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.3,
                ),
              ),
            ),
            if (widget.isLively) ...[
              const SizedBox(width: 6),
              RunningArrows(color: color, time: time),
            ],
          ],
        ),
      ),
    );
  }
}
