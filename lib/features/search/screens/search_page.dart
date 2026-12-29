import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/search/data/search_query.dart';
import 'package:tripquickly/features/search/widgets/search_panel.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';

/// The search fields as a page, with tabs for Package, Hotel and Homestay.
class SearchPage extends StatelessWidget {
  const SearchPage({
    super.key,
    this.category = TravelCategory.packages,
    this.type = PackageType.group,
  });

  /// What to open first. Visas are not searched, so those open packages.
  final TravelCategory category;
  final PackageType type;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const GradientAppBar(title: 'Search'),
    body: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 752),
        child: SearchPanel(
          SearchQuery.start(
            category == TravelCategory.visa
                ? TravelCategory.packages
                : category,
            type: type,
          ),
          showsSections: true,
          onSearch: (query) => showResults(context, query),
        ),
      ),
    ),
  );
}

/// The search icon of an app bar.
class SearchAction extends StatelessWidget {
  const SearchAction({
    super.key,
    this.category = TravelCategory.packages,
    this.type = PackageType.group,
  });

  /// What is open now, where the search starts too.
  final TravelCategory category;
  final PackageType type;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Search',
    onPressed: () =>
        context.open<void>(SearchPage(category: category, type: type)),
    icon: const Icon(Icons.search_rounded),
  );
}
