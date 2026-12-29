import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/categories/data/browse_section.dart';
import 'package:tripquickly/features/categories/screens/category_screen.dart';
import 'package:tripquickly/features/destinations/data/place_tree.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/destinations/screens/destination_listing_screen.dart';
import 'package:tripquickly/features/destinations/screens/place_screen.dart';
import 'package:tripquickly/features/destinations/widgets/place_tiles.dart';
import 'package:tripquickly/features/explore/widgets/glance.dart';
import 'package:tripquickly/features/explore/widgets/glance_rows.dart';
import 'package:tripquickly/features/explore/widgets/search_box.dart';
import 'package:tripquickly/features/home/widgets/best_deals.dart';
import 'package:tripquickly/features/home/widgets/best_selling.dart';
import 'package:tripquickly/features/home/widgets/offer_zone.dart';
import 'package:tripquickly/features/home/widgets/package_type_tabs.dart';
import 'package:tripquickly/features/home/widgets/stay_sections.dart';
import 'package:tripquickly/features/listings/screens/listings_screen.dart';
import 'package:tripquickly/features/listings/widgets/view_switch.dart';
import 'package:tripquickly/features/search/screens/search_page.dart';
import 'package:tripquickly/features/search/widgets/search_panel.dart';
import 'package:tripquickly/features/support/screens/enquiry_screen.dart';
import 'package:tripquickly/features/visa/data/visa_catalog.dart';
import 'package:tripquickly/features/visa/visa_kind_screen.dart';
import 'package:tripquickly/features/visa/visa_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/features/support/widgets/expert_sheet.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/back_to_top.dart';
import 'package:tripquickly/shared/widgets/gradient_button.dart';
import 'package:tripquickly/shared/widgets/section_tint.dart';

/// Everything at a glance: the offers, then packages, hotels, homestays and
/// visas, each with all its categories, destinations, best sellers, deals and
/// listings. The cards at the top lead to each part.
class ExploreTab extends StatefulWidget {
  const ExploreTab({super.key});

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  PackageType _type = PackageType.values.first;

  final _parts = {
    for (final category in TravelCategory.values) category: GlobalKey(),
  };

  void _goTo(TravelCategory category) => Scrollable.ensureVisible(
    _parts[category]!.currentContext!,
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 450),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: GradientAppBar(
      title: 'Explore',
      showBack: false,
      actions: [SearchAction(type: _type)],
    ),
    body: BackToTop(
      builder: (controller) => PageBody(
        controller: controller,
        bands: [
          FullBand(child: OfferZone(OfferZone.everyOffer)),
          for (final category in TravelCategory.values)
            KeyedSubtree(
              key: _parts[category],
              child: category == TravelCategory.visa
                  ? const _VisaPart()
                  : _SectionPart(
                      BrowseSection.of(category, _type),
                      onType: (type) => setState(() => _type = type),
                    ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: MenuCard(
              items: [
                MenuItem(
                  icon: Icons.support_agent_rounded,
                  title: 'Talk to an expert',
                  onTap: () => showExpertSheet(context, about: 'a trip'),
                ),
              ],
            ),
          ),
        ],
        children: [
          SearchBox(onTap: () => openSearch(context)),
          const SizedBox(height: 14),
          _overview(),
          const _RecentlyViewed(),
          const SizedBox(height: 18),
        ],
      ),
    ),
  );

  Widget _overview() => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 10.0;
      final columns = constraints.maxWidth >= 600 ? 4 : 2;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final category in TravelCategory.values)
            SizedBox(
              width: (constraints.maxWidth - gap * (columns - 1)) / columns,
              child: _card(category),
            ),
        ],
      );
    },
  );

  Widget _card(TravelCategory category) {
    final (count, categories, places) = switch (category) {
      TravelCategory.visa => (
        plural(
          visaCountries.expand((country) => country.services).length,
          'service',
        ),
        VisaKind.values.length,
        plural(visaCountries.length, 'country', 'countries'),
      ),
      // Group and Personal Package together.
      TravelCategory.packages => () {
        final sections = [
          for (final type in PackageType.values)
            BrowseSection.of(category, type),
        ];
        return (
          plural(Catalog.packages.length, 'package'),
          {
            for (final section in sections)
              for (final item in section.categories) item.name,
          }.length,
          plural(
            {for (final section in sections) ...section.places}.length,
            'place',
          ),
        );
      }(),
      _ => () {
        final section = BrowseSection.of(category, _type);
        return (
          section.count(section.places.expand(section.itemsIn).length),
          section.categories.length,
          plural(section.places.length, 'place'),
        );
      }(),
    };
    return GlanceCard(
      category: category,
      lines: [count, plural(categories, 'category', 'categories'), places],
      onTap: () => _goTo(category),
    );
  }
}

/// What was opened last. Hidden until something was.
class _RecentlyViewed extends StatelessWidget {
  const _RecentlyViewed();

  @override
  Widget build(BuildContext context) => SessionBuilder(
    builder: (context, session) {
      final viewed = session.recentlyViewed;
      if (viewed.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 6),
          GlanceHeading('Recently Viewed', viewed.length),
          // Starts at the newest again.
          ListingRow(viewed, key: ValueKey(viewed.first.id)),
        ],
      );
    },
  );
}

/// The picture, name and line of one part, and its View all.
class _PartTitle extends StatelessWidget {
  const _PartTitle(this.category, {required this.onViewAll});

  final TravelCategory category;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 6),
      child: Row(
        children: [
          CategoryPicture(category, size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    category.title,
                    style: TextStyle(
                      color: colors.onPrimaryContainer,
                      fontSize: 20,
                      height: 1.2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Text(
                  category.tagline,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onViewAll,
            child: Text(
              'View all',
              semanticsLabel: 'View all, ${category.title}',
            ),
          ),
        ],
      ),
    );
  }
}

/// Packages, hotels or homestays.
class _SectionPart extends StatelessWidget {
  const _SectionPart(this.section, {required this.onType});

  final BrowseSection section;
  final ValueChanged<PackageType> onType;

  List<GlanceFilter> get _filters {
    final isPackage = section.category == TravelCategory.packages;
    final budget = isPackage ? 15000 : 2500;
    return [
      (
        label: 'Below ${budget.rupees}',
        icon: Icons.savings_rounded,
        test: (item) => item.price < budget,
      ),
      if (isPackage) ...[
        (
          label: 'Up to 4 nights',
          icon: Icons.schedule_rounded,
          test: (item) => item is TourPackage && item.nights <= 4,
        ),
        (
          label: 'Premium',
          icon: Icons.workspace_premium_rounded,
          test: (item) => item is TourPackage && item.isPremium,
        ),
      ] else ...[
        (
          label: 'Rated 4.5+',
          icon: Icons.thumb_up_rounded,
          test: (item) => item is Stay && (item.rating ?? 0) >= 4.5,
        ),
        (
          label: '5 star',
          icon: Icons.star_rounded,
          test: (item) => item is Stay && item.stars == 5,
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    void openAll(ListingsView view) => context.open<void>(
      ListingsScreen(
        category: section.category,
        type: section.type ?? PackageType.group,
        view: view,
      ),
    );
    final places = PlaceNode.of(section);
    final (bestSelling, deals) = switch (section.type) {
      final type? => (
        BestSelling.packages(type).listings,
        BestDeals.packagesOf(type),
      ),
      null => (
        BestSelling.stays(section.category).listings,
        StayDeals.staysOf(
          section.category == TravelCategory.hotels
              ? ListingKind.hotel
              : ListingKind.homestay,
        ),
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PartTitle(
          section.category,
          onViewAll: () => openAll(ListingsView.all),
        ),
        if (section.type case final type?)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: PackageTypeTabs(
              selected: type,
              onSelect: onType,
              height: 50,
              margin: 0,
            ),
          ),
        GlanceHeading(
          'Categories',
          section.categories.length,
          onTap: () => openAll(ListingsView.categories),
        ),
        GlanceIcons([
          for (final category in section.categories)
            (
              name: category.name,
              icon: category.icon,
              onTap: () =>
                  context.open<void>(CategoryScreen(section, [category])),
            ),
        ]),
        const SizedBox(height: 6),
        GlanceHeading(
          'Destinations',
          places.length,
          onTap: () => openAll(ListingsView.destinations),
        ),
        LevelGrid(
          level: 3,
          children: [
            for (final place in places)
              PhotoLabelTile(
                image: place.image,
                name: place.name,
                lines: [place.lines.first],
                size: 3,
                onTap: () => context.open<void>(PlaceScreen(place)),
              ),
          ],
        ),
        const SizedBox(height: 10),
        GlanceHeading(
          'Best Selling',
          bestSelling.length,
          onTap: () => openAll(ListingsView.all),
        ),
        ListingRow(bestSelling, key: ValueKey(('best', section.type))),
        const SizedBox(height: 10),
        GlanceHeading(
          'Best Deals',
          deals.length,
          onTap: () => openAll(ListingsView.all),
        ),
        ListingRow(deals, key: ValueKey(('deals', section.type))),
        const SizedBox(height: 10),
        EveryListing(
          key: ValueKey(('all', section.type)),
          title:
              'All ${section.type?.label ?? section.pluralName}'
              '${section.type == null ? '' : 's'}',
          listings: section.places.expand(section.itemsIn).toList(),
          filters: _filters,
          onViewAll: () => openAll(ListingsView.all),
        ),
      ],
    );
  }
}

class _VisaPart extends StatelessWidget {
  const _VisaPart();

  @override
  Widget build(BuildContext context) {
    void openAll() => context.open<void>(const VisaScreen());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PartTitle(TravelCategory.visa, onViewAll: openAll),
        GlanceHeading('Categories', VisaKind.values.length, onTap: openAll),
        GlanceIcons([
          for (final kind in VisaKind.values)
            (
              name: kind.label,
              icon: kind.icon,
              onTap: () => context.open<void>(VisaKindScreen(kind)),
            ),
        ]),
        const SizedBox(height: 6),
        GlanceHeading('Countries', visaCountries.length, onTap: openAll),
        LevelGrid(
          level: 3,
          children: [
            for (final country in visaCountries)
              PhotoLabelTile(
                image: country.place.image,
                name: country.place.name,
                lines: ['From ${country.lowestPrice.rupees}'],
                size: 3,
                onTap: () => context.open<void>(
                  DestinationListingScreen(
                    category: TravelCategory.visa,
                    place: country.place,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        GlanceHeading(
          'All Visa Services',
          visaCountries.expand((country) => country.services).length,
          onTap: openAll,
        ),
        const VisaServiceRow(),
        const SizedBox(height: 16),
        GradientButton(
          label: 'Enquire Now',
          onPressed: () =>
              context.open<void>(const EnquiryScreen(type: EnquiryScreen.visa)),
        ),
      ],
    );
  }
}
