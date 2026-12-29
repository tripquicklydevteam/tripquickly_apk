import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/core/theme/app_theme.dart';
import 'package:tripquickly/features/bookings/screens/trip_details_screen.dart';
import 'package:tripquickly/features/bookings/widgets/trip_fields.dart';
import 'package:tripquickly/features/categories/data/browse_section.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/destinations/screens/destination_detail_screen.dart';
import 'package:tripquickly/features/destinations/screens/destination_list_screen.dart';
import 'package:tripquickly/features/destinations/screens/destination_listing_screen.dart';
import 'package:tripquickly/features/destinations/widgets/destination_tile.dart';
import 'package:tripquickly/features/destinations/widgets/place_card.dart';
import 'package:tripquickly/features/destinations/widgets/place_tiles.dart';
import 'package:tripquickly/features/destinations/screens/place_screen.dart';
import 'package:tripquickly/features/explore/widgets/search_box.dart';
import 'package:tripquickly/features/home/data/where_to_go_feed.dart';
import 'package:tripquickly/features/home/home_screen.dart';
import 'package:tripquickly/features/home/widgets/best_deals.dart';
import 'package:tripquickly/features/home/widgets/best_selling.dart';
import 'package:tripquickly/features/home/widgets/deal_deck.dart';
import 'package:tripquickly/features/home/widgets/holiday_packages.dart';
import 'package:tripquickly/features/home/widgets/home_nav_bar.dart';
import 'package:tripquickly/features/home/widgets/offer_zone.dart';
import 'package:tripquickly/features/home/widgets/package_category_tabs.dart';
import 'package:tripquickly/features/home/widgets/package_type_tabs.dart';
import 'package:tripquickly/features/home/widgets/photo_ring.dart';
import 'package:tripquickly/features/home/widgets/service_tabs.dart';
import 'package:tripquickly/features/home/widgets/stay_sections.dart';
import 'package:tripquickly/features/home/widgets/top_destinations.dart';
import 'package:tripquickly/features/home/widgets/where_to_go.dart';
import 'package:tripquickly/features/hotels/screens/hotel_reviews_screen.dart';
import 'package:tripquickly/features/hotels/screens/stay_detail_screen.dart';
import 'package:tripquickly/features/listings/screens/listings_screen.dart';
import 'package:tripquickly/features/listings/widgets/view_switch.dart';
import 'package:tripquickly/features/notifications/screens/notifications_screen.dart';
import 'package:tripquickly/features/packages/data/package_categories.dart';
import 'package:tripquickly/features/packages/screens/package_detail_screen.dart';
import 'package:tripquickly/features/packages/screens/package_list_screen.dart';
import 'package:tripquickly/features/profile/screens/edit_profile_screen.dart';
import 'package:tripquickly/features/profile/widgets/coin_avatar.dart';
import 'package:tripquickly/features/search/screens/search_page.dart';
import 'package:tripquickly/features/search/widgets/search_panel.dart';
import 'package:tripquickly/features/support/screens/enquiry_screen.dart';
import 'package:tripquickly/features/visa/data/visa_catalog.dart';
import 'package:tripquickly/features/visa/visa_screen.dart';
import 'package:tripquickly/features/wishlist/screens/wishlist_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/account.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/filter_bar.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';
import 'package:tripquickly/shared/widgets/listing_tickets.dart';
import 'package:tripquickly/shared/widgets/logo_orbit.dart';
import 'package:tripquickly/shared/widgets/notched_photo.dart';
import 'package:tripquickly/shared/widgets/profile_avatar.dart';

/// A one-pixel PNG.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9'
  'awAAAABJRU5ErkJggg==',
);

void main() {
  setUp(() => session.signIn(phone: '9876543210', name: 'Asha Roy'));

  // The header never stops moving, so pumpAndSettle can't be used.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, Widget screen) async {
    tester.view
      ..physicalSize = const Size(320, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: screen));
  }

  int tab(WidgetTester tester) =>
      tester.widget<HomeNavBar>(find.byType(HomeNavBar)).selected;

  testWidgets('the header shows the flying logo', (tester) async {
    await open(tester, const HomeScreen());
    expect(find.byType(FlyingLogo), findsOneWidget);
    expect(find.text('Hello! Asha'), findsOneWidget);
  });

  testWidgets('search and notifications open their pages', (tester) async {
    await open(tester, const HomeScreen());
    await tester.tap(find.byType(SearchBox));
    await settle(tester);
    expect(find.byType(SearchPanel), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await settle(tester);
    await tester.tap(find.byTooltip('Notifications'));
    await settle(tester);
    expect(find.byType(NotificationsScreen), findsOneWidget);
  });

  testWidgets('the search icon opens fields for all three sections', (
    tester,
  ) async {
    await open(tester, const HomeScreen());
    await tester.tap(find.byTooltip('Search').first);
    await settle(tester);
    expect(find.byType(SearchPage), findsOneWidget);
    for (final label in ['Package', 'Hotel', 'Homestay']) {
      expect(find.widgetWithText(Tab, label), findsOneWidget);
    }
  });

  testWidgets('the photo shows the TQ Coins', (tester) async {
    await open(tester, const HomeScreen());
    expect(
      find.descendant(
        of: find.byType(CoinAvatar),
        matching: find.text(CoinAvatar.short(session.coinBalance)),
      ),
      findsOneWidget,
    );
    expect([0, 850, 1250, 12800, 250000].map(CoinAvatar.short), [
      '0',
      '850',
      '1,250',
      '12K',
      '250K',
    ]);
  });

  testWidgets('wishlist and photo open their pages', (tester) async {
    session.toggleWish(Catalog.packages.first);
    await open(tester, const HomeScreen());
    final wishlist = find.byTooltip('Wishlist').first;
    expect(
      find.descendant(of: wishlist, matching: find.text('1')),
      findsOneWidget,
    );
    await tester.tap(wishlist);
    await settle(tester);
    expect(find.byType(WishlistScreen), findsOneWidget);
    expect(find.byType(ListingTicket), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await settle(tester);
    await tester.tap(find.byTooltip('My account'));
    await settle(tester);
    expect(tab(tester), 4);
  });

  testWidgets('every tab in the bottom bar opens', (tester) async {
    await open(tester, const HomeScreen());
    for (final (index, label) in [
      'Home',
      'Explore',
      'Category',
      'Trips',
      'Account',
    ].indexed.toList().reversed) {
      final button = find.descendant(
        of: find.byType(HomeNavBar),
        matching: find.text(label),
      );
      await tester.tap(button);
      await settle(tester);
      expect(tab(tester), index);
      expect(
        tester.getSemantics(button),
        isSemantics(label: label, isButton: true, isSelected: true),
      );
    }
  });

  testWidgets('the round button travels between tabs without a jump', (
    tester,
  ) async {
    await open(tester, const HomeScreen());
    Finder inBar(Finder matching) =>
        find.descendant(of: find.byType(HomeNavBar), matching: matching);
    // The button's own box, which is the only circle in the bar.
    final button = inBar(
      find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).shape == BoxShape.circle,
      ),
    );
    var last = tester.getCenter(button).dx;
    Future<void> follow(int frames, {required String to}) async {
      await tester.tap(inBar(find.text(to)));
      // Takes the tap without moving time on.
      await tester.pump();
      expect(tester.getCenter(button).dx, closeTo(last, 0.01));
      final goal = tester.getCenter(inBar(find.text(to))).dx;
      for (var i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final now = tester.getCenter(button).dx;
        expect((now - last).abs(), lessThan(24));
        expect((goal - now).abs(), lessThanOrEqualTo((goal - last).abs()));
        last = now;
      }
    }

    await follow(14, to: 'Account');
    // Turns back halfway.
    await follow(40, to: 'Explore');
    expect(last, closeTo(tester.getCenter(inBar(find.text('Explore'))).dx, 1));
  });

  testWidgets('the bar never covers the end of a page', (tester) async {
    await open(tester, const HomeScreen());
    for (final label in ['Home', 'Explore', 'Account']) {
      await tester.tap(
        find.descendant(
          of: find.byType(HomeNavBar),
          matching: find.text(label),
        ),
      );
      await settle(tester);
      final page = find.byWidgetPredicate(
        (widget) =>
            widget is SingleChildScrollView &&
            widget.scrollDirection == Axis.vertical,
      );
      await tester.drag(page.first, const Offset(0, -20000));
      await settle(tester);
      final content = find.descendant(
        of: page.first,
        matching: find.byType(Column),
      );
      expect(
        tester.getBottomLeft(content.first).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(HomeNavBar)).dy),
        reason: label,
      );
    }
  });

  test('initials come from the first and last name', () {
    for (final (first, last, initials) in [
      ('Rahul', 'Bera', 'RB'),
      ('rahul', 'kumar bera', 'RB'),
      ('Rahul', '', 'R'),
      ('', '', ''),
    ]) {
      expect(UserProfile(firstName: first, lastName: last).initials, initials);
    }
  });

  testWidgets('initials show until there is a photo', (tester) async {
    await open(tester, const HomeScreen());
    expect(find.text('AR'), findsOneWidget);
  });

  testWidgets('the four tabs on Home show their own sections', (tester) async {
    await open(tester, const HomeScreen());
    await settle(tester);
    final tabs = find.byType(ServiceTab);
    expect(tabs, findsNWidgets(4));
    final tops = {for (var i = 0; i < 4; i++) tester.getTopLeft(tabs.at(i)).dy};
    expect(tops, hasLength(1), reason: 'all in one row');

    /// The kinds of things in view, or null for visas.
    Set<ListingKind> shown() => {
      if (find.byType(PackageTile).evaluate().isNotEmpty) ListingKind.package,
      for (final tile in tester.widgetList<StayTile>(find.byType(StayTile)))
        tile.stay.kind,
      for (final card in tester.widgetList<DealCard>(find.byType(DealCard)))
        card.listing.kind,
    };
    for (final (name, kinds) in [
      ('Hotel', {ListingKind.hotel}),
      ('Visa', <ListingKind>{}),
      ('Homestay', {ListingKind.homestay}),
      ('Package', {ListingKind.package}),
    ]) {
      final tab = find.widgetWithText(ServiceTab, name);
      // The whole tab can be tapped, up to its top.
      await tester.tapAt(tester.getRect(tab).topCenter + const Offset(0, 8));
      await settle(tester);
      expect(shown(), kinds, reason: name);
      expect(tester.widget<ServiceTab>(tab).isOpen, isTrue);
      expect(find.byType(PlaceCard), findsNWidgets(name == 'Visa' ? 4 : 0));
    }

    // Group and Personal Package belong to the packages only.
    expect(find.byType(PackageTypeTabs), findsOneWidget);
    await tester.tap(find.widgetWithText(ServiceTab, 'Hotel'));
    await settle(tester);
    expect(find.byType(PackageTypeTabs), findsNothing);
  });

  testWidgets('hotels and homestays on Home open', (tester) async {
    await open(tester, const HomeScreen());
    for (final (name, kind) in [
      ('Hotel', ListingKind.hotel),
      ('Homestay', ListingKind.homestay),
    ]) {
      final tab = find.widgetWithText(ServiceTab, name);
      await tester.ensureVisible(tab);
      await settle(tester);
      await tester.tap(tab);
      await settle(tester);
      final stays = StayGrid.staysOf(kind);
      expect(stays.toSet(), hasLength(StayGrid.count));
      expect(find.byType(StayTile), findsNWidgets(stays.length));
      final tile = find.byType(StayTile).last;
      await tester.ensureVisible(tile);
      await settle(tester);
      await tester.tap(tile);
      await settle(tester);
      expect(
        tester.widget<StayDetailScreen>(find.byType(StayDetailScreen)).stay,
        stays.last,
      );
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await settle(tester);

      final all = find.text('View all destinations');
      await tester.ensureVisible(all);
      await settle(tester);
      await tester.tap(all);
      await settle(tester);
      expect(
        tester.widget<ListingsScreen>(find.byType(ListingsScreen)).view,
        ListingsView.destinations,
      );
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await settle(tester);
    }
  });

  testWidgets('the photo ring turns and opens', (tester) async {
    await open(tester, const HomeScreen());
    final semantics = tester.ensureSemantics();
    for (final (tab, name, type) in [
      ('Package', 'Group Packages', PackageDetailScreen),
      ('Hotel', 'Hotels', StayDetailScreen),
      ('Homestay', 'Homestays', StayDetailScreen),
    ]) {
      await tester.ensureVisible(find.widgetWithText(ServiceTab, tab));
      await settle(tester);
      await tester.tap(find.widgetWithText(ServiceTab, tab));
      await settle(tester);
      final ring = find.byType(PhotoRing);
      final tiles = find.descendant(of: ring, matching: find.byType(RingTile));
      final photos = tester.widget<PhotoRing>(ring).photos;
      expect({for (final photo in photos) photo.image}, hasLength(8));
      expect(tiles, findsNWidgets(8));
      await Scrollable.ensureVisible(tester.element(ring), alignment: 0.5);
      await settle(tester);

      // It turns by itself, and faster with a finger.
      Offset first() => tester.getCenter(tiles.first);
      final start = first();
      await tester.pump(const Duration(seconds: 1));
      final byItself = (first() - start).distance;
      expect(byItself, greaterThan(5));
      final before = first();
      await tester.drag(tiles.first, const Offset(60, 0));
      await tester.pump();
      expect((first() - before).distance, greaterThan(30));

      await tester.tap(tiles.at(3));
      await settle(tester);
      expect(find.byType(type), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await settle(tester);

      await tester.tap(find.text('View all $name'));
      await settle(tester);
      expect(ring, findsNothing);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await settle(tester);
    }
    semantics.dispose();
  });

  testWidgets('top destinations swipe round and open', (tester) async {
    await open(tester, const HomeScreen());
    await settle(tester);
    final fan = find.byType(TopDestinations);
    await tester.ensureVisible(fan);
    await settle(tester);
    // The last one drawn is in front.
    String front() => tester
        .widget<TopDestinationCard>(find.byType(TopDestinationCard).last)
        .place
        .name;
    final names = [
      for (final place in TopDestinations.placesOf(PackageType.group))
        place.name,
    ];
    expect(find.byType(TopDestinationCard), findsNWidgets(3));
    expect(front(), names.first);

    await tester.fling(fan, const Offset(120, 0), 600);
    await settle(tester);
    expect(front(), names.last);
    await tester.fling(fan, const Offset(-120, 0), 600);
    await settle(tester);
    expect(front(), names.first);

    // A card at the side comes to the front, and then opens.
    await tester.tapAt(tester.getCenter(fan) + const Offset(130, 0));
    await settle(tester);
    expect(front(), names[1]);
    expect(find.byType(DestinationDetailScreen), findsNothing);
    await tester.tap(find.byType(TopDestinationCard).last);
    await settle(tester);
    final page = tester.widget<DestinationDetailScreen>(
      find.byType(DestinationDetailScreen),
    );
    expect(page.destination.name, names[1]);
  });

  testWidgets('Home lists packages that open', (tester) async {
    expect(HolidayPackages.packagesOf(PackageType.personal), hasLength(16));
    final packages = HolidayPackages.packagesOf(PackageType.group);
    expect(packages.toSet(), hasLength(16));
    expect(Catalog.packagesOf(PackageType.group), containsAll(packages));
    // Every destination comes once before any comes again.
    final places = {for (final item in packages) item.destination};
    expect({
      for (final item in packages.take(places.length)) item.destination,
    }, places);

    await open(tester, const HomeScreen());
    final tiles = find.descendant(
      of: find.byType(HolidayPackages),
      matching: find.byType(PackageTile),
    );
    expect(tiles, findsNWidgets(packages.length));
    final last = tiles.last;
    await tester.ensureVisible(last);
    await settle(tester);
    await tester.tap(last);
    await settle(tester);
    final page = tester.widget<PackageDetailScreen>(
      find.byType(PackageDetailScreen),
    );
    expect(page.package, packages.last);
  });

  testWidgets('Home lists the biggest discounts that open', (tester) async {
    expect(BestDeals.packagesOf(PackageType.personal), hasLength(8));
    final deals = BestDeals.packagesOf(PackageType.group);
    final left = Catalog.packagesOf(PackageType.group)
        .where((item) => !deals.contains(item));
    for (final item in left) {
      expect(
        item.discountPercent,
        lessThanOrEqualTo(deals.last.discountPercent),
      );
    }

    await open(tester, const HomeScreen());
    // The front card is drawn last, with the next two behind it.
    Listing front() =>
        tester.widgetList<DealCard>(find.byType(DealCard)).last.listing;
    final deck = find.byType(DealDeck);
    expect(find.byType(DealCard), findsNWidgets(3));
    expect(front(), deals.first);
    await tester.ensureVisible(find.byType(DealCard).last);
    await settle(tester);

    // Round and round, both ways.
    final middle = tester.getCenter(find.byType(DealCard).last);
    await tester.flingFrom(middle, const Offset(100, 0), 600);
    await settle(tester);
    expect(front(), deals[1]);
    for (var i = 0; i < 2; i++) {
      await tester.flingFrom(middle, const Offset(-100, 0), 600);
      await settle(tester);
    }
    expect(front(), deals.last);

    // The edge of the next card brings it to the front.
    await tester.tapAt(
      tester.getRect(find.byType(DealCard).last).centerLeft -
          const Offset(12, 0),
    );
    await settle(tester);
    expect(front(), deals.first);
    expect(deck, findsOneWidget);
    await tester.tap(find.text('View Package').last);
    await settle(tester);
    final page = tester.widget<PackageDetailScreen>(
      find.byType(PackageDetailScreen),
    );
    expect(page.package, deals.first);
  });

  testWidgets('Group and Personal Package split everything on Home', (
    tester,
  ) async {
    await open(tester, const HomeScreen());
    Set<PackageType> shown() => {
      for (final card in tester.widgetList<PackageTile>(
        find.byType(PackageTile),
      ))
        card.package.type,
      for (final card in tester.widgetList<DealCard>(find.byType(DealCard)))
        (card.listing as TourPackage).type,
    };
    void expectOpen(PackageType type) {
      expect(shown(), {type});
      for (final other in PackageType.values) {
        expect(
          tester.getSemantics(find.text(other.label)),
          isSemantics(
            label: other.label,
            isButton: true,
            isSelected: other == type,
          ),
        );
      }
    }

    expectOpen(PackageType.group);
    await tester.tap(find.text(PackageType.personal.label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    // Both are in view on the way.
    expect(shown(), PackageType.values.toSet());
    await settle(tester);
    expectOpen(PackageType.personal);

    // Turns back halfway.
    await tester.tap(find.text(PackageType.group.label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text(PackageType.personal.label));
    await settle(tester);
    expectOpen(PackageType.personal);
    final viewAll = find.descendant(
      of: find.byType(HolidayPackages),
      matching: find.text('View all'),
    );
    await tester.ensureVisible(viewAll);
    await settle(tester);
    await tester.tap(viewAll);
    await settle(tester);
    expect(
      tester.widget<ListingsScreen>(find.byType(ListingsScreen)).type,
      PackageType.personal,
    );
    expect(
      find.text(
        '${Catalog.packagesOf(PackageType.personal).length} packages found',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a hotel shows its discount and price like a package', (
    tester,
  ) async {
    final hotel = Catalog.stays.firstWhere((stay) => stay.discountPercent > 0);
    await open(tester, Scaffold(body: ListView(children: [StayTile(hotel)])));
    expect(find.byType(HighlightBadge), findsNothing);
    expect(
      find.widgetWithText(SaleBadge, '${hotel.discountPercent}% OFF'),
      findsOneWidget,
    );
    expect(find.text('₹ ${hotel.price.grouped} / night'), findsOneWidget);
    final old = tester.widget<Text>(find.text('₹ ${hotel.oldPrice.grouped}'));
    expect(old.style!.decoration, TextDecoration.lineThrough);
    expect(old.style!.decorationColor, AppColors.sale);
  });

  testWidgets('every package on Home can be saved to the wishlist', (
    tester,
  ) async {
    await open(tester, const HomeScreen());
    for (final (section, card, package) in [
      (
        PackageCategoryTabs,
        PackageTile,
        packageCategoriesOf(PackageType.group).first.packages.first,
      ),
      (
        HolidayPackages,
        PackageTile,
        HolidayPackages.packagesOf(PackageType.group)[1],
      ),
    ]) {
      final cards = find.descendant(
        of: find.byType(section),
        matching: find.byType(card),
      );
      final hearts = find.descendant(
        of: find.byType(section),
        matching: find.byType(WishButton),
      );
      expect(hearts, findsNWidgets(cards.evaluate().length));
      // The discount is on the left half of the photo.
      final badge = find.descendant(
        of: cards.first,
        matching: find.byType(SaleBadge),
      );
      final photo = tester.getRect(
        find.descendant(of: cards.first, matching: find.byType(NotchedPhoto)),
      );
      expect(photo.contains(tester.getRect(badge).topLeft), isTrue);
      expect(
        tester.getRect(badge).right,
        lessThan(tester.getRect(hearts.first).left + 1),
      );
      final heart = find
          .byWidgetPredicate(
            (widget) => widget is WishButton && widget.listing == package,
          )
          .hitTestable();
      final own = find.descendant(
        of: find.byType(section),
        matching: find.byWidgetPredicate(
          (widget) => widget is WishButton && widget.listing == package,
        ),
      );
      await tester.ensureVisible(own);
      await settle(tester);
      final before = session.isWished(package);
      await tester.tap(heart.first);
      await settle(tester);
      expect(session.isWished(package), !before);
      expect(find.byType(PackageDetailScreen), findsNothing);
    }
  });

  test('no package category is empty, and all packages are in one', () {
    for (final type in PackageType.values) {
      for (final category in packageCategoriesOf(type)) {
        expect(category.packages, isNotEmpty, reason: category.name);
        expect(category.packages.every((item) => item.type == type), isTrue);
        for (final child in category.children) {
          expect(child.packages, isNotEmpty, reason: child.name);
          expect(category.packages, containsAll(child.packages));
        }
      }
    }
    for (final package in Catalog.packages) {
      expect(
        packageCategoriesOf(package.type)
            .any((category) => category.contains(package)),
        isTrue,
        reason: package.title,
      );
    }
  });

  testWidgets('tabs and sub-categories choose the top 9 packages', (
    tester,
  ) async {
    await open(tester, const HomeScreen());
    final section = find.byType(PackageCategoryTabs);
    await tester.ensureVisible(section);
    await settle(tester);
    List<TourPackage> shown() => [
      for (final card in tester.widgetList<PackageTile>(
        find.descendant(of: section, matching: find.byType(PackageTile)),
      ))
        card.package,
    ];
    Future<void> choose(Finder finder) async {
      await tester.ensureVisible(finder);
      await settle(tester);
      await tester.tap(finder);
      await settle(tester);
    }

    final categories = packageCategoriesOf(PackageType.group);
    for (final category in categories) {
      await choose(find.widgetWithText(Tab, category.name));
      expect(shown(), category.packages.take(9));
      for (final child in category.children) {
        await choose(find.widgetWithText(ChoiceChip, child.name));
        expect(shown(), child.packages.take(9));
      }
    }

    final withChildren = categories.lastWhere(
      (category) => category.children.isNotEmpty,
    );
    final chosen = withChildren.children.last;
    await choose(find.widgetWithText(Tab, withChildren.name));
    await choose(find.widgetWithText(ChoiceChip, chosen.name));
    await choose(find.descendant(of: section, matching: find.text('View all')));
    final list = tester.widget<PackageListScreen>(
      find.byType(PackageListScreen),
    );
    expect(list.category, chosen);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await settle(tester);
    await choose(
      find.descendant(of: section, matching: find.byType(PackageTile)).first,
    );
    final page = tester.widget<PackageDetailScreen>(
      find.byType(PackageDetailScreen),
    );
    expect(page.package, chosen.packages.first);
  });

  for (final (category, type) in [
    for (final type in PackageType.values) (TravelCategory.packages, type),
    for (final category in TravelCategory.values.skip(1)) (category, null),
  ]) {
    testWidgets(
      'Where 2 Go opens every kind of card: ${(type ?? category).name}',
      (tester) async {
        final feed = whereToGo(category, type);
        expect(feed.length, greaterThanOrEqualTo(9));
        expect({for (final item in feed) item.image}, hasLength(feed.length));

        await open(tester, const HomeScreen());
        await tester.tap(find.byType(ServiceTab).at(category.index));
        await settle(tester);
        if (type != null) {
          await tester.tap(find.text(type.label));
          await settle(tester);
        }
        final section = find.byWidgetPredicate(
          (widget) =>
              widget is WhereToGo &&
              widget.category == category &&
              widget.type == type,
        );
        expect(
          find.descendant(of: section, matching: find.byType(FeedCard)),
          // As many in each of the two columns.
          findsNWidgets(feed.length ~/ 2 * 2),
        );
        final kinds = {
          for (final item in feed.reversed) item.runtimeType: item,
        };
        expect(kinds, hasLength(3));
        for (final item in kinds.values) {
          final card = find.byWidgetPredicate(
            (widget) => widget is FeedCard && widget.item == item,
          );
          await tester.ensureVisible(card);
          await settle(tester);
          await tester.tap(card);
          await settle(tester);
          final page = switch (item) {
            PlaceItem(type: _?) => DestinationDetailScreen,
            PlaceItem() || VisaItem() => DestinationListingScreen,
            ListingItem(listing: TourPackage()) => PackageDetailScreen,
            ListingItem() => StayDetailScreen,
            CollectionItem(:final screen) => screen.runtimeType,
          };
          expect(find.byType(page), findsOneWidget);
          Navigator.of(tester.element(find.byType(page))).pop();
          await settle(tester);
        }
      },
    );
  }

  group('the offer zone', () {
    testWidgets('is second last, above Where 2 Go', (tester) async {
      await open(tester, const HomeScreen());
      final zone = tester.getRect(find.byType(OfferZone));
      expect(
        zone.top,
        greaterThanOrEqualTo(tester.getBottomLeft(find.byType(BestSelling)).dy),
      );
      expect(
        tester.getTopLeft(find.byType(BestSelling)).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(find.byType(BestDeals)).dy),
      );
      expect(
        tester.getTopLeft(find.byType(WhereToGo)).dy,
        greaterThanOrEqualTo(zone.bottom),
      );
    });

    // The open slide is the one in the middle.
    Offer shown(WidgetTester tester) => tester
        .widgetList<OfferSlide>(find.byType(OfferSlide))
        .firstWhere((slide) => slide.side.abs() < 0.01)
        .offer;
    final offers = OfferZone.offersOf(PackageType.group);
    final slides = find.descendant(
      of: find.byType(OfferZone),
      matching: find.byType(PageView),
    );

    testWidgets('slides by itself until touched', (tester) async {
      await open(tester, const HomeScreen());
      expect(shown(tester), offers.first);
      await tester.pump(const Duration(seconds: 5));
      await settle(tester);
      expect(shown(tester), offers[1]);

      await tester.ensureVisible(slides);
      await tester.pump();
      final finger = await tester.startGesture(tester.getCenter(slides));
      await tester.pump(const Duration(seconds: 7));
      await settle(tester);
      expect(shown(tester), offers[1]);
      await finger.moveBy(const Offset(0, 1));
      await finger.cancel();
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      await settle(tester);
      expect(shown(tester), offers[2]);
    });

    testWidgets('stays still when animations are off', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await open(tester, const HomeScreen());
      final first = tester.getTopLeft(find.text(offers.first.headline));
      await tester.pump(const Duration(seconds: 12));
      await settle(tester);
      expect(tester.getTopLeft(find.text(offers.first.headline)), first);
    });

    testWidgets('swipes round, and every offer opens', (tester) async {
      await open(tester, const HomeScreen());
      await tester.ensureVisible(slides);
      await settle(tester);
      await tester.fling(slides, const Offset(150, 0), 800);
      await settle(tester);
      expect(shown(tester), offers.last);
      for (final offer in offers) {
        await tester.fling(slides, const Offset(-150, 0), 800);
        await settle(tester);
        expect(shown(tester), offer);
        await tester.tap(
          find.descendant(of: slides, matching: find.text(offer.headline)),
        );
        await settle(tester);
        expect(find.byType(HomeScreen), findsNothing, reason: offer.label);
        tester.state<NavigatorState>(find.byType(Navigator)).pop();
        await settle(tester);
      }
    });

    testWidgets('a coupon code is copied', (tester) async {
      final copied = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text']);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await open(tester, const HomeScreen());
      await tester.ensureVisible(slides);
      await settle(tester);
      await tester.tap(find.text(Catalog.coupons.first.code));
      await settle(tester);
      expect(copied, [Catalog.coupons.first.code]);
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  });

  testWidgets('top destinations slide by themselves until touched', (
    tester,
  ) async {
    await open(tester, const HomeScreen());
    String front() => tester
        .widget<TopDestinationCard>(find.byType(TopDestinationCard).last)
        .place
        .name;
    final names = [
      for (final place in TopDestinations.placesOf(PackageType.group))
        place.name,
    ];
    await tester.pump(const Duration(seconds: 4));
    await settle(tester);
    expect(front(), names[1]);

    final fan = find.byType(TopDestinations);
    await tester.ensureVisible(fan);
    await tester.pump();
    final finger = await tester.startGesture(tester.getCenter(fan));
    await finger.moveBy(const Offset(-30, 0));
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    expect(front(), names[1]);
    await finger.up();
    await settle(tester);
    expect(front(), names[1]);
  });

  for (final category in TravelCategory.values) {
    testWidgets('a ${category.name} destination can be found and opened', (
      tester,
    ) async {
      await open(tester, category.destinationsScreen);
      final isVisa = category == TravelCategory.visa;
      final cards = find.byType(isVisa ? PlaceCard : PlaceTile);
      final places = isVisa
          ? category.places
          : BrowseSection.of(category, PackageType.group).places;
      expect(cards, findsNWidgets(places.length));

      await tester.enterText(find.byType(TextField), 'no such place');
      await tester.pump();
      expect(cards, findsNothing);

      final place = places.last;
      await tester.enterText(find.byType(TextField), place.name.toUpperCase());
      await tester.pump();
      expect(cards, findsOneWidget);
      await tester.ensureVisible(cards);
      await settle(tester);
      await tester.tap(cards);
      await settle(tester);
      if (!isVisa) {
        final page = tester.widget<PlaceScreen>(find.byType(PlaceScreen));
        expect(page.place.section.category, category);
        expect(page.place.name, place.name);
        return;
      }
      final page = tester.widget<DestinationListingScreen>(
        find.byType(DestinationListingScreen),
      );
      expect(page.category, category);
      expect(page.place.name, place.name);
    });
  }

  testWidgets('every listing is one tap away from the destinations', (
    tester,
  ) async {
    await open(tester, TravelCategory.packages.destinationsScreen);
    await tester.tap(find.text(ListingsView.all.label));
    await settle(tester);
    expect(find.byType(ListingTickets), findsOneWidget);
  });

  test('each category has its own listings in every place', () {
    for (final category in TravelCategory.values) {
      for (final place in category.places) {
        final items = category.listingsIn(place);
        if (category == TravelCategory.visa) {
          expect(items, isEmpty);
          expect(visaCountry(place).services, isNotEmpty);
          continue;
        }
        expect(items.length, greaterThan(1), reason: '$category ${place.name}');
        for (final item in items) {
          expect(item.destination, place.name);
          expect(item.kind, switch (category) {
            TravelCategory.packages => ListingKind.package,
            TravelCategory.hotels => ListingKind.hotel,
            _ => ListingKind.homestay,
          });
        }
      }
    }
  });

  test('listing ids are unique and their photos exist', () {
    final ids = Catalog.all.map((item) => item.id);
    expect(ids.toSet().length, ids.length);
    final images = {
      for (final item in Catalog.all) ...item.images,
      for (final place in Catalog.destinations) place.image,
      for (final category in TravelCategory.values)
        for (final place in category.places) place.image,
    };
    for (final image in images) {
      expect(File(image).existsSync(), isTrue, reason: image);
    }
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('a listing can be sorted on ${platform.name}', (tester) async {
      tester.view
        ..physicalSize = const Size(400, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const category = TravelCategory.hotels;
      final goa = category.places.first;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light.copyWith(platform: platform),
          home: DestinationListingScreen(category: category, place: goa),
        ),
      );
      await tester.tap(find.text('Sort'));
      await settle(tester);
      await tester.tap(find.text(SortOrder.lowPrice.label));
      await settle(tester);
      final cheapest = category
          .listingsIn(goa)
          .reduce((a, b) => a.price <= b.price ? a : b);
      final first = tester.widget<WishButton>(
        find.descendant(
          of: find.byType(ListingTicket).first,
          matching: find.byType(WishButton),
        ),
      );
      expect(first.listing, cheapest);
    });
  }

  testWidgets('a destination lists its packages with prices', (tester) async {
    await open(tester, const DestinationListScreen());
    await settle(tester);
    final goa = find.widgetWithText(DestinationTile, 'Goa');
    await tester.ensureVisible(goa);
    await settle(tester);
    await tester.tap(find.descendant(of: goa, matching: find.text('Goa')));
    await settle(tester);
    expect(find.byType(DestinationDetailScreen), findsOneWidget);

    final package = Catalog.packages.firstWhere(
      (package) => package.destination == 'Goa',
    );
    final card = find.widgetWithText(ListingTicket, package.title).first;
    for (final text in [
      package.duration,
      '₹ ${package.price.grouped}',
      '${package.discountPercent}% OFF',
    ]) {
      expect(
        find.descendant(of: card, matching: find.text(text)),
        findsOneWidget,
      );
    }
    await tester.ensureVisible(find.text(package.title).first);
    await settle(tester);
    await tester.tap(find.text(package.title).first);
    await settle(tester);
    expect(find.byType(PackageDetailScreen), findsOneWidget);
  });

  testWidgets('the hotel page shows the chosen room and its buttons work', (
    tester,
  ) async {
    final calls = <String>[];
    const channel = MethodChannel('tripquickly/links');
    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(channel, (call) async {
        calls.add(call.arguments as String);
        return true;
      });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final stay = Catalog.stays.firstWhere((item) => item.id == 'chinar-lake');
    await open(tester, StayDetailScreen(stay: stay));
    final room = stay.rooms.last;
    expect(find.text(room.name), findsOneWidget);

    await tester.tap(find.byTooltip('Share on WhatsApp'));
    await Scrollable.ensureVisible(
      tester.element(find.text('View map')),
      alignment: 0.5,
    );
    await settle(tester);
    await tester.tap(find.text('View map'));
    await tester.tap(find.text('Directions'));
    await tester.pump();
    expect(calls.last, contains('/dir/'));
    expect(calls[1], contains('/search/'));
    expect(calls.first, startsWith('https://wa.me/'));
    expect(calls.last, contains(Uri.encodeComponent(stay.area)));

    await Scrollable.ensureVisible(
      tester.element(find.byTooltip('Save to wishlist')),
      alignment: 0.5,
    );
    await settle(tester);
    expect(session.isWished(stay), isFalse);
    await tester.tap(find.byTooltip('Save to wishlist'));
    await settle(tester);
    expect(session.isWished(stay), isTrue);
    session.toggleWish(stay);

    // In the middle, clear of the bars at the top and bottom.
    await Scrollable.ensureVisible(
      tester.element(find.text(room.name)),
      alignment: 0.5,
    );
    await settle(tester);
    await tester.tap(find.text(room.name));
    await settle(tester);
    // At the top, and in the list of rooms.
    expect(find.text(room.name), findsNWidgets(2));
    expect(
      find.text((room.price * (100 + (stay.taxPercent ?? 12)) ~/ 100).rupees),
      findsOneWidget,
    );

    await tester.tap(find.text('Confirm Booking'));
    await settle(tester);
    final page = tester.widget<TripDetailsScreen>(
      find.byType(TripDetailsScreen),
    );
    expect(page.draft.room, room);
  });

  testWidgets('a hotel from the API is booked with its plan and extras', (
    tester,
  ) async {
    final stay = Catalog.byId('dal-lake-heritage-stay') as Stay;
    await open(tester, StayDetailScreen(stay: stay));
    Future<void> tap(Finder finder) async {
      await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
      await settle(tester);
      await tester.tap(finder);
      await settle(tester);
    }

    // The second room, with breakfast.
    await tap(find.text('Breakfast included').last);
    expect(find.text('₹23,600'), findsOneWidget);
    expect(find.text('+ 18% taxes'), findsOneWidget);
    expect(find.text('3 or more days before check-in: no charge.'), findsOne);

    await tap(find.bySemanticsLabel('Add Honeymoon package'));
    await tap(find.bySemanticsLabel('Add Airport / station pickup'));
    await tap(find.byTooltip('More: Airport / station pickup'));
    expect(find.text('with 2 extras, taxes'), findsOneWidget);

    await tester.tap(find.text('Confirm Booking'));
    await settle(tester);
    final draft = tester
        .widget<TripDetailsScreen>(find.byType(TripDetailsScreen))
        .draft;
    expect(draft.room, stay.rooms.last);
    expect(draft.extras.values, [1, 2]);
    expect(find.text('₹26,500'), findsOneWidget);
  });

  testWidgets('the hotel page opens its reviews', (tester) async {
    final stay = Catalog.byId('dal-lake-heritage-stay') as Stay;
    await open(tester, StayDetailScreen(stay: stay));
    await Scrollable.ensureVisible(
      tester.element(find.text('See all')),
      alignment: 0.5,
    );
    await settle(tester);
    await tester.tap(find.text('See all'));
    await settle(tester);
    expect(find.byType(HotelReviewsScreen), findsOneWidget);
    expect(find.text('Pooja Agarwal'), findsOneWidget);
  });

  testWidgets('the tabs of the hotel page jump to its parts', (tester) async {
    final stay = Catalog.byId('dal-lake-heritage-stay') as Stay;
    await open(tester, StayDetailScreen(stay: stay));
    expect(find.text('Policies'), findsNothing);
    await tester.drag(find.byType(StayDetailScreen), const Offset(0, -500));
    await settle(tester);

    for (final (tab, title) in [
      ('Rooms', 'Choose your room'),
      ('Address', 'Hotel address'),
      ('Policies', 'Hotel policy'),
      ('Rooms', 'Choose your room'),
    ]) {
      await tester.ensureVisible(find.text(tab));
      await tester.pump();
      await tester.tap(find.text(tab));
      await settle(tester);
      expect(find.text(title).hitTestable(), findsOneWidget, reason: tab);
      final selected = tester.widget<Text>(find.text(tab)).style!.color;
      expect(selected, Colors.white, reason: tab);
    }
  });

  testWidgets('a room is booked straight from its card', (tester) async {
    final stay = Catalog.byId('dal-lake-heritage-stay') as Stay;
    await open(tester, StayDetailScreen(stay: stay));
    final book = find.bySemanticsLabel('Book Royal Suite, Room only');
    await Scrollable.ensureVisible(tester.element(book), alignment: 0.5);
    await settle(tester);
    await tester.tap(book);
    await settle(tester);
    final draft = tester
        .widget<TripDetailsScreen>(find.byType(TripDetailsScreen))
        .draft;
    expect(draft.room, stay.rooms[2]);
  });

  testWidgets('dates and guests are chosen at the top of the hotel page', (
    tester,
  ) async {
    final stay = Catalog.byId('dal-lake-heritage-stay') as Stay;
    await open(tester, StayDetailScreen(stay: stay));
    await tester.tap(find.text('Add dates  •  2 guests'));
    await settle(tester);
    await tester.tap(find.byTooltip('More children'));
    await tester.pump();
    // Thursday to Sunday, without going through the calendar.
    final fields = tester.widget<TripFields>(find.byType(TripFields));
    fields.draft
      ..start = DateTime(2027, 1, 7)
      ..stayNights = 3;
    fields.onChanged();
    await tester.tap(find.text('Done'));
    await settle(tester);
    expect(find.text('7–10 Jan  •  3 nights  •  3 guests'), findsOneWidget);
    // Two of the nights have the weekend price: 31,500 and 18% tax.
    expect(find.text('Total (3 nights)'), findsOneWidget);
    expect(find.text('₹37,170'), findsOneWidget);

    await tester.tap(find.text('Confirm Booking'));
    await settle(tester);
    expect(find.text('7 Jan 2027 to 10 Jan 2027'), findsOneWidget);
  });

  testWidgets('the hotel page sets the dates from its rows', (tester) async {
    final stay = Catalog.byId('dal-lake-heritage-stay') as Stay;
    await open(tester, StayDetailScreen(stay: stay));
    Future<void> tap(Finder finder) async {
      await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
      await settle(tester);
      await tester.tap(finder);
      await settle(tester);
    }

    expect(find.text('Demo hotel.'), findsNothing);
    await tap(find.text('Read more'));
    expect(find.textContaining('Demo hotel.'), findsOneWidget);

    final day = DateTime.now().dateOnly.addDays(2);
    await tap(find.text(day.dayMonth));
    await tap(find.text('2 nights'));
    expect(find.text('Total (2 nights)'), findsOneWidget);

    // Goes to the rooms.
    await tap(find.text('Select Room'));
    expect(find.text('Choose your room').hitTestable(), findsOneWidget);

    await tester.tap(find.text('Confirm Booking'));
    await settle(tester);
    final draft = tester
        .widget<TripDetailsScreen>(find.byType(TripDetailsScreen))
        .draft;
    expect(draft.start, day);
    expect(draft.stayNights, 2);
  });

  testWidgets('the package page works like the hotel page', (tester) async {
    final package = Catalog.byId('goa-beach-holiday') as TourPackage;
    await open(tester, PackageDetailScreen(package: package));
    Future<void> tap(Finder finder) async {
      await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
      await settle(tester);
      await tester.tap(finder);
      await settle(tester);
    }

    expect(find.text('Total (2 people)'), findsOneWidget);
    expect(find.text((package.price * 2).rupees), findsOneWidget);
    expect(find.text('1 night'), findsNothing);

    // Nothing sooner than 3 days from now.
    final today = DateTime.now().dateOnly;
    expect(find.text(today.addDays(2).dayMonth), findsNothing);
    await tap(find.text(today.addDays(4).dayMonth));

    await tap(find.text('View Itinerary'));
    expect(find.text('Arrive in South Goa').hitTestable(), findsOneWidget);
    for (final (tab, title) in [
      ('Policies', 'Package policy'),
      ('Included', 'Train Tickets'),
    ]) {
      // The tabs are above the page, which has a title with the same name.
      await tester.ensureVisible(find.text(tab).last);
      await tester.pump();
      await tester.tap(find.text(tab).last);
      await settle(tester);
      expect(find.text(title).hitTestable(), findsOneWidget, reason: tab);
    }

    await tester.tap(find.text('Confirm Booking'));
    await settle(tester);
    final draft = tester
        .widget<TripDetailsScreen>(find.byType(TripDetailsScreen))
        .draft;
    expect(draft.listing, package);
    expect(draft.start, today.addDays(4));
  });

  testWidgets('a visa country starts a visa enquiry', (tester) async {
    await open(tester, const VisaScreen());
    await tester.ensureVisible(find.text('Dubai'));
    await tester.pump();
    await tester.tap(find.text('Dubai'));
    await settle(tester);
    expect(find.byType(DestinationListingScreen), findsOneWidget);
    await tester.tap(find.text('Enquire Now').last);
    await settle(tester);
    expect(find.byType(EnquiryScreen), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Dubai'), findsOneWidget);
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Visa'),
    );
    expect(chip.selected, isTrue);
  });

  testWidgets('a chosen photo is saved and can be removed', (tester) async {
    const channel = MethodChannel('tripquickly/photos');
    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(channel, (_) async => _png);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await open(tester, const EditProfileScreen());
    expect(find.text('Remove photo'), findsNothing);
    // Decoding needs real time.
    await tester.runAsync(() async {
      await tester.tap(find.byType(ProfileAvatar));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    expect(find.text('Remove photo'), findsOneWidget);
    expect(session.profile.photo, isNull);

    await tester.ensureVisible(find.text('Save Changes'));
    await tester.pump();
    await tester.tap(find.text('Save Changes'));
    await settle(tester);
    expect(session.profile.photo, isNotNull);
  });
}
