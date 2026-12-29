import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/categories/data/browse_section.dart';
import 'package:tripquickly/features/categories/screens/category_screen.dart';
import 'package:tripquickly/features/categories/widgets/browse_tiles.dart';
import 'package:tripquickly/features/categories/widgets/sub_categories.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/widgets/common.dart';

/// Every category of one section as a blue banner. A tap shows its
/// sub-categories below it, and each of those opens a page of its own.
class AllCategories extends StatefulWidget {
  const AllCategories(this.section, {super.key});

  final BrowseSection section;

  @override
  State<AllCategories> createState() => _AllCategoriesState();
}

class _AllCategoriesState extends State<AllCategories> {
  /// The first is open, to show how it works.
  final _open = {0};

  @override
  Widget build(BuildContext context) {
    final categories = widget.section.categories;
    final photos = photosFor(categories.map((category) => category.items));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          plural(categories.length, 'category', 'categories'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        for (final (i, category) in categories.indexed)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: _category(context, i, category, photos[i]),
          ),
      ],
    );
  }

  Widget _category(
    BuildContext context,
    int index,
    BrowseCategory category,
    String photo,
  ) {
    final section = widget.section;
    final children = category.children;
    void openPage([BrowseCategory? child]) =>
        context.open<void>(CategoryScreen(section, [category, ?child]));
    final isOpen = _open.contains(index);
    // The photo of the banner is not used again.
    final photos = photosFor([
      category.items,
      for (final child in children) child.items,
    ]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrowseBanner(
          name: category.name,
          count: section.count(category.items.length),
          photo: photo,
          icon: category.icon,
          photoSize: categoryPhotoSize(1),
          isOpen: children.isEmpty ? null : isOpen,
          onTap: children.isEmpty
              ? openPage
              : () => setState(
                  () => isOpen ? _open.remove(index) : _open.add(index),
                ),
        ),
        Unfold(
          isOpen: isOpen && children.isNotEmpty,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(
                'Sub-categories',
                action: 'View all',
                onAction: openPage,
              ),
              BrowseGrid(photoSize: categoryPhotoSize(2), [
                for (final (i, child) in children.indexed)
                  (
                    name: child.name,
                    photo: child.showsIcon ? null : photos[i + 1],
                    icon: child.icon,
                    onTap: () => openPage(child),
                  ),
              ]),
            ],
          ),
        ),
      ],
    );
  }
}
