import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/categories/data/browse_section.dart';
import 'package:tripquickly/features/categories/widgets/browse_tiles.dart';
import 'package:tripquickly/features/categories/widgets/category_rail.dart';
import 'package:tripquickly/features/categories/widgets/section_tabs.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/listings/screens/listings_screen.dart';
import 'package:tripquickly/features/listings/widgets/view_switch.dart';
import 'package:tripquickly/features/search/screens/search_page.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';

/// Packages, hotels and homestays by category and by destination: a list of
/// both on the left, and what is in the open one on the right.
class CategoryTab extends StatefulWidget {
  const CategoryTab({super.key});

  @override
  State<CategoryTab> createState() => _CategoryTabState();
}

class _CategoryTabState extends State<CategoryTab> {
  TravelCategory _category = TravelCategory.packages;
  PackageType _type = PackageType.values.first;

  /// The open item in each section's list.
  final _selected = <BrowseSection, int>{};

  @override
  Widget build(BuildContext context) {
    final section = BrowseSection.of(_category, _type);
    final selected = _selected[section] ?? 0;
    return Scaffold(
      backgroundColor: CategoryRail.pageColor(context),
      appBar: GradientAppBar(
        title: 'Category',
        showBack: false,
        actions: [SearchAction(category: _category, type: _type)],
      ),
      body: SafeArea(
        top: false,
        // The lists run on behind the floating bar.
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            children: [
              SectionTabs(
                category: _category,
                type: _type,
                onCategory: (category) => setState(() => _category = category),
                onType: (type) => setState(() => _type = type),
              ),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: CategoryRail.widthFor(constraints.maxWidth),
                      child: CategoryRail(
                        // Starts at the top for each section.
                        key: ObjectKey(section),
                        section: section,
                        selected: selected,
                        onSelect: (index) =>
                            setState(() => _selected[section] = index),
                      ),
                    ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 220),
                        // Short pages start at the top too.
                        layoutBuilder: (open, old) => Stack(
                          fit: StackFit.expand,
                          children: [...old, ?open],
                        ),
                        child: _Pane(
                          key: ValueKey((section, selected)),
                          section: section,
                          selected: selected,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What is in the open item of the list.
class _Pane extends StatelessWidget {
  const _Pane({super.key, required this.section, required this.selected});

  /// How many packages or stays to show for a destination.
  static const _maxItems = 6;

  final BrowseSection section;
  final int selected;

  @override
  Widget build(BuildContext context) {
    final categories = section.categories;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        10,
        12,
        10,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: selected == 0
            ? _forYou(context)
            : selected <= categories.length
            ? _category(context, categories[selected - 1])
            : _place(context, section.places[selected - categories.length - 1]),
      ),
    );
  }

  void _openAll(BuildContext context, ListingsView view) => context.open<void>(
    ListingsScreen(
      category: section.category,
      type: section.type ?? PackageType.group,
      view: view,
    ),
  );

  List<Widget> _forYou(BuildContext context) {
    final popular = section.categories.take(6).toList();
    final photos = photosFor(popular.map((category) => category.items));
    return [
      _Title(
        'Popular categories',
        isFirst: true,
        onViewAll: () => _openAll(context, ListingsView.categories),
      ),
      BrowseCards([
        for (final (i, category) in popular.indexed)
          (
            name: category.name,
            photo: photos[i],
            icon: category.icon,
            onTap: () => context.open<void>(section.listScreen(category)),
          ),
      ]),
      _Title(
        'Popular destinations',
        onViewAll: () => _openAll(context, ListingsView.destinations),
      ),
      BrowseGrid([
        for (final place in section.places)
          (
            name: place.name,
            photo: place.image,
            icon: null,
            onTap: () => context.open<void>(section.placeScreen(place)),
          ),
      ]),
    ];
  }

  List<Widget> _category(BuildContext context, BrowseCategory category) {
    final children = category.children;
    final photos = photosFor([
      category.items,
      for (final child in children) child.items,
    ]);
    return [
      BrowseBanner(
        name: category.name,
        count: section.count(category.items.length),
        photo: photos.first,
        icon: category.icon,
        onTap: () => context.open<void>(section.listScreen(category)),
      ),
      if (children.isNotEmpty) ...[
        const _Title('Sub-categories'),
        BrowseGrid([
          for (final (i, child) in children.indexed)
            (
              name: child.name,
              photo: child.showsIcon ? null : photos[i + 1],
              icon: child.icon,
              onTap: () => context.open<void>(section.listScreen(child)),
            ),
        ]),
      ],
      const _Title('Destinations'),
      BrowseGrid([
        for (final place in section.places)
          if (category.itemsIn(place).isNotEmpty)
            (
              name: place.name,
              photo: place.image,
              icon: null,
              onTap: () =>
                  context.open<void>(section.listScreen(category, place)),
            ),
      ]),
    ];
  }

  List<Widget> _place(BuildContext context, Destination place) {
    final items = section.itemsIn(place);
    return [
      BrowseBanner(
        name: place.name,
        count: section.count(items.length),
        photo: place.image,
        icon: Icons.place_rounded,
        onTap: () => context.open<void>(section.placeScreen(place)),
      ),
      const _Title('Categories'),
      BrowseGrid([
        for (final category in section.categories)
          if (category.itemsIn(place).isNotEmpty)
            (
              name: category.name,
              photo: null,
              icon: category.icon,
              onTap: () =>
                  context.open<void>(section.listScreen(category, place)),
            ),
      ]),
      _Title('Popular in ${place.name}'),
      BrowseGrid([
        for (final item in items.take(_maxItems))
          (
            name: item.title,
            photo: item.image,
            icon: null,
            onTap: () => openListing(context, item),
          ),
      ]),
    ];
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text, {this.isFirst = false, this.onViewAll});

  final String text;
  final bool isFirst;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: isFirst ? 0 : 20, bottom: 8),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              text,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        if (onViewAll != null)
          TextButton(
            onPressed: onViewAll,
            child: Text('View all', semanticsLabel: 'View all, $text'),
          ),
      ],
    ),
  );
}
