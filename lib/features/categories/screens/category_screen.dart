import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/categories/data/browse_section.dart';
import 'package:tripquickly/features/categories/widgets/browse_tiles.dart';
import 'package:tripquickly/features/categories/widgets/sub_categories.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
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

/// One category of any level: the categories inside it, and everything in it.
class CategoryScreen extends StatelessWidget {
  const CategoryScreen(
    this.section,
    this.path, {
    super.key,
    this.below = const [],
  });

  final BrowseSection section;

  /// From level 1 down to the open category.
  final List<BrowseCategory> path;

  /// The categories on the pages right below this one, the first opened first.
  final List<BrowseCategory> below;

  BrowseCategory get category => path.last;

  @override
  Widget build(BuildContext context) {
    final name = category.name;
    final photos = photosFor([
      category.items,
      for (final child in category.children) child.items,
    ]);
    return Scaffold(
      appBar: GradientAppBar(
        title: name,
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
                (
                  'Categories',
                  () => goToLevel<BrowseCategory>(
                    context,
                    null,
                    below: below,
                    screen: (_) => const SizedBox.shrink(),
                  ),
                ),
                for (final (i, parent) in path.indexed)
                  if (parent != category)
                    (
                      parent.name,
                      () => goToLevel(
                        context,
                        parent,
                        below: below,
                        screen: (_) => CategoryScreen(
                          section,
                          path.sublist(0, i + 1),
                          below: below,
                        ),
                      ),
                    ),
              ],
              current: name,
            ),
            const SizedBox(height: 10),
            BrowseBanner(
              name: name,
              count: section.count(category.items.length),
              photo: photos.first,
              icon: category.icon,
              photoSize: categoryPhotoSize(path.length),
            ),
            if (category.children.isNotEmpty) ...[
              const SizedBox(height: 14),
              SubCategories(photoSize: categoryPhotoSize(path.length + 1), [
                for (final (i, child) in category.children.indexed)
                  (
                    name: child.name,
                    photo: child.showsIcon ? null : photos[i + 1],
                    icon: child.icon,
                    onTap: () => context.open<void>(
                      CategoryScreen(
                        section,
                        [...path, child],
                        below: [...below, category],
                      ),
                    ),
                  ),
              ]),
            ],
            SectionTitle(section.pluralName),
            if (section.category == TravelCategory.packages)
              PackageList(
                type: section.type,
                category: PackageCategory(name, test: category.items.contains),
              )
            else
              StayList(
                kind: section.category == TravelCategory.hotels
                    ? ListingKind.hotel
                    : ListingKind.homestay,
                test: category.items.contains,
              ),
          ],
        ),
      ),
    );
  }
}
