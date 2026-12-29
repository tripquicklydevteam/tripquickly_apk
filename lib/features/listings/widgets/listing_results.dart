import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/listings/widgets/listing_layout.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/models/trip_plan.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/filter_bar.dart';
import 'package:tripquickly/shared/widgets/sticky_bar.dart';

/// A filter that is one tap away, above the list.
typedef QuickFilter = ({
  String label,
  IconData icon,
  bool isOn,
  VoidCallback onTap,
});

/// What was found: a bar of filters that stays in view, how many there are and
/// from which price, and the packages or stays in the picked [ListingLayout].
class ListingResults extends StatelessWidget {
  const ListingResults({
    super.key,
    required this.listings,
    required this.noun,
    required this.sort,
    required this.onSort,
    required this.activeFilters,
    required this.quickFilters,
    required this.onFilter,
    required this.onClear,
    this.trip,
  });

  final List<Listing> listings;

  /// "package" or "stay".
  final String noun;
  final SortOrder sort;
  final ValueChanged<SortOrder> onSort;
  final int activeFilters;
  final List<QuickFilter> quickFilters;
  final VoidCallback onFilter;
  final VoidCallback onClear;
  final TripPlan? trip;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: ListingLayout.current,
    builder: (context, layout, _) => StickyBar(
      height: MediaQuery.textScalerOf(context).scale(20).clamp(20, 34) + 40,
      resetKey: (layout, sort, listings.map((listing) => listing.id).join(',')),
      bar: _bar(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _summary(context, layout),
          const SizedBox(height: 14),
          if (listings.isEmpty)
            EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No ${noun}s match',
              message: 'Try removing some filters.',
              action: 'Clear Filters',
              onAction: onClear,
            )
          else
            _animated(context, layout),
        ],
      ),
    ),
  );

  Widget _bar() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: StickyBar.bleed),
    child: Row(
      spacing: 8,
      children: [
        BarChip(
          icon: Icons.tune_rounded,
          label: 'Filters',
          count: activeFilters,
          isOn: activeFilters > 0,
          onTap: onFilter,
        ),
        SortButton(sort: sort, onSort: onSort, isChip: true),
        for (final filter in quickFilters)
          BarChip(
            icon: filter.icon,
            label: filter.label,
            isOn: filter.isOn,
            isToggle: true,
            onTap: filter.onTap,
          ),
      ],
    ),
  );

  Widget _summary(BuildContext context, ListingLayout layout) {
    final colors = Theme.of(context).colorScheme;
    final prices = listings.map((listing) => listing.price);
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${plural(listings.length, noun)} found',
                  style: TextStyle(
                    color: colors.onPrimaryContainer,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (listings.isNotEmpty)
                  Text(
                    'from '
                    '${prices.reduce((a, b) => a < b ? a : b).rupees} '
                    '${listings.first.priceUnit}',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                if (activeFilters > 0 && listings.isNotEmpty)
                  TextButton(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: onClear,
                    child: const Text('Clear all'),
                  ),
              ],
            ),
          ),
        ),
        LayoutSwitch(selected: layout),
      ],
    );
  }

  Widget _animated(BuildContext context, ListingLayout layout) =>
      AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        // The old layout goes at once, so that the page has the new height.
        layoutBuilder: (current, previous) =>
            current ?? const SizedBox.shrink(),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween(begin: 0.96, end: 1.0).animate(animation),
            alignment: Alignment.topCenter,
            child: child,
          ),
        ),
        child: ListingsIn(layout, listings, key: ValueKey(layout), trip: trip),
      );
}
