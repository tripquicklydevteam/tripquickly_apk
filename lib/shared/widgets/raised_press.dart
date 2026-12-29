import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// A rounded button that stands up from the page. It sinks onto its edge while a finger
/// is on it, and springs back when let go.
class RaisedPress extends StatefulWidget {
  const RaisedPress({
    super.key,
    required this.onPressed,
    required this.face,
    required this.edge,
    required this.child,
    this.shadow = const Color(0x40000000),
  });

  /// Null disables the button.
  final VoidCallback? onPressed;

  final ShapeDecoration face;

  /// Colour of the side below the face.
  final Color edge;
  final Color shadow;
  final Widget child;

  /// How far the face stands above the page.
  static const depth = 5.0;

  static const shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(18)),
  );

  @override
  State<RaisedPress> createState() => _RaisedPressState();
}

class _RaisedPressState extends State<RaisedPress>
    with SingleTickerProviderStateMixin {
  static const _spring = SpringDescription(
    mass: 1,
    stiffness: 420,
    damping: 14,
  );

  /// 0 is up, 1 is fully pressed. The spring overshoots a little.
  late final _press = AnimationController.unbounded(vsync: this);

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  void _setPressed(bool isPressed) {
    if (isPressed) {
      _press.animateTo(1, duration: const Duration(milliseconds: 90));
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _press.value = 0;
    } else {
      _press.animateWith(SpringSimulation(_spring, _press.value, 0, 0));
    }
  }

  @override
  Widget build(BuildContext context) {
    const depth = RaisedPress.depth;
    const shape = RaisedPress.shape;
    return AnimatedBuilder(
      animation: _press,
      builder: (context, child) {
        final press = _press.value.clamp(-0.4, 1.0);
        final lift = 1 - press;
        return Transform.scale(
          scale: 1 - 0.05 * press,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: shape,
              shadows: [
                BoxShadow(
                  color: widget.shadow,
                  blurRadius: 4 + 6 * lift,
                  spreadRadius: -1,
                  offset: Offset(0, 1 + 3 * lift),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  top: depth,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: widget.edge,
                      shape: shape,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: depth),
                  child: Transform.translate(
                    offset: Offset(0, depth * press),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        );
      },
      child: DecoratedBox(
        decoration: widget.face,
        child: Material(
          type: MaterialType.transparency,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: Semantics(
            button: true,
            enabled: widget.onPressed != null,
            child: InkWell(
              onTap: widget.onPressed,
              onHighlightChanged: _setPressed,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
