import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';

/// Rows of fields in one outlined card, with lines between them.
class SearchCard extends StatelessWidget {
  const SearchCard(this.rows, {super.key});

  final List<List<Widget>> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final line = isDark ? AppColors.nightBorder : AppColors.paleSky;
    return Material(
      color: theme.cardTheme.color,
      elevation: 3,
      shadowColor: const Color(0x5504356D),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isDark ? AppColors.nightBorder : AppColors.sky,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0)
              Divider(height: 1, indent: 16, endIndent: 16, color: line),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (j, field) in row.indexed) ...[
                    if (j > 0)
                      VerticalDivider(
                        width: 1,
                        indent: 14,
                        endIndent: 14,
                        color: line,
                      ),
                    Expanded(child: field),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A label with an arrow, the chosen value in large letters, and a note.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.label,
    required this.value,
    required this.note,
    required this.onTap,
  });

  final String label;
  final String value;
  final String note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 13, 8, 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 22,
                    color: colors.primary,
                  ),
                ],
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: TextStyle(
                    color: colors.onPrimaryContainer,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                note,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
