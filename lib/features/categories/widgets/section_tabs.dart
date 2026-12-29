import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/home/widgets/package_type_tabs.dart';
import 'package:tripquickly/shared/models/listing.dart';

/// Package, Hotel and Homestay, with Group and Personal Package for packages.
class SectionTabs extends StatefulWidget {
  const SectionTabs({
    super.key,
    required this.category,
    required this.type,
    required this.onCategory,
    required this.onType,
  });

  final TravelCategory category;
  final PackageType type;
  final ValueChanged<TravelCategory> onCategory;
  final ValueChanged<PackageType> onType;

  @override
  State<SectionTabs> createState() => _SectionTabsState();
}

class _SectionTabsState extends State<SectionTabs>
    with SingleTickerProviderStateMixin {
  static const _services = [
    (TravelCategory.packages, 'Package'),
    (TravelCategory.hotels, 'Hotel'),
    (TravelCategory.homestays, 'Homestay'),
  ];

  late final _tabs = TabController(
    length: _services.length,
    vsync: this,
    initialIndex: _services.indexWhere((item) => item.$1 == widget.category),
  );

  /// Follows a section that was opened in another way than by its tab.
  @override
  void didUpdateWidget(SectionTabs old) {
    super.didUpdateWidget(old);
    final open = _services.indexWhere((item) => item.$1 == widget.category);
    if (open != _tabs.index) _tabs.animateTo(open);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        _tabsIn(context, isWide: constraints.maxWidth >= 600),
  );

  /// Side by side when there is room, so that the page below stays tall.
  Widget _tabsIn(BuildContext context, {required bool isWide}) {
    final colors = Theme.of(context).colorScheme;
    final services = TabBar(
      controller: _tabs,
      onTap: (index) => widget.onCategory(_services[index].$1),
      labelColor: colors.primary,
      unselectedLabelColor: colors.onSurfaceVariant,
      indicatorColor: colors.primary,
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: Colors.transparent,
      labelPadding: const EdgeInsets.symmetric(horizontal: 6),
      labelStyle: const TextStyle(
        fontFamily: 'Lato',
        fontSize: 15,
        fontWeight: FontWeight.w900,
      ),
      unselectedLabelStyle: const TextStyle(
        fontFamily: 'Lato',
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
      tabs: [
        for (final (category, label) in _services)
          Tab(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                spacing: 6,
                children: [Icon(category.icon, size: 20), Text(label)],
              ),
            ),
          ),
      ],
    );
    final types = PackageTypeTabs(
      selected: widget.type,
      onSelect: widget.onType,
    );
    final hasTypes = widget.category == TravelCategory.packages;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerTheme.color!),
        ),
      ),
      child: isWide
          ? SizedBox(
              height: 70,
              child: Row(
                children: [
                  Expanded(child: services),
                  if (hasTypes) Expanded(child: types),
                ],
              ),
            )
          : Column(
              children: [
                services,
                if (hasTypes)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: types,
                  ),
              ],
            ),
    );
  }
}
