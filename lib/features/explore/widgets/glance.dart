import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/shared/widgets/app_lottie.dart';

/// The animated picture of [category] in a ringed circle, as on Home.
class CategoryPicture extends StatelessWidget {
  const CategoryPicture(this.category, {super.key, required this.size});

  final TravelCategory category;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.1),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Theme.of(context).brightness == Brightness.dark
          ? AppColors.paleSky
          : Colors.white,
      border: Border.all(color: AppColors.sky, width: 1.5),
    ),
    child: AppLottie(
      category.illustration,
      animate: !MediaQuery.disableAnimationsOf(context),
      stillAt: 0.6,
    ),
  );
}

/// One thing to book in the overview at the top, on a blue card. Goes to its
/// part of the page.
class GlanceCard extends StatelessWidget {
  const GlanceCard({
    super.key,
    required this.category,
    required this.lines,
    required this.onTap,
  });

  final TravelCategory category;

  /// What there is, such as "24 hotels" and "10 categories".
  final List<String> lines;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        decoration: const BoxDecoration(gradient: AppGradients.hero),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              spacing: 8,
              children: [
                CategoryPicture(category, size: 42),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _line(category.shortName, 16, FontWeight.w900),
                      for (final line in lines)
                        _line(line, 13, FontWeight.w400),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  /// Made smaller when there is no room.
  Widget _line(String text, double size, FontWeight weight) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      softWrap: false,
      style: TextStyle(
        color: Colors.white,
        fontSize: size,
        height: 1.3,
        fontWeight: weight,
      ),
    ),
  );
}

/// A category: its icon in a circle with the name below.
typedef GlanceIcon = ({String name, IconData icon, VoidCallback onTap});

/// Every category at once, five in a row or more.
class GlanceIcons extends StatelessWidget {
  const GlanceIcons(this.entries, {super.key});

  final List<GlanceIcon> entries;

  @override
  Widget build(BuildContext context) {
    final perIcon = MediaQuery.textScalerOf(context).scale(70);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = max(3, min(10, constraints.maxWidth ~/ perIcon));
        return Wrap(
          runSpacing: 6,
          children: [
            for (final entry in entries)
              SizedBox(
                width: constraints.maxWidth / columns,
                child: _icon(context, entry),
              ),
          ],
        );
      },
    );
  }

  Widget _icon(BuildContext context, GlanceIcon entry) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final name = Text(
      entry.name,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: colors.onSurface,
        fontSize: 11.5,
        height: 1.15,
        fontWeight: FontWeight.w700,
      ),
    );
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: entry.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            child: Column(
              spacing: 4,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDark ? AppColors.night : Colors.white,
                    border: Border.all(
                      color: isDark ? AppColors.nightBorder : AppColors.sky,
                      width: 1.5,
                    ),
                  ),
                  child: Icon(entry.icon, size: 22, color: colors.primary),
                ),
                // One word is made smaller rather than broken.
                if (entry.name.contains(' '))
                  name
                else
                  FittedBox(fit: BoxFit.scaleDown, child: name),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A small heading with how many are below it. Opens all of them when [onTap]
/// is given.
class GlanceHeading extends StatelessWidget {
  const GlanceHeading(this.label, this.count, {super.key, this.onTap});

  final String label;
  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: onTap != null,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Flexible(
                child: Text(
                  '$label ($count)',
                  style: TextStyle(
                    color: colors.onPrimaryContainer,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (onTap != null)
                Icon(Icons.chevron_right_rounded, color: colors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
