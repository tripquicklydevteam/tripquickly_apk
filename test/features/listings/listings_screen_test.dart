import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_theme.dart';
import 'package:tripquickly/features/categories/data/browse_section.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/destinations/data/place_tree.dart';
import 'package:tripquickly/features/destinations/screens/place_screen.dart';
import 'package:tripquickly/features/destinations/widgets/place_tiles.dart';
import 'package:tripquickly/features/hotels/screens/stay_detail_screen.dart';
import 'package:tripquickly/features/listings/screens/listings_screen.dart';
import 'package:tripquickly/features/home/widgets/holiday_packages.dart';
import 'package:tripquickly/features/home/widgets/service_tabs.dart';
import 'package:tripquickly/features/home/widgets/stay_sections.dart';
import 'package:tripquickly/features/categories/screens/category_screen.dart';
import 'package:tripquickly/features/categories/widgets/browse_tiles.dart';
import 'package:tripquickly/features/listings/widgets/listing_layout.dart';
import 'package:tripquickly/features/listings/widgets/listings_header.dart';
import 'package:tripquickly/features/listings/widgets/view_switch.dart';
import 'package:tripquickly/features/packages/screens/package_detail_screen.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/filter_bar.dart';
import 'package:tripquickly/shared/widgets/listing_tickets.dart';

void main() {
  setUp(() => ListingLayout.current.value = ListingLayout.list);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(320, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const ListingsScreen()),
    );
  }

  List<Listing> shown(WidgetTester tester) => [
    ...tester.widget<ListingTickets>(find.byType(ListingTickets)).listings,
  ];

  testWidgets('each tab lists only its own', (tester) async {
    await open(tester);
    expect(shown(tester), Catalog.packagesOf(PackageType.group));
    for (final (label, listings) in [
      ('Personal Package', Catalog.packagesOf(PackageType.personal)),
      ('Hotel', Catalog.staysOf(ListingKind.hotel)),
      ('Homestay', Catalog.staysOf(ListingKind.homestay)),
    ]) {
      final tab = find.widgetWithText(ServiceTab, label);
      await tester.tap(tab.evaluate().isEmpty ? find.text(label) : tab);
      await settle(tester);
      expect(shown(tester), listings, reason: label);
    }
  });

  testWidgets('a ticket opens from its photo and from its button', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byType(PageView).first);
    await settle(tester);
    expect(find.byType(PackageDetailScreen), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await settle(tester);

    await tester.tap(find.widgetWithText(ServiceTab, 'Hotel'));
    await settle(tester);
    final button = find.text('View Rooms').first;
    await Scrollable.ensureVisible(tester.element(button), alignment: 0.5);
    await tester.pump();
    await tester.tap(button);
    await settle(tester);
    expect(find.byType(StayDetailScreen), findsOneWidget);
  });

  for (final size in const [Size(320, 640), Size(800, 1000)]) {
    testWidgets('the header is as high in every section at $size', (
      tester,
    ) async {
      await open(tester);
      tester.view.physicalSize = size * tester.view.devicePixelRatio;
      await settle(tester);
      final height = tester.getSize(find.byType(ListingsHeader)).height;
      for (final label in ['Hotel', 'Homestay', 'Package']) {
        await tester.tap(find.widgetWithText(ServiceTab, label));
        await settle(tester);
        expect(
          tester.getSize(find.byType(ListingsHeader)).height,
          height,
          reason: label,
        );
      }
    });
  }

  testWidgets('swiping a photo shows the next and opens nothing', (
    tester,
  ) async {
    await open(tester);
    final photos = find.byType(PageView).first;
    await tester.drag(photos, const Offset(-250, 0));
    await settle(tester);
    final state = tester.state<ScrollableState>(
      find.descendant(of: photos, matching: find.byType(Scrollable)),
    );
    expect(state.position.pixels, greaterThan(0));
    expect(find.byType(PackageDetailScreen), findsNothing);
  });

  testWidgets('each section has its destinations and categories', (
    tester,
  ) async {
    await open(tester);
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await settle(tester);
    }

    Finder tile(ListingsView view) => find.descendant(
      of: find.byType(ViewSwitch),
      matching: find.text(view.label),
    );
    for (final (label, category, type) in [
      ('Group Package', TravelCategory.packages, PackageType.group),
      ('Personal Package', TravelCategory.packages, PackageType.personal),
      ('Hotel', TravelCategory.hotels, PackageType.group),
      ('Homestay', TravelCategory.homestays, PackageType.group),
    ]) {
      final tab = find.widgetWithText(ServiceTab, label);
      await tap(tab.evaluate().isEmpty ? find.text(label) : tab);
      final section = BrowseSection.of(category, type);
      await tap(tile(ListingsView.destinations));
      expect(find.text('All Destinations'), findsOneWidget);
      expect(
        tester
            .widgetList<PlaceTile>(find.byType(PlaceTile))
            .map((card) => card.place.name),
        section.places.map((place) => place.name),
        reason: label,
      );
      await tap(tile(ListingsView.categories));
      expect(find.text('All Categories'), findsOneWidget);
      expect(
        tester
            .widgetList<BrowseBanner>(find.byType(BrowseBanner))
            .map((banner) => banner.name),
        section.categories.map((category) => category.name),
        reason: label,
      );
    }
  });

  Future<void> tapOn(WidgetTester tester, Finder finder) async {
    // At the bottom, as the bar covers the top.
    await Scrollable.ensureVisible(
      tester.element(finder),
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  for (final scale in [1.0, 1.6]) {
    testWidgets('all three layouts fit and show everything at text $scale', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester);
      final packages = Catalog.packagesOf(PackageType.group);
      final hotels = Catalog.staysOf(ListingKind.hotel);
      for (final (layout, perRow) in [
        (ListingLayout.grid, 2),
        (ListingLayout.smallGrid, 3),
      ]) {
        await tapOn(tester, find.byTooltip(layout.label));
        final tiles = find.byType(PackageTile);
        expect(tiles, findsNWidgets(packages.length));
        final top = tester.getTopLeft(tiles.first).dy;
        expect([
          for (var i = 0; i < packages.length; i++)
            if (tester.getTopLeft(tiles.at(i)).dy == top) i,
        ], hasLength(perRow));
      }
      // The layout stays when the section changes.
      await tapOn(tester, find.widgetWithText(ServiceTab, 'Hotel'));
      expect(find.byType(StayTile), findsNWidgets(hotels.length));
      await tapOn(tester, find.byTooltip(ListingLayout.list.label));
      expect(shown(tester), hotels);
    });
  }

  testWidgets('a tile opens its page', (tester) async {
    await open(tester);
    await tapOn(tester, find.byTooltip(ListingLayout.smallGrid.label));
    await tapOn(tester, find.byType(PackageTile).first);
    expect(find.byType(PackageDetailScreen), findsOneWidget);
  });

  testWidgets('a quick filter works with one tap, and clears', (tester) async {
    await open(tester);
    final all = shown(tester);
    await tapOn(tester, find.widgetWithText(BarChip, 'Beach'));
    final beach = shown(tester).cast<TourPackage>();
    expect(beach.length, lessThan(all.length));
    expect(
      beach.every((item) => item.themes.contains(PackageTheme.beach)),
      isTrue,
    );
    await tapOn(tester, find.text('Clear all'));
    expect(shown(tester), all);
  });

  testWidgets('the filter sheet counts what will show', (tester) async {
    await open(tester);
    await tapOn(tester, find.text('Filters'));
    final all = Catalog.packagesOf(PackageType.group);
    expect(find.text('Show ${all.length} packages'), findsOneWidget);
    await tapOn(tester, find.text('On sale only'));
    final onSale = all.where((item) => item.discountPercent > 0);
    await tapOn(tester, find.text('Show ${onSale.length} packages'));
    expect(shown(tester), onSale);
    expect(find.text('Filters (1)'), findsOneWidget);
  });

  testWidgets('the bar stays in view, and the page goes back up', (
    tester,
  ) async {
    await open(tester);
    final chip = find.widgetWithText(BarChip, 'Filters');
    final start = tester.getTopLeft(chip).dy;
    await tester.dragFrom(const Offset(160, 700), const Offset(0, -1500));
    await settle(tester);
    final pinned = tester.getTopLeft(chip).dy;
    expect(pinned, inInclusiveRange(1, start));
    // It can still be used up there.
    await tester.tap(find.widgetWithText(BarChip, 'Sort'));
    await settle(tester);
    await tester.tap(find.text(SortOrder.lowPrice.label).last);
    await settle(tester);
    expect(tester.getTopLeft(chip).dy, closeTo(pinned, 1));
    // The cheapest is in view, just below the bar.
    final first = tester.getTopLeft(find.byType(ListingTicket).first).dy;
    expect(first, inInclusiveRange(pinned, pinned + 200));

    await tester.dragFrom(const Offset(160, 700), const Offset(0, -1500));
    await settle(tester);
    await tester.tap(find.byTooltip('Back to top'));
    await settle(tester);
    expect(tester.getTopLeft(chip).dy, start);
  });

  /// Every section, with its destinations.
  final sections = [
    for (final type in PackageType.values)
      BrowseSection.of(TravelCategory.packages, type),
    BrowseSection.of(TravelCategory.hotels, PackageType.group),
    BrowseSection.of(TravelCategory.homestays, PackageType.group),
  ];

  test('every place has something to book, all from the place above it', () {
    for (final section in sections) {
      for (final top in PlaceNode.of(section)) {
        for (final place in top.all) {
          final name = '${place.name}, ${place.within}';
          expect(place.level, lessThanOrEqualTo(3), reason: name);
          expect(place.items, isNotEmpty, reason: name);
          for (final child in place.children) {
            expect(place.items, containsAll(child.items), reason: name);
            expect(place.stays, containsAll(child.stays), reason: name);
          }
          if (place.level == 1) {
            // Nothing is lost on the way down.
            final below = {for (final child in place.children) ...child.items};
            expect(below, place.items.toSet(), reason: name);
          }
        }
      }
    }
  });

  Finder tile(String name) => find.ancestor(
    of: find.text(name),
    matching: find.byWidgetPredicate(
      (widget) => widget is PlaceTile && widget.onTap != null,
    ),
  );
  PlaceNode openPlace(WidgetTester tester) =>
      tester.widget<PlaceScreen>(find.byType(PlaceScreen)).place;

  testWidgets('destinations open level by level, and lead back', (
    tester,
  ) async {
    await open(tester);
    await tapOn(tester, find.widgetWithText(ServiceTab, 'Hotel'));
    await tapOn(tester, find.text('Destinations'));
    var last = Size.infinite;
    for (final (i, name) in ['Goa', 'North Goa', 'Baga'].indexed) {
      // Smaller at each level.
      final size = tester.getSize(tile(name));
      expect(size.width, lessThan(last.width));
      expect(size.height, lessThan(last.height));
      last = size;
      await tapOn(tester, tile(name));
      expect(openPlace(tester).name, name);
      expect(openPlace(tester).level, i + 1);
    }
    expect(shown(tester).single.title, 'Baga Sunset Hotel');
    // One step back, then a jump to the start.
    await tapOn(tester, find.text('North Goa').first);
    expect(openPlace(tester).name, 'North Goa');
    await tapOn(tester, find.text('Destinations'));
    expect(find.byType(PlaceScreen), findsNothing);
    expect(find.byType(ListingsScreen), findsOneWidget);
  });

  testWidgets('destinations are for India and abroad, and found by name', (
    tester,
  ) async {
    await open(tester);
    await tapOn(tester, find.text('Destinations'));
    final all = PlaceNode.of(sections.first);
    Iterable<PlaceNode> places() => tester
        .widgetList<PlaceTile>(find.byType(PlaceTile))
        .map((tile) => tile.place);
    for (final (label, isAbroad) in [
      ('India', false),
      ('International', true),
    ]) {
      await tapOn(tester, find.textContaining('$label ('));
      expect(
        places(),
        all.where((place) => place.destination.isInternational == isAbroad),
      );
    }
    await tester.ensureVisible(find.textContaining('All ('));
    await tapOn(tester, find.textContaining('All ('));
    expect(places(), all);

    // A place of level 3 opens at once. Its parents still open from there.
    await tester.enterText(find.byType(TextField), 'baga');
    await settle(tester);
    expect(find.text('in North Goa, Goa'), findsOneWidget);
    await tapOn(tester, tile('Baga'));
    await tapOn(tester, find.text('Goa').first);
    expect(openPlace(tester).name, 'Goa');
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await settle(tester);
    expect(find.byType(PlaceScreen), findsNothing);
  });

  testWidgets('homestays abroad say that there are none yet', (tester) async {
    await open(tester);
    await tapOn(tester, find.widgetWithText(ServiceTab, 'Homestay'));
    await tapOn(tester, find.text('Destinations'));
    await tapOn(tester, find.text('International (0)'));
    expect(find.text('No places here yet'), findsOneWidget);
  });

  test('categories go three levels deep, each inside the one above', () {
    for (final section in sections) {
      var deepest = 0;
      void check(BrowseCategory category, int level) {
        deepest = max(deepest, level);
        final names = category.children.map((child) => child.name);
        expect(names.toSet().length, names.length, reason: category.name);
        // Level 1 and 2 always lead on.
        expect(
          category.children.isEmpty,
          level == 3,
          reason: '${section.category.name} ${category.name}',
        );
        for (final child in category.children) {
          expect(child.items, isNotEmpty, reason: child.name);
          expect(category.items, containsAll(child.items), reason: child.name);
          check(child, level + 1);
        }
      }

      for (final category in section.categories) {
        check(category, 1);
      }
      expect(deepest, 3);
    }
  });

  testWidgets('categories open level by level, and lead back', (tester) async {
    await open(tester);
    await tapOn(tester, find.text('Categories'));
    final adventure = sections.first.categories.firstWhere(
      (category) => category.name == 'Adventure',
    );
    Finder inGrid(String name) =>
        find.descendant(of: find.byType(BrowseGrid), matching: find.text(name));
    // Only the first is open.
    expect(inGrid('Honeymoon'), findsOneWidget);
    expect(inGrid('Trekking'), findsNothing);
    await tapOn(tester, find.widgetWithText(BrowseBanner, 'Adventure'));
    BrowseCategory page() =>
        tester.widget<CategoryScreen>(find.byType(CategoryScreen)).category;

    var parent = adventure;
    for (final (level, name) in ['Trekking', 'Weekend Treks'].indexed) {
      if (level > 0) {
        // Closed at first on every page, and can be closed again.
        final title = find.textContaining('Sub-categories (');
        expect(inGrid(name), findsNothing);
        await tapOn(tester, title);
        expect(inGrid(name), findsOneWidget);
        await tapOn(tester, title);
        expect(inGrid(name), findsNothing);
        await tapOn(tester, title);
      }
      await tapOn(tester, inGrid(name));
      parent = parent.children.firstWhere((child) => child.name == name);
      expect(page(), parent);
    }
    expect(find.textContaining('Sub-categories ('), findsNothing);
    expect(shown(tester), parent.items);
    // Level 1 was skipped on the way, and still opens.
    await tapOn(tester, find.text('Adventure'));
    expect(page(), adventure);
    await tapOn(tester, find.text('Categories'));
    expect(find.byType(CategoryScreen), findsNothing);

    // Still open, and above what is on the screen now.
    expect(inGrid('Family'), findsOneWidget);
    final holidays = find.widgetWithText(BrowseBanner, 'Holidays');
    await Scrollable.ensureVisible(tester.element(holidays), alignment: 0.5);
    await tester.pump();
    await tester.tap(holidays);
    await settle(tester);
    expect(inGrid('Family'), findsNothing);
  });
}
