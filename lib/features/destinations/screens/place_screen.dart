import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/destinations/data/place_tree.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/destinations/widgets/place_tiles.dart';
import 'package:tripquickly/features/hotels/screens/stay_collection_screen.dart';
import 'package:tripquickly/features/hotels/widgets/stay_list.dart';
import 'package:tripquickly/features/packages/data/package_categories.dart';
import 'package:tripquickly/features/packages/widgets/package_list.dart';
import 'package:tripquickly/features/search/screens/search_page.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/back_to_top.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/level_path.dart';
import 'package:tripquickly/shared/widgets/listing_tickets.dart';

/// One place of any level: the places inside it, and what can be booked there.
class PlaceScreen extends StatelessWidget {
  const PlaceScreen(this.place, {super.key, this.below = const []});

  static const _maxStays = 4;

  final PlaceNode place;

  /// The places on the pages right below this one, the first opened first.
  final List<PlaceNode> below;

  void _goTo(BuildContext context, PlaceNode? parent) => goToLevel(
    context,
    parent,
    below: below,
    screen: (_) => PlaceScreen(parent!, below: below),
  );

  @override
  Widget build(BuildContext context) {
    final section = place.section;
    final isPackages = section.category == TravelCategory.packages;
    final what = switch (section.category) {
      TravelCategory.packages => '${section.type!.label}s',
      TravelCategory.hotels => 'Hotels',
      _ => 'Homestays & Villas',
    };
    return Scaffold(
      appBar: GradientAppBar(
        title: place.name,
        actions: [
          SearchAction(
            category: section.category,
            type: section.type ?? PackageType.group,
          ),
        ],
      ),
      body: BackToTop(
        builder: (controller) => PageBody(
          controller: controller,
          children: [
            LevelPath(
              steps: [
                ('Destinations', () => _goTo(context, null)),
                for (final parent in place.parents)
                  (parent.name, () => _goTo(context, parent)),
              ],
              current: place.name,
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: switch (place.level) {
                1 => 140,
                2 => 115,
                _ => 95,
              },
              child: PlaceTile(place),
            ),
            if (place.level == 1) ...[
              const SizedBox(height: 14),
              Text(
                place.destination.about,
                style: const TextStyle(fontSize: 16, height: 1.5),
              ),
            ],
            if (place.children.isNotEmpty) ...[
              SectionTitle('Places in ${place.name}'),
              PlaceTiles(
                place.children,
                onOpen: (child) => context.open<void>(
                  PlaceScreen(child, below: [...below, place]),
                ),
              ),
            ],
            SectionTitle('$what in ${place.name}'),
            if (isPackages)
              PackageList(
                type: section.type,
                category: PackageCategory(
                  place.name,
                  test: place.items.contains,
                ),
              )
            else
              StayList(
                kind: section.category == TravelCategory.hotels
                    ? ListingKind.hotel
                    : ListingKind.homestay,
                test: place.items.contains,
              ),
            if (place.stays.isNotEmpty) ...[
              SectionTitle(
                'Places to stay',
                action: place.stays.length > _maxStays ? 'View all' : null,
                onAction: () => context.open<void>(
                  StayCollectionScreen(
                    title: 'Stays in ${place.name}',
                    stays: place.stays,
                  ),
                ),
              ),
              ListingTickets(place.stays.take(_maxStays)),
            ],
          ],
        ),
      ),
    );
  }
}
