import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/home/widgets/holiday_packages.dart';
import 'package:tripquickly/features/home/widgets/stay_sections.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/models/trip_plan.dart';
import 'package:tripquickly/shared/widgets/listing_tickets.dart';

/// The ways to show a list of packages or stays.
enum ListingLayout {
  list('List view', Icons.view_agenda_rounded),
  grid('Grid view', Icons.grid_view_rounded),
  smallGrid('Small grid view', Icons.apps_rounded);

  const ListingLayout(this.label, this.icon);

  final String label;
  final IconData icon;

  /// The layout last picked, for every list until the app closes.
  static final current = ValueNotifier(ListingLayout.list);
}

/// Three icons in a row. The blue tile slides to the open one.
class LayoutSwitch extends StatelessWidget {
  const LayoutSwitch({super.key, required this.selected});

  static const _width = 44.0;
  static const _height = 40.0;

  final ListingLayout selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    const layouts = ListingLayout.values;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isDark ? AppColors.nightRaised : AppColors.paleSky,
        borderRadius: BorderRadius.circular(14),
      ),
      child: SizedBox(
        width: _width * layouts.length,
        height: _height,
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              left: _width * selected.index,
              width: _width,
              height: _height,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppGradients.button,
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
            Row(
              children: [
                for (final layout in layouts)
                  Semantics(
                    button: true,
                    selected: layout == selected,
                    child: Tooltip(
                      message: layout.label,
                      child: InkResponse(
                        radius: 24,
                        onTap: () => ListingLayout.current.value = layout,
                        child: SizedBox(
                          width: _width,
                          height: _height,
                          child: Icon(
                            layout.icon,
                            size: 21,
                            color: layout == selected
                                ? Colors.white
                                : colors.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// [listings] as tickets, or as tiles two or three in a row. Tablets show
/// twice as many.
class ListingsIn extends StatelessWidget {
  const ListingsIn(this.layout, this.listings, {super.key, this.trip});

  final ListingLayout layout;
  final List<Listing> listings;
  final TripPlan? trip;

  @override
  Widget build(BuildContext context) {
    if (layout == ListingLayout.list) {
      return ListingTickets(listings, trip: trip);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmall = layout == ListingLayout.smallGrid;
        final columns =
            (isSmall ? 3 : 2) * (constraints.maxWidth >= 600 ? 2 : 1);
        final gap = isSmall ? 8.0 : 12.0;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: 12,
          children: [
            for (final listing in listings)
              SizedBox(
                key: ValueKey(listing.id),
                width: width,
                child: switch (listing) {
                  TourPackage() => PackageTile(
                    listing,
                    isSmall: isSmall,
                    trip: trip,
                  ),
                  Stay() => StayTile(listing, isSmall: isSmall, trip: trip),
                },
              ),
          ],
        );
      },
    );
  }
}
