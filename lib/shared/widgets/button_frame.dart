import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/shared/widgets/button_effects.dart';

/// The segmented outline around the app's main buttons.
///
/// While waiting it sends out soft rings. While work is under way it fills
/// round and round.
class ButtonFrame extends StatefulWidget {
  const ButtonFrame({
    super.key,
    required this.isBusy,
    required this.isLively,
    required this.builder,
  });

  final bool isBusy;

  /// Whether the idle movement goes on for good, instead of a few passes.
  final bool isLively;

  /// Builds the button. The number is the position in the idle loop, from 0
  /// to 1, and stays 0 at rest.
  final Widget Function(BuildContext context, double time) builder;

  @override
  State<ButtonFrame> createState() => _ButtonFrameState();
}

class _ButtonFrameState extends State<ButtonFrame>
    with SingleTickerProviderStateMixin {
  static const _segments = 4;

  late final _idle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _idle.reset();
    } else if (_idle.isDismissed) {
      _start();
    }
  }

  @override
  void didUpdateWidget(ButtonFrame old) {
    super.didUpdateWidget(old);
    if (old.isBusy == widget.isBusy) return;
    if (!MediaQuery.disableAnimationsOf(context)) _start();
  }

  void _start() {
    _idle
      ..value = 0
      ..repeat(count: widget.isLively || widget.isBusy ? null : 3);
  }

  @override
  void dispose() {
    _idle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _idle,
        builder: (context, _) {
          final isMoving = _idle.isAnimating;
          final time = isMoving ? _idle.value : 0.0;
          return CustomPaint(
            painter: ButtonOutlinePainter(
              pulse: isMoving && !widget.isBusy ? time : null,
              count: _segments,
              progress: widget.isBusy && isMoving
                  ? time * _segments
                  : _segments.toDouble(),
              color: color,
              trackColor: color.withValues(alpha: 0.18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(7),
              child: widget.builder(context, time),
            ),
          );
        },
      ),
    );
  }
}
