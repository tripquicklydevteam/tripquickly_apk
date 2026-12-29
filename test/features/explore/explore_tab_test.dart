import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_theme.dart';
import 'package:tripquickly/features/categories/data/browse_section.dart';
import 'package:tripquickly/features/categories/screens/category_screen.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/destinations/screens/destination_listing_screen.dart';
import 'package:tripquickly/features/destinations/screens/place_screen.dart';
import 'package:tripquickly/features/destinations/widgets/place_tiles.dart';
import 'package:tripquickly/features/explore/screens/explore_tab.dart';
import 'package:tripquickly/features/explore/widgets/glance.dart';
import 'package:tripquickly/features/explore/widgets/glance_rows.dart';
import 'package:tripquickly/features/packages/screens/package_detail_screen.dart';
import 'package:tripquickly/features/visa/data/visa_catalog.dart';
import 'package:tripquickly/features/visa/visa_kind_screen.dart';
import 'package:tripquickly/features/visa/widgets/visa_details.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/filter_bar.dart';

void main() {
  Future<void> open(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const ExploreTab()),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await settle(tester);
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> back(WidgetTester tester) async {
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await settle(tester);
  }

  /// The categories, or the destinations, of each part in order.
  Finder icons(TravelCategory category) =>
      find.byType(GlanceIcons).at(category.index);
  Finder tiles(TravelCategory category) =>
      find.byType(LevelGrid).at(category.index);
  Finder within(Finder part, String name) =>
      find.descendant(of: part, matching: find.text(name));

  testWidgets('every category and destination is on the page', (tester) async {
    await open(tester);
    for (final type in PackageType.values) {
      await tap(tester, find.text(type.label));
      for (final category in TravelCategory.values) {
        final names = tester
            .widget<GlanceIcons>(icons(category))
            .entries
            .map((entry) => entry.name);
        final places = tester
            .widgetList<PhotoLabelTile>(
              find.descendant(
                of: tiles(category),
                matching: find.byType(PhotoLabelTile),
              ),
            )
            .map((tile) => tile.name);
        if (category == TravelCategory.visa) {
          expect(names, VisaKind.values.map((kind) => kind.label));
          expect(places, visaCountries.map((country) => country.place.name));
        } else {
          final section = BrowseSection.of(category, type);
          expect(names, section.categories.map((item) => item.name));
          expect(places, section.places.map((place) => place.name));
        }
      }
    }
  });

  testWidgets('the cards at the top lead to each part', (tester) async {
    await open(tester);
    for (final category in TravelCategory.values) {
      final card = find.byType(GlanceCard).at(category.index);
      await tester.ensureVisible(card);
      await settle(tester);
      final heading = find.text(category.title).last;
      final before = tester.getTopLeft(heading).dy;
      await tester.tap(card);
      await settle(tester);
      final after = tester.getTopLeft(heading).dy;
      expect(after, lessThan(before), reason: category.title);
      expect(heading.hitTestable(), findsOneWidget, reason: category.title);
    }
  });

  testWidgets('categories and destinations open in their own part', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Personal Package'));
    for (final (category, name) in [
      (TravelCategory.packages, 'Adventure'),
      (TravelCategory.hotels, 'Beach'),
      (TravelCategory.homestays, 'Villas'),
    ]) {
      final section = BrowseSection.of(category, PackageType.personal);
      await tap(tester, within(icons(category), name));
      final page = tester.widget<CategoryScreen>(find.byType(CategoryScreen));
      expect(page.section, section);
      expect(page.category.name, name);
      await back(tester);

      await tap(tester, within(tiles(category), 'Goa'));
      final place = tester.widget<PlaceScreen>(find.byType(PlaceScreen)).place;
      expect(place.section, section);
      expect(place.name, 'Goa');
      await back(tester);
    }
  });

  testWidgets('visas open by kind and by country', (tester) async {
    await open(tester);
    const visa = TravelCategory.visa;
    await tap(tester, within(icons(visa), 'Visa on Arrival'));
    expect(find.byType(VisaKindScreen), findsOneWidget);
    expect(
      tester
          .widgetList<VisaServicePanel>(find.byType(VisaServicePanel))
          .map((panel) => panel.service.name),
      ['Help with visa on arrival'],
    );
    await back(tester);
    await tap(tester, within(tiles(visa), 'Dubai'));
    expect(find.byType(DestinationListingScreen), findsOneWidget);
  });

  testWidgets('each part has its best sellers, deals and every listing', (
    tester,
  ) async {
    await open(tester);
    List<Listing> row(int index) =>
        tester.widget<ListingRow>(find.byType(ListingRow).at(index)).listings;
    for (final (part, category) in [
      TravelCategory.packages,
      TravelCategory.hotels,
      TravelCategory.homestays,
    ].indexed) {
      final section = BrowseSection.of(category, PackageType.group);
      final all = section.places.expand(section.itemsIn).toSet();
      expect(row(part * 3), hasLength(4));
      expect(all, containsAll(row(part * 3)));
      expect(row(part * 3 + 1), isNotEmpty);
      expect(row(part * 3 + 1).every((i) => i.discountPercent > 0), isTrue);
      expect(all, containsAll(row(part * 3 + 1)));
      expect(row(part * 3 + 2).toSet(), all);
    }

    // The first filter shows the cheap ones only.
    await tap(tester, find.text('Below ₹15,000'));
    expect(row(2), isNotEmpty);
    expect(row(2).every((item) => item.price < 15000), isTrue);
    await tap(tester, find.widgetWithText(BarChip, 'All').first);
    expect(row(2), hasLength(17));
  });

  testWidgets('what was opened comes back as recently viewed', (tester) async {
    session.signIn(phone: '9876543210');
    addTearDown(session.signOut);
    await open(tester);
    expect(find.textContaining('Recently Viewed'), findsNothing);
    final first = tester
        .widget<ListingRow>(find.byType(ListingRow).first)
        .listings
        .first;
    await tap(tester, find.byTooltip('Open ${first.title}').first);
    expect(find.byType(PackageDetailScreen), findsOneWidget);
    await back(tester);
    expect(find.text('Recently Viewed (1)'), findsOneWidget);
    expect(tester.widget<ListingRow>(find.byType(ListingRow).first).listings, [
      first,
    ]);
  });

  test('only the last ten opened are kept, each once', () {
    final session = AppSession();
    final all = Catalog.packages.take(12).toList();
    [...all, all[5]].forEach(session.addViewed);
    expect(session.recentlyViewed, hasLength(10));
    expect(session.recentlyViewed.first, all[5]);
    expect(session.recentlyViewed.toSet(), hasLength(10));
  });

  test('every visa service has a kind, and no kind is empty', () {
    for (final country in visaCountries) {
      for (final service in country.services) {
        expect(service.kinds, isNotEmpty, reason: service.name);
      }
    }
    for (final kind in VisaKind.values) {
      expect(kind.services, isNotEmpty, reason: kind.label);
    }
  });
}
