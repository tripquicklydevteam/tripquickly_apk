import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_theme.dart';
import 'package:tripquickly/features/categories/data/browse_section.dart';
import 'package:tripquickly/features/categories/screens/category_tab.dart';
import 'package:tripquickly/features/categories/widgets/browse_tiles.dart';
import 'package:tripquickly/features/categories/widgets/category_rail.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/destinations/screens/destination_detail_screen.dart';
import 'package:tripquickly/features/destinations/screens/destination_listing_screen.dart';
import 'package:tripquickly/features/hotels/screens/stay_collection_screen.dart';
import 'package:tripquickly/features/packages/screens/package_list_screen.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/listing_tickets.dart';

void main() {
  Future<void> open(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(320, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const CategoryTab()),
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

  Finder inRail(String name) =>
      find.descendant(of: find.byType(CategoryRail), matching: find.text(name));
  Finder inGrid(String name) =>
      find.descendant(of: find.byType(BrowseGrid), matching: find.text(name));

  /// The rows on the page that was just opened.
  List<Listing> listed(WidgetTester tester) => [
    ...tester
        .widget<ListingTickets>(find.byType(ListingTickets).first)
        .listings,
  ];

  test('no category or destination is empty', () {
    void check(List<BrowseCategory> categories) {
      for (final category in categories) {
        expect(category.items, isNotEmpty, reason: category.name);
        check(category.children);
      }
    }

    for (final type in PackageType.values) {
      for (final service in TravelCategory.values.take(3)) {
        final section = BrowseSection.of(service, type);
        check(section.categories);
        expect(section.places, isNotEmpty);
        for (final place in section.places) {
          expect(section.itemsIn(place), isNotEmpty, reason: place.name);
        }
      }
    }
  });

  testWidgets('a sub-category opens only its own packages', (tester) async {
    await open(tester);
    await tester.tap(find.text('Personal Package'));
    await settle(tester);
    await tap(tester, inRail('Honeymoon'));
    await tap(tester, inGrid('Beach'));
    expect(find.byType(PackageListScreen), findsOneWidget);
    for (final item in listed(tester).cast<TourPackage>()) {
      expect(item.type, PackageType.personal);
      expect(item.themes, contains(PackageTheme.beach));
      expect(item.themes, contains(PackageTheme.honeymoon));
    }
  });

  testWidgets('a destination inside a category opens both together', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Hotel'));
    await settle(tester);
    expect(find.text('Group Package'), findsNothing);
    await tap(tester, inRail('Luxury'));
    await tap(tester, inGrid('Goa'));
    expect(find.byType(StayCollectionScreen), findsOneWidget);
    expect(find.text('Goa Luxury Hotels'), findsOneWidget);
    for (final item in listed(tester)) {
      expect(item.destination, 'Goa');
      expect(item.price, greaterThanOrEqualTo(9000));
      expect(item.kind, ListingKind.hotel);
    }
  });

  testWidgets('the banner of a destination opens everything there', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, inRail('Goa'));
    await tap(tester, find.byType(BrowseBanner));
    expect(find.byType(DestinationDetailScreen), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await settle(tester);

    await tester.tap(find.text('Homestay'));
    await settle(tester);
    await tap(tester, inRail('Sikkim'));
    // A short page starts at the top, beside the list.
    expect(
      tester.getTopLeft(find.byType(BrowseBanner)).dy,
      tester.getTopLeft(find.byType(CategoryRail)).dy + 12,
    );
    await tap(tester, find.byType(BrowseBanner));
    expect(find.byType(DestinationListingScreen), findsOneWidget);
  });

  testWidgets('each section remembers its open item', (tester) async {
    await open(tester);
    await tap(tester, inRail('Budget'));
    await tester.tap(find.text('Homestay'));
    await settle(tester);
    expect(find.byType(BrowseCards), findsOneWidget);
    await tester.tap(find.text('Package'));
    await settle(tester);
    expect(
      tester.widget<BrowseBanner>(find.byType(BrowseBanner)).name,
      'Budget',
    );
  });
}
