import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/home/widgets/package_type_tabs.dart';
import 'package:tripquickly/features/home/widgets/service_tabs.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/panel_tabs.dart';
import 'package:tripquickly/shared/widgets/sliding_pages.dart';

/// The top of a page about listings, as on Home: Package, Hotel and
/// Homestay as folder tabs. The blue panel of the open one has Group and
/// Personal Package, and [tabs].
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    required this.category,
    required this.type,
    required this.onCategory,
    required this.onType,
    required this.tabs,
    this.actions = const [],
  });

  static const categories = [
    TravelCategory.packages,
    TravelCategory.hotels,
    TravelCategory.homestays,
  ];

  static const _topHeight = 50.0;

  final String title;
  final TravelCategory category;
  final PackageType type;
  final ValueChanged<TravelCategory> onCategory;
  final ValueChanged<PackageType> onType;

  /// At the bottom of the panel.
  final PanelTabs tabs;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
    child: DecoratedBox(
      // Darker than the panel, so that the open tab stands out.
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.night, AppColors.navy],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppBar(
            title: Text(title),
            actions: actions,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            foregroundColor: Colors.white,
            titleTextStyle: const TextStyle(
              fontFamily: 'Lato',
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
            systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
            ),
          ),
          SafeArea(
            top: false,
            bottom: false,
            child: ServiceTabs(
              categories: categories,
              // Leaves most of a phone held sideways to the list.
              maxPicture: MediaQuery.sizeOf(context).height < 500 ? 26 : 38,
              selected: category,
              onSelect: onCategory,
              child: LayoutBuilder(
                builder: (context, constraints) =>
                    _panel(context, isWide: constraints.maxWidth >= 600),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _panel(BuildContext context, {required bool isWide}) {
    // As high in every section, so that nothing below moves.
    final top = SizedBox(
      height: _topHeight,
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : SlidingPages.duration,
        child: category == TravelCategory.packages
            ? PackageTypeTabs(
                selected: type,
                onSelect: onType,
                height: _topHeight,
              )
            : _tagline(),
      ),
    );
    final choices = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: tabs,
    );
    if (isWide) {
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: top,
              ),
            ),
            Expanded(child: choices),
          ],
        ),
      );
    }
    return Column(
      children: [
        Padding(padding: const EdgeInsets.only(top: 10), child: top),
        const SizedBox(height: 2),
        choices,
      ],
    );
  }

  /// Hotels and homestays have no types to choose from.
  Widget _tagline() => Padding(
    key: ValueKey(category),
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          category.tagline,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    ),
  );
}
