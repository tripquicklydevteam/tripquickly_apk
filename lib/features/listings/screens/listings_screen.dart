import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/categories/data/browse_section.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/hotels/widgets/stay_list.dart';
import 'package:tripquickly/features/listings/widgets/all_categories.dart';
import 'package:tripquickly/features/listings/widgets/all_destinations.dart';
import 'package:tripquickly/features/listings/widgets/listings_header.dart';
import 'package:tripquickly/features/listings/widgets/view_switch.dart';
import 'package:tripquickly/features/packages/widgets/package_list.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/back_to_top.dart';

/// Everything to book: Group and Personal Package, hotels, and homestays. Each
/// as a list, by destination, or by category. Each page keeps its filters and
/// its place.
class ListingsScreen extends StatefulWidget {
  const ListingsScreen({
    super.key,
    this.category = TravelCategory.packages,
    this.type = PackageType.group,
    this.view = ListingsView.all,
  });

  /// What to open first. Not for visas, which have a page of their own.
  final TravelCategory category;
  final PackageType type;
  final ListingsView view;

  @override
  State<ListingsScreen> createState() => _ListingsScreenState();
}

class _ListingsScreenState extends State<ListingsScreen> {
  late TravelCategory _category = widget.category;
  late PackageType _type = widget.type;
  late ListingsView _view = widget.view;

  static final _pages = [
    for (final view in ListingsView.values) ...[
      for (final type in PackageType.values)
        (view, BrowseSection.of(TravelCategory.packages, type)),
      for (final category in [TravelCategory.hotels, TravelCategory.homestays])
        (view, BrowseSection.of(category, PackageType.group)),
    ],
  ];

  /// Pages are built the first time they are opened.
  final _opened = <int>{};

  String get _title => switch (_view) {
    ListingsView.all =>
      _category == TravelCategory.packages
          ? 'Holiday Packages'
          : _category.title,
    ListingsView.destinations => 'All Destinations',
    ListingsView.categories => 'All Categories',
  };

  Widget _page(ListingsView view, BrowseSection section) => BackToTop(
    builder: (controller) => PageBody(
      controller: controller,
      children: [
        switch (view) {
          ListingsView.all => switch (section.category) {
            TravelCategory.packages => PackageList(type: section.type),
            TravelCategory.hotels => const StayList(kind: ListingKind.hotel),
            _ => const StayList(kind: ListingKind.homestay),
          },
          ListingsView.destinations => AllDestinations(section),
          ListingsView.categories => AllCategories(section),
        },
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final open = _pages.indexOf((_view, BrowseSection.of(_category, _type)));
    _opened.add(open);
    return Scaffold(
      body: Column(
        children: [
          ListingsHeader(
            title: _title,
            category: _category,
            type: _type,
            view: _view,
            onCategory: (category) => setState(() => _category = category),
            onType: (type) => setState(() => _type = type),
            onView: (view) => setState(() => _view = view),
          ),
          Expanded(
            child: IndexedStack(
              index: open,
              sizing: StackFit.expand,
              children: [
                for (final (i, (view, section)) in _pages.indexed)
                  _opened.contains(i)
                      ? _page(view, section)
                      : const SizedBox.shrink(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
