import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/listings/widgets/section_header.dart';
import 'package:tripquickly/features/listings/widgets/view_switch.dart';
import 'package:tripquickly/features/search/screens/search_page.dart';
import 'package:tripquickly/shared/models/listing.dart';

/// The top of the lists page: the sections, and the views of the open one.
class ListingsHeader extends StatelessWidget {
  const ListingsHeader({
    super.key,
    required this.title,
    required this.category,
    required this.type,
    required this.view,
    required this.onCategory,
    required this.onType,
    required this.onView,
  });

  final String title;
  final TravelCategory category;
  final PackageType type;
  final ListingsView view;
  final ValueChanged<TravelCategory> onCategory;
  final ValueChanged<PackageType> onType;
  final ValueChanged<ListingsView> onView;

  @override
  Widget build(BuildContext context) => SectionHeader(
    title: title,
    category: category,
    type: type,
    onCategory: onCategory,
    onType: onType,
    actions: [SearchAction(category: category, type: type)],
    tabs: ViewSwitch(selected: view, onSelect: onView),
  );
}
