import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/widgets/button_effects.dart';
import 'package:tripquickly/shared/widgets/button_frame.dart';
import 'package:tripquickly/shared/widgets/raised_press.dart';

/// A button that is slid instead of tapped, for everything that sends or saves something.
///
/// Dragging the handle to the far end submits. Let go early, and it springs
/// back. A tap only shows which way to slide. Screen readers and keyboards
/// submit directly, since they can't drag.
class SlideButton extends StatefulWidget {
  const SlideButton({
    super.key,
    required this.label,
    required this.onSubmitted,
    this.busyLabel,
    this.isLively = false,
  });

  /// What sliding does, such as "Submit".
  final String label;
  final VoidCallback onSubmitted;

  /// Shown while work is under way. Holds the handle at the end.
  final String? busyLabel;

  /// Keeps the rings, shine and arrows going, instead of a few passes.
  final bool isLively;

  @override
  State<SlideButton> createState() => _SlideButtonState();
}

class _SlideButtonState extends State<SlideButton>
    with SingleTickerProviderStateMixin {
  static const _handleWidth = 60.0;

  /// How far the handle must be when let go.
  static const _enough = 0.75;

  /// Position of the handle, from 0 to 1.
  late final _slide = AnimationController(vsync: this, value: _isBusy ? 1 : 0);

  /// True from letting go at the end until the handle starts back.
  bool _isSent = false;

  /// Tells a finger from a keyboard, which can only "tap".
  bool _isTouched = false;

  bool get _isBusy => widget.busyLabel != null;

  @override
  void didUpdateWidget(SlideButton old) {
    super.didUpdateWidget(old);
    if (old.busyLabel != null && !_isBusy) _return();
    // Work can also start from the keyboard's Done key.
    if (old.busyLabel == null && _isBusy && _slide.value < 1) {
      _slide.animateTo(
        1,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  void _return() {
    _isSent = false;
    _slide.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutBack,
    );
  }

  void _drag(DragUpdateDetails details) {
    if (_isBusy || _isSent) return;
    final travel = context.size!.width - _handleWidth - 14;
    _slide.value += details.delta.dx / travel;
  }

  void _release() {
    if (_isBusy || _isSent) return;
    if (_slide.value < _enough) {
      _return();
    } else {
      unawaited(_submit());
    }
  }

  Future<void> _submit() async {
    if (_isBusy || _isSent) return;
    _isSent = true;
    unawaited(HapticFeedback.mediumImpact());
    await _slide.animateTo(
      1,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
    );
    if (!mounted) return;
    widget.onSubmitted();
    // Goes back at once if no work began, as when the form has a mistake.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && !_isBusy) _return();
      })
      ..ensureVisualUpdate();
  }

  Future<void> _tap() async {
    if (!_isTouched) return _submit();
    _isTouched = false;
    if (_isBusy || _isSent) return;
    await _slide.animateTo(
      0.16,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
    if (mounted && !_isSent) _return();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradient = isDark ? AppGradients.raisedDark : AppGradients.raised;
    return Semantics(
      container: true,
      button: true,
      enabled: !_isBusy,
      label: widget.busyLabel ?? widget.label,
      onTap: _isBusy ? null : _submit,
      excludeSemantics: true,
      child: Listener(
        onPointerDown: (_) => _isTouched = true,
        onPointerUp: (_) => scheduleMicrotask(() => _isTouched = false),
        onPointerCancel: (_) => _isTouched = false,
        child: GestureDetector(
          onHorizontalDragUpdate: _drag,
          onHorizontalDragEnd: (_) => _release(),
          onHorizontalDragCancel: _release,
          child: ButtonFrame(
            isBusy: _isBusy,
            isLively: widget.isLively,
            builder: (context, time) => RaisedPress(
              onPressed: _isBusy ? null : _tap,
              face: ShapeDecoration(
                gradient: gradient,
                shape: RaisedPress.shape,
              ),
              edge: isDark ? AppColors.navy : AppColors.royalBlue,
              shadow: isDark
                  ? const Color(0x80000000)
                  : AppColors.navy.withValues(alpha: 0.4),
              child: AnimatedBuilder(
                animation: _slide,
                builder: (context, _) => _track(time, gradient),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _track(double time, LinearGradient base) {
    final position = _slide.value;
    return CustomPaint(
      painter: ButtonFillPainter(
        wasFlash: false,
        flash: 0,
        gradient: AppGradients.highlight,
        base: base,
        rest: 0,
        shine: _isBusy ? 0 : time,
      ),
      child: Stack(
        children: [
          // The part already covered.
          Positioned.fill(
            child: CustomPaint(painter: _TrailPainter(position, _handleWidth)),
          ),
          _label(),
          Positioned.fill(
            child: Align(
              alignment: Alignment(position * 2 - 1, 0),
              child: _handle(time),
            ),
          ),
        ],
      ),
    );
  }

  /// In the middle of the whole button. Text too long for that moves aside, to
  /// stay clear of the handle.
  Widget _label() {
    const clear = _handleWidth + 10;
    final text = widget.busyLabel ?? widget.label;
    final style = DefaultTextStyle.of(context).style.merge(
      TextStyle(
        color: _isBusy ? AppColors.navy : Colors.white,
        fontSize: 17,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.2,
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final fits = painter.width <= constraints.maxWidth - 2 * clear;
        painter.dispose();
        return Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 56),
          padding: EdgeInsets.fromLTRB(
            _isBusy && !fits ? 12 : clear,
            8,
            _isBusy || fits ? clear : 12,
            8,
          ),
          child: Center(
            heightFactor: 1,
            child: Opacity(
              opacity: _isBusy ? 1 : (1 - _slide.value * 1.8).clamp(0, 1),
              child: Text(text, textAlign: TextAlign.center, style: style),
            ),
          ),
        );
      },
    );
  }

  Widget _handle(double time) {
    return Container(
      width: _handleWidth,
      height: double.infinity,
      margin: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(14)),
        boxShadow: [
          BoxShadow(
            color: Color(0x4004356D),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: _isBusy
          ? const SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: AppColors.blue,
              ),
            )
          : RunningArrows(color: AppColors.blue, time: time),
    );
  }
}

/// Light blue from the start of the track to the handle.
class _TrailPainter extends CustomPainter {
  const _TrailPainter(this.position, this.handleWidth);

  final double position;
  final double handleWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (position <= 0) return;
    final rect = Offset.zero & size;
    final end = handleWidth / 2 + (size.width - handleWidth / 2) * position;
    canvas
      ..clipRect(Rect.fromLTWH(0, 0, end, size.height))
      ..drawRect(
        rect,
        Paint()
          ..shader = AppGradients.highlight.createShader(rect)
          ..color = Color.fromRGBO(0, 0, 0, (position * 6).clamp(0, 1)),
      );
  }

  @override
  bool shouldRepaint(_TrailPainter old) =>
      old.position != position || old.handleWidth != handleWidth;
}
