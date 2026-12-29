import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A [bar] above a long [child] that stays at the top of the page while the
/// child scrolls below it.
class StickyBar extends StatefulWidget {
  const StickyBar({
    super.key,
    required this.height,
    required this.bar,
    required this.child,
    required this.resetKey,
  });

  /// How far the bar runs into the page margins, to cover shadows.
  static const bleed = 16.0;

  final double height;
  final Widget bar;
  final Widget child;

  /// When this changes, the start of [child] scrolls back into view.
  final Object resetKey;

  @override
  State<StickyBar> createState() => _StickyBarState();
}

class _StickyBarState extends State<StickyBar> {
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position = Scrollable.maybeOf(context)?.position;
  }

  @override
  void didUpdateWidget(StickyBar old) {
    super.didUpdateWidget(old);
    if (old.resetKey == widget.resetKey) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final position = _position;
      final top = _top;
      if (position != null && top != null && position.pixels > top) {
        position.jumpTo(math.min(top, position.maxScrollExtent));
      }
      setState(() {});
    });
  }

  /// The scroll offset where the bar reaches the top of the page.
  double? get _top {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return RenderAbstractViewport.maybeOf(box)
        ?.getOffsetToReveal(box, 0)
        .offset;
  }

  double get _shift {
    final position = _position;
    if (position == null || !position.hasPixels) return 0;
    final top = _top;
    if (top == null) return 0;
    final room = (context.findRenderObject()! as RenderBox).size.height;
    return (position.pixels - top).clamp(
      0.0,
      math.max(0.0, room - widget.height),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bar = SizedBox(height: widget.height, child: widget.bar);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.only(top: widget.height),
          child: widget.child,
        ),
        Positioned(
          top: 0,
          left: -StickyBar.bleed,
          right: -StickyBar.bleed,
          child: ListenableBuilder(
            listenable: _position ?? const AlwaysStoppedAnimation(0),
            child: bar,
            builder: (context, bar) {
              final shift = _shift;
              return Transform.translate(
                offset: Offset(0, shift),
                child: Material(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  elevation: shift > 0 ? 3 : 0,
                  shadowColor: const Color(0x8004356D),
                  child: bar,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
