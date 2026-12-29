import 'package:material_ui/material_ui.dart';

/// The title at the top of a card, with an icon and a note below it.
class CardHeading extends StatelessWidget {
  const CardHeading(this.title, {super.key, this.icon, this.note});

  final String title;
  final IconData? icon;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text.rich(
            TextSpan(
              children: [
                if (icon case final icon?)
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Icon(icon, size: 21, color: colors.primary),
                    ),
                  ),
                TextSpan(text: title),
              ],
            ),
            style: TextStyle(
              color: colors.onPrimaryContainer,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        if (note case final note?) ...[
          const SizedBox(height: 3),
          Text(
            note,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }
}
