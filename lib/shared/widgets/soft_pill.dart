import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';

/// A word in [color] on a pale shade of it.
class SoftPill extends StatelessWidget {
  const SoftPill(this.label, this.color, {super.key, this.icon});

  const SoftPill.paid({super.key})
    : label = 'Paid',
      color = AppColors.success,
      icon = Icons.check_rounded;

  final String label;
  final Color color;
  final IconData? icon;

  /// Lighter on dark cards, so that it stays readable.
  static Color textOn(BuildContext context, Color color) =>
      Theme.of(context).brightness == Brightness.dark
      ? Color.lerp(color, Colors.white, 0.6)!
      : color;

  @override
  Widget build(BuildContext context) {
    final text = textOn(context, color);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: text.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          if (icon != null) Icon(icon, size: 15, color: text),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: text,
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
