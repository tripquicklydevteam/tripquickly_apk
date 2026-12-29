import 'package:flutter/services.dart';

import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/destinations/widgets/place_card.dart';
import 'package:tripquickly/features/search/screens/search_page.dart';
import 'package:tripquickly/features/search/widgets/search_panel.dart';
import 'package:tripquickly/features/explore/widgets/search_box.dart';
import 'package:tripquickly/features/home/widgets/best_deals.dart';
import 'package:tripquickly/features/home/widgets/best_selling.dart';
import 'package:tripquickly/features/home/widgets/holiday_packages.dart';
import 'package:tripquickly/features/home/widgets/offer_zone.dart';
import 'package:tripquickly/features/home/widgets/package_category_tabs.dart';
import 'package:tripquickly/features/home/widgets/package_type_tabs.dart';
import 'package:tripquickly/features/home/widgets/photo_ring.dart';
import 'package:tripquickly/features/home/widgets/service_tabs.dart';
import 'package:tripquickly/features/home/widgets/stay_sections.dart';
import 'package:tripquickly/features/home/widgets/top_destinations.dart';
import 'package:tripquickly/features/home/widgets/where_to_go.dart';
import 'package:tripquickly/features/notifications/screens/notifications_screen.dart';
import 'package:tripquickly/features/profile/widgets/coin_avatar.dart';
import 'package:tripquickly/features/support/screens/enquiry_screen.dart';
import 'package:tripquickly/features/visa/visa_screen.dart';
import 'package:tripquickly/features/wishlist/screens/wishlist_screen.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/gradient_button.dart';
import 'package:tripquickly/shared/widgets/logo_orbit.dart';
import 'package:tripquickly/shared/widgets/section_tint.dart';
import 'package:tripquickly/shared/widgets/sliding_pages.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key, required this.onProfile});

  final VoidCallback onProfile;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  TravelCategory _category = TravelCategory.packages;
  PackageType _type = PackageType.values.first;

  /// The sections below the tabs, in the order of [TravelCategory].
  late final _pages = <WidgetBuilder>[
    (_) => _PackagePage(
      type: _type,
      onType: (type) => setState(() => _type = type),
    ),
    (_) => const _StayPage(TravelCategory.hotels, ListingKind.hotel),
    (_) => const _StayPage(TravelCategory.homestays, ListingKind.homestay),
    (_) => const _VisaPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: Column(
          children: [
            _Header(
              onProfile: widget.onProfile,
              category: _category,
              type: _type,
              onCategory: (category) => setState(() => _category = category),
            ),
            const SizedBox(height: 18),
            SlidingPages(open: _category.index, pages: _pages),
          ],
        ),
      ),
    );
  }
}

const _destinationsPadding = EdgeInsets.only(top: 22, bottom: 8);

/// Group Package and Personal Package, each with all the sections for its own
/// packages.
class _PackagePage extends StatelessWidget {
  const _PackagePage({required this.type, required this.onType});

  final PackageType type;
  final ValueChanged<PackageType> onType;

  static final _pages = [
    for (final type in PackageType.values) _PackageSections(type),
  ];

  @override
  Widget build(BuildContext context) => Column(
    children: [
      PackageTypeTabs(selected: type, onSelect: onType),
      const SizedBox(height: 16),
      SlidingPages(
        open: type.index,
        pages: [for (final page in _pages) (_) => page],
      ),
    ],
  );
}

class _PackageSections extends StatelessWidget {
  const _PackageSections(this.type);

  final PackageType type;

  @override
  Widget build(BuildContext context) => Bands(
    children: [
      Padding(
        padding: _destinationsPadding,
        child: TopDestinations.packages(type),
      ),
      PhotoRing.packages(type),
      PackageCategoryTabs(type),
      HolidayPackages(type),
      BestDeals(type),
      BestSelling.packages(type),
      OfferZone(OfferZone.offersOf(type)),
      WhereToGo(TravelCategory.packages, type: type),
    ],
  );
}

/// Hotels or homestays.
class _StayPage extends StatelessWidget {
  const _StayPage(this.category, this.kind);

  final TravelCategory category;
  final ListingKind kind;

  @override
  Widget build(BuildContext context) => Bands(
    children: [
      Padding(
        padding: _destinationsPadding,
        child: TopDestinations.stays(category),
      ),
      PhotoRing.stays(category, kind),
      StayGrid(kind),
      StayDeals(kind),
      BestSelling.stays(category),
      OfferZone(OfferZone.stayOffersOf(kind)),
      WhereToGo(category),
    ],
  );
}

/// Visas are by enquiry, so there is nothing to book here.
class _VisaPage extends StatelessWidget {
  const _VisaPage();

  @override
  Widget build(BuildContext context) => Bands(
    children: [
      HomeSection(
        title: 'Visa by Country',
        onViewAll: () => context.open<void>(const VisaScreen()),
        children: [
          PlaceGrid(
            category: TravelCategory.visa,
            places: TravelCategory.visa.places,
          ),
        ],
      ),
      Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 752),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...VisaScreen.help,
                const SizedBox(height: 22),
                GradientButton(
                  label: 'Enquire Now',
                  onPressed: () => context.open<void>(
                    const EnquiryScreen(type: EnquiryScreen.visa),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      const WhereToGo(TravelCategory.visa),
    ],
  );
}

class _Header extends StatelessWidget {
  const _Header({
    required this.onProfile,
    required this.category,
    required this.type,
    required this.onCategory,
  });

  final VoidCallback onProfile;
  final TravelCategory category;

  /// The open tab under Package, where a search starts too.
  final PackageType type;
  final ValueChanged<TravelCategory> onCategory;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
    child: DecoratedBox(
      // Darker than the panel, so that the open tab stands out.
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.night, AppColors.navy],
        ),
      ),
      child: SessionBuilder(
        builder: (context, session) => Column(
          children: [
            SafeArea(bottom: false, child: _bar(context, session)),
            ServiceTabs(
              selected: category,
              onSelect: onCategory,
              child: _panel(context, session),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _bar(BuildContext context, AppSession session) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 752),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
        child: Row(
          children: [
            // Leaves room for the plane's path.
            const SizedBox(
              width: 96,
              height: 80,
              child: Center(child: FlyingLogo(size: 52)),
            ),
            const Spacer(),
            _HeaderButton(
              label: 'Search',
              icon: Icons.search_rounded,
              onPressed: () => context.open<void>(
                SearchPage(category: category, type: type),
              ),
            ),
            _HeaderButton(
              label: 'Wishlist',
              icon: Icons.favorite_border_rounded,
              count: session.wishlist.length,
              onPressed: () => context.open<void>(const WishlistScreen()),
            ),
            _HeaderButton(
              label: 'Notifications',
              icon: Icons.notifications_outlined,
              count: session.unreadCount,
              onPressed: () => context.open<void>(const NotificationsScreen()),
            ),
            IconButton(
              tooltip: 'My account',
              padding: EdgeInsets.zero,
              constraints: _HeaderButton.size,
              onPressed: onProfile,
              icon: CoinAvatar(session.profile, coins: session.coinBalance),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _panel(BuildContext context, AppSession session) {
    final name = session.profile.firstName;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            name.isEmpty ? 'Hello!' : 'Hello! $name',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            category == TravelCategory.packages
                ? 'Where would you like to go?'
                : category.tagline,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          SearchBox(
            onTap: () => openSearch(context, category: category, type: type),
          ),
        ],
      ),
    );
  }
}

/// A white icon in the header, with a number on it when [count] isn't zero.
class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.count = 0,
  });

  /// Four of these fit beside the logo on the smallest phones.
  static const size = BoxConstraints.tightFor(width: 48, height: 48);

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final int count;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    color: Colors.white,
    padding: EdgeInsets.zero,
    constraints: size,
    onPressed: onPressed,
    icon: Badge(
      isLabelVisible: count > 0,
      backgroundColor: AppColors.cyan,
      textColor: AppColors.navy,
      label: Text('$count'),
      child: Icon(icon),
    ),
  );
}
