import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/categories/data/browse_section.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';

/// The categories and then the destinations of [section], one below the other.
/// The open one is joined to the page beside it.
class CategoryRail extends StatelessWidget {
  const CategoryRail({
    super.key,
    required this.section,
    required this.selected,
    required this.onSelect,
  });

  final BrowseSection section;

  /// Zero for For You, then the categories, then the destinations.
  final int selected;
  final ValueChanged<int> onSelect;

  static double widthFor(double screen) => screen >= 600 ? 108 : 84;

  static Color pageColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? AppColors.night
      : Colors.white;

  @override
  Widget build(BuildContext context) {
    final categories = section.categories;
    final firstPlace = categories.length + 1;
    return ColoredBox(
      // Shows in the round corners beside the open item.
      color: pageColor(context),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _item(context, 0, 'For You', icon: Icons.auto_awesome_rounded),
            for (final (i, category) in categories.indexed)
              _item(context, i + 1, category.name, icon: category.icon),
            _heading(context, isBelowOpen: selected == firstPlace - 1),
            for (final (i, place) in section.places.indexed)
              _item(
                context,
                firstPlace + i,
                place.name,
                photo: place.image,
                isAfterHeading: i == 0,
              ),
            // Runs on behind the floating bar.
            _block(
              context,
              isBelowOpen:
                  selected == categories.length + section.places.length,
              child: SizedBox(
                height: 24 + MediaQuery.paddingOf(context).bottom,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heading(BuildContext context, {required bool isBelowOpen}) => _block(
    context,
    isBelowOpen: isBelowOpen,
    isAboveOpen: selected == section.categories.length + 1,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(6, 16, 6, 8),
      child: Semantics(
        header: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'Destinations',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onPrimaryContainer,
              fontSize: 12.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    ),
  );

  Widget _item(
    BuildContext context,
    int index,
    String name, {
    IconData? icon,
    String? photo,
    bool isAfterHeading = false,
  }) {
    final colors = Theme.of(context).colorScheme;
    final isOpen = index == selected;
    final isLastCategory = index == section.categories.length;
    return _block(
      context,
      isOpen: isOpen,
      isBelowOpen: index == selected + 1 && !isAfterHeading,
      isAboveOpen: index == selected - 1 && !isLastCategory,
      child: Semantics(
        button: true,
        selected: isOpen,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => onSelect(index),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 78),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 5,
                  children: [
                    if (photo != null)
                      Container(
                        width: 40,
                        height: 40,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isOpen ? colors.primary : Colors.white,
                        ),
                        child: ClipOval(
                          child: Photo(
                            photo,
                            cacheHeight:
                                (60 * MediaQuery.devicePixelRatioOf(context))
                                    .round(),
                          ),
                        ),
                      )
                    else
                      Icon(
                        icon,
                        size: 27,
                        color: isOpen
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isOpen
                            ? colors.onPrimaryContainer
                            : colors.onSurfaceVariant,
                        fontSize: 12,
                        height: 1.2,
                        fontWeight: isOpen ? FontWeight.w900 : FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// A piece of the coloured rail, rounded where it meets the open item.
  Widget _block(
    BuildContext context, {
    required Widget child,
    bool isOpen = false,
    bool isBelowOpen = false,
    bool isAboveOpen = false,
  }) => AnimatedContainer(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220),
    decoration: BoxDecoration(
      color: isOpen
          ? pageColor(context)
          : Theme.of(context).colorScheme.primaryContainer,
      borderRadius: BorderRadius.only(
        topRight: Radius.circular(isBelowOpen ? 18 : 0),
        bottomRight: Radius.circular(isAboveOpen ? 18 : 0),
      ),
    ),
    child: child,
  );
}
