import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/widgets/common.dart';

/// Light blue, a lighter blue and white, taking turns behind sections, cards
/// and list rows, so that neighbours never look the same.
Color sectionTint(BuildContext context, int index) {
  final colors = Theme.of(context).brightness == Brightness.dark
      ? const [AppColors.nightRaised, AppColors.nightSoft, AppColors.nightHigh]
      : const [AppColors.paleSky, AppColors.paleSkyLight, Colors.white];
  return colors[index % colors.length];
}

/// Behind an icon or a short label on a card, so that it shows on each of the
/// shades.
Color onCardTint(BuildContext context) {
  final theme = Theme.of(context);
  if (theme.brightness == Brightness.dark) return AppColors.nightBorder;
  return theme.cardTheme.color == AppColors.paleSky
      ? Colors.white
      : AppColors.paleSky;
}

/// Gives the cards in each of [children] the next shade.
List<Widget> tintCards(BuildContext context, List<Widget> children) {
  final theme = Theme.of(context);
  final themes = [
    for (var i = 0; i < 3; i++)
      theme.copyWith(
        cardTheme: theme.cardTheme.copyWith(color: sectionTint(context, i)),
      ),
  ];
  var shade = -1;
  return [
    for (final child in children)
      if (child is SizedBox || child is SectionTitle)
        child
      else
        Theme(
          // Lets the page still find it when the ones before it change.
          key: child.key is LocalKey ? child.key : null,
          data: themes[++shade % 3],
          child: child,
        ),
  ];
}

/// One of [Bands] that uses the whole width, as for slides.
class FullBand extends StatelessWidget {
  const FullBand({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Sections one below the other, each on the next shade from edge to edge.
class Bands extends StatelessWidget {
  const Bands({
    super.key,
    required this.children,
    this.padding = EdgeInsets.zero,
  });

  final List<Widget> children;

  /// Inside each section.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, child) in children.indexed)
        Container(
          width: double.infinity,
          padding: child is FullBand ? null : padding,
          color: sectionTint(context, i),
          child: child,
        ),
    ],
  );
}
