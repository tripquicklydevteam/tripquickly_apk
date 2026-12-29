import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';

/// A small rounded button with an icon: filled for the main thing to do,
/// outlined for the others, and grey when there is nothing to do yet.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.color,
    this.isMain = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// Of the text and the outline.
  final Color? color;
  final bool isMain;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = color ?? colors.primary;
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 14),
      ),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(
          fontFamily: 'Lato',
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => isMain
            ? Colors.white
            : states.contains(WidgetState.disabled)
            ? colors.onSurfaceVariant
            : accent,
      ),
      backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
      side: WidgetStateProperty.resolveWith(
        (states) => isMain
            ? BorderSide.none
            : BorderSide(
                color: states.contains(WidgetState.disabled)
                    ? colors.outline.withValues(alpha: 0.5)
                    : accent.withValues(alpha: 0.7),
              ),
      ),
    );
    final button = OutlinedButton(
      onPressed: onPressed,
      style: style,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(spacing: 7, children: [Icon(icon, size: 18), Text(label)]),
      ),
    );
    if (!isMain) return button;
    return DecoratedBox(
      decoration: const ShapeDecoration(
        gradient: AppGradients.button,
        shape: StadiumBorder(),
      ),
      child: button,
    );
  }
}
