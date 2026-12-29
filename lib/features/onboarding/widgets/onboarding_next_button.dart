import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/widgets/button_effects.dart';

/// Rounded-square "next" button inside a segmented outline.
///
/// While waiting, it breathes, sends out soft rings, and its arrows run forward
/// under a passing shine. Whenever [index] changes, it shrinks, leaps out of its
/// outline and spins once while a bright colour fills it from the centre, then lands with a
/// squash and a burst of sparks. On the last page it stays gold and widens into
/// "Let's Start".
class OnboardingNextButton extends StatefulWidget {
  const OnboardingNextButton({
    super.key,
    required this.index,
    required this.count,
    required this.progress,
    required this.onPressed,
  });

  /// The page being shown or moved to.
  final int index;
  final int count;

  /// How many outline segments are filled. Fractions fill part of a segment.
  final double progress;
  final VoidCallback onPressed;

  bool get isLast => index == count - 1;

  /// Room the button needs, including its outline.
  static const height = 84.0;

  @override
  State<OnboardingNextButton> createState() => _OnboardingNextButtonState();
}

class _OnboardingNextButtonState extends State<OnboardingNextButton>
    with TickerProviderStateMixin {
  static const _wideWidth = 208.0;
  static const _gap = 9.0;
  static const _leap = 46.0;

  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
    value: 1,
  );

  /// Loops for as long as the button is on screen.
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  bool _pressed = false;
  late bool _wasLast = widget.isLast;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _idle.reset();
    } else if (!_idle.isAnimating) {
      _idle.repeat();
    }
  }

  @override
  void didUpdateWidget(OnboardingNextButton old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    _wasLast = old.isLast;
    if (MediaQuery.disableAnimationsOf(context)) {
      _flip.value = 1;
    } else {
      _flip.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _flip.dispose();
    _idle.dispose();
    super.dispose();
  }

  /// Progress of one part of the animation, running from [begin] to [end].
  double _part(double begin, double end, [Curve curve = Curves.easeInOut]) =>
      Interval(begin, end, curve: curve).transform(_flip.value);

  @override
  Widget build(BuildContext context) {
    final label = widget.isLast ? "Let's Start" : 'Next';
    return Semantics(
      button: true,
      label: label,
      value: 'Page ${widget.index + 1} of ${widget.count}',
      excludeSemantics: true,
      onTap: widget.onPressed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.86 : 1,
          duration: Duration(milliseconds: _pressed ? 100 : 450),
          curve: _pressed ? Curves.easeOut : Curves.elasticOut,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: Listenable.merge([_flip, _idle]),
              builder: (context, _) => _button(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _button(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isLast = widget.isLast;

    final wide = isLast
        ? _part(0.7, 1, Curves.easeOutCubic)
        : _wasLast
        ? 1 - _part(0, 0.15)
        : 0.0;
    final shrink = _part(0, 0.15) - _part(0.15, 0.45);
    final lift = math.sin(_part(0.15, 0.6, Curves.linear) * math.pi);
    final turn = _part(0.15, 0.62);

    // The landing squashes the button, which then wobbles back into shape.
    final landing = _part(0.6, 1, Curves.linear);
    final squash =
        0.16 * math.sin(landing * 3 * math.pi) * math.pow(1 - landing, 1.5);
    final breath = 0.02 * math.sin(_idle.value * 2 * math.pi);
    final scale = 1 - 0.2 * shrink + breath;

    // The bright colour always sweeps through; the resting blue follows it, except on the
    // last page.
    final flash = _part(0.1, 0.5);
    final rest = isLast ? 0.0 : _part(0.45, 0.75);
    final onFill = Color.lerp(
      Color.lerp(
        _wasLast ? AppColors.navy : Colors.white,
        AppColors.navy,
        flash,
      ),
      Colors.white,
      rest,
    )!;

    return SizedBox(
      width: lerpDouble(OnboardingNextButton.height, _wideWidth, wide),
      height: OnboardingNextButton.height,
      child: CustomPaint(
        foregroundPainter: ButtonSparksPainter(
          landing,
          isLast ? AppColors.gold : AppColors.cyan,
        ),
        painter: ButtonOutlinePainter(
          pulse: _idle.isAnimating ? _idle.value : null,
          count: widget.count,
          progress: widget.progress,
          color: colors.primary,
          trackColor: colors.primary.withValues(alpha: 0.18),
        ),
        child: Padding(
          padding: const EdgeInsets.all(_gap),
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.translationValues(0, -_leap * lift, 0)
              ..rotateZ(-2 * math.pi * turn)
              ..multiply(
                Matrix4.diagonal3Values(
                  scale * (1 + squash),
                  scale * (1 - squash),
                  1,
                ),
              ),
            child: CustomPaint(
              painter: ButtonFillPainter(
                wasFlash: _wasLast,
                flash: flash,
                gradient: isLast || _wasLast
                    ? AppGradients.gold
                    : AppGradients.highlight,
                rest: rest,
                shine: _idle.value,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _content(context, onFill, wide),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, Color color, double wide) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Takes up space only as the button widens.
        if (widget.isLast)
          ClipRect(
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: wide,
              child: Opacity(
                opacity: wide,
                child: Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    "Let's Start",
                    maxLines: 1,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: color, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ),
          ),
        RunningArrows(color: color, time: _idle.value),
      ],
    );
  }
}
