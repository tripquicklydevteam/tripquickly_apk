import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/home/widgets/holiday_packages.dart';
import 'package:tripquickly/features/home/widgets/tile_highlight.dart';
import 'package:tripquickly/features/packages/data/package_categories.dart';
import 'package:tripquickly/features/packages/screens/package_list_screen.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/common.dart';

/// A tab for each package category, then its sub-categories, then the top nine
/// packages of what is chosen.
class PackageCategoryTabs extends StatefulWidget {
  const PackageCategoryTabs(this.type, {super.key});

  final PackageType type;

  static const top = 9;

  @override
  State<PackageCategoryTabs> createState() => _PackageCategoryTabsState();
}

class _PackageCategoryTabsState extends State<PackageCategoryTabs>
    with SingleTickerProviderStateMixin {
  late final _categories = packageCategoriesOf(widget.type);

  late final _tabs = TabController(length: _categories.length, vsync: this)
    ..addListener(_changeTab);

  int _tab = 0;

  /// Null shows the whole category.
  PackageCategory? _child;

  void _changeTab() {
    if (_tabs.index == _tab) return;
    setState(() {
      _tab = _tabs.index;
      _child = null;
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final category = _categories[_tab];
    final chosen = _child ?? category;
    final top = chosen.packages.take(PackageCategoryTabs.top).toList();
    final isStill = MediaQuery.disableAnimationsOf(context);
    final grid = Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: AnimatedSwitcher(
        duration: Duration(milliseconds: isStill ? 0 : 220),
        // Only the new packages count for the height.
        layoutBuilder: (current, previous) => Stack(
          children: [
            for (final old in previous)
              Positioned(left: 0, right: 0, top: 0, child: old),
            ?current,
          ],
        ),
        child: _TopGrid(top, key: ValueKey('${category.name}/${_child?.name}')),
      ),
    );
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 752),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SectionTitle(
                'Package Categories',
                action: 'View all',
                onAction: () =>
                    context.open<void>(PackageListScreen(category: chosen)),
              ),
            ),
            _tabBar(context),
            if (category.children.isNotEmpty) ...[
              _children(category),
              const SizedBox(height: 14),
            ],
            if (isStill)
              grid
            else
              // The page below glides when there are fewer packages.
              AnimatedSize(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: grid,
              ),
          ],
        ),
      ),
    );
  }

  Widget _tabBar(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const label = TextStyle(
      fontFamily: 'Lato',
      fontSize: 14,
      fontWeight: FontWeight.w900,
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: TabBar(
        controller: _tabs,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        labelPadding: const EdgeInsets.symmetric(horizontal: 6),
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: const TileHighlight(),
        splashFactory: NoSplash.splashFactory,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        labelColor: Colors.white,
        unselectedLabelColor: colors.onPrimaryContainer,
        labelStyle: label,
        unselectedLabelStyle: label,
        tabs: [
          for (final (index, category) in _categories.indexed)
            _CategoryTab(category, isOpen: index == _tab),
        ],
      ),
    );
  }

  Widget _children(PackageCategory category) => SingleChildScrollView(
    // Starts from the left again in every tab.
    key: ValueKey(category.name),
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      spacing: 8,
      children: [
        for (final child in [null, ...category.children])
          ChoiceChip(
            label: Text(child?.name ?? 'All'),
            selected: _child == child,
            // The usual colour is too close to that of the page.
            selectedColor: Theme.of(context).brightness == Brightness.dark
                ? null
                : AppColors.sky,
            onSelected: (_) => setState(() => _child = child),
          ),
      ],
    ),
  );
}

/// Three in a row.
class _TopGrid extends StatelessWidget {
  const _TopGrid(this.packages, {super.key});

  static const _columns = 3;
  static const _gap = 8.0;

  final List<TourPackage> packages;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = (constraints.maxWidth - _gap * (_columns - 1)) / _columns;
      return Wrap(
        spacing: _gap,
        runSpacing: _gap,
        children: [
          for (final package in packages)
            SizedBox(
              // Never a hair too wide for three.
              width: width - 0.01,
              child: PackageTile(package, isSmall: width < 160),
            ),
        ],
      );
    },
  );
}

/// An icon in a circle with the name below it. The highlight behind the open
/// one belongs to the tab bar.
class _CategoryTab extends StatelessWidget {
  const _CategoryTab(this.category, {required this.isOpen});

  final PackageCategory category;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final duration = Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 250,
    );
    return Tab(
      height: TileHighlight.height,
      child: Container(
        constraints: const BoxConstraints(minWidth: 88),
        padding: const EdgeInsets.fromLTRB(10, 14, 10, 0),
        child: Column(
          children: [
            AnimatedScale(
              scale: isOpen ? 1.08 : 1,
              duration: duration,
              curve: Curves.easeOutBack,
              child: AnimatedContainer(
                duration: duration,
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isOpen
                      ? Colors.white
                      : isDark
                      ? AppColors.nightRaised
                      : AppColors.paleSky,
                  border: Border.all(
                    color: isDark && !isOpen
                        ? AppColors.nightBorder
                        : AppColors.sky,
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  category.icon,
                  size: 23,
                  color: isDark && !isOpen ? AppColors.cyan : AppColors.blue,
                ),
              ),
            ),
            const SizedBox(height: 7),
            Text(category.name, maxLines: 1),
          ],
        ),
      ),
    );
  }
}
