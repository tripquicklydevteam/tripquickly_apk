import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_theme.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/explore/screens/search_screen.dart';
import 'package:tripquickly/features/categories/widgets/section_tabs.dart';
import 'package:tripquickly/features/explore/widgets/search_box.dart';
import 'package:tripquickly/features/home/home_screen.dart';
import 'package:tripquickly/features/home/widgets/best_selling.dart';
import 'package:tripquickly/features/home/widgets/package_type_tabs.dart';
import 'package:tripquickly/features/home/widgets/service_tabs.dart';
import 'package:tripquickly/features/hotels/screens/stay_detail_screen.dart';
import 'package:tripquickly/features/packages/screens/package_detail_screen.dart';
import 'package:tripquickly/features/search/data/search_query.dart';
import 'package:tripquickly/features/search/screens/search_page.dart';
import 'package:tripquickly/features/search/widgets/search_fields.dart';
import 'package:tripquickly/features/search/widgets/search_panel.dart';
import 'package:tripquickly/features/support/screens/enquiry_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/gradient_button.dart';
import 'package:tripquickly/shared/widgets/listing_page.dart';
import 'package:tripquickly/shared/widgets/listing_tickets.dart';

void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, TravelCategory? category) async {
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => openSearch(context, category: category),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  Finder field(String label) => find.widgetWithText(SearchField, label);

  Future<void> search(WidgetTester tester, [String label = 'Search']) =>
      tap(tester, find.widgetWithText(GradientButton, label));

  List<Listing> shown(WidgetTester tester) => [
    ...tester.widget<ListingTickets>(find.byType(ListingTickets)).listings,
  ];

  testWidgets('Group and Personal Package find their own', (tester) async {
    await open(tester, TravelCategory.packages);
    for (final (i, type) in PackageType.values.indexed) {
      if (i > 0) {
        await tap(tester, find.text('Change'));
        await tap(tester, find.text(type.label));
      }
      await search(tester);
      expect(
        shown(tester),
        Catalog.packagesOf(type)
            .where((package) => package.destination == 'Goa'),
        reason: type.label,
      );
    }
  });

  testWidgets('only the open section of Home is searched', (tester) async {
    session.signIn(phone: '9876543210', name: 'Asha Roy');
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
    );
    final sheet = find.byType(SearchPanel);
    Finder inSheet(Finder finder) =>
        find.descendant(of: sheet, matching: finder);
    Future<void> openSheet() => tap(tester, find.byType(SearchBox));

    await tap(tester, find.text('Personal Package'));
    await openSheet();
    expect(
      tester
          .widget<PackageTypeTabs>(inSheet(find.byType(PackageTypeTabs)))
          .selected,
      PackageType.personal,
    );
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await settle(tester);

    await tap(
      tester,
      find.descendant(
        of: find.byType(ServiceTabs),
        matching: find.text('Hotel'),
      ),
    );
    await openSheet();
    expect(inSheet(find.byType(PackageTypeTabs)), findsNothing);
    expect(inSheet(find.byType(SectionTabs)), findsNothing);
    await search(tester);
    expect(
      shown(tester).every((item) => item.kind == ListingKind.hotel),
      isTrue,
    );
  });

  testWidgets('with no open section, the sheet has tabs for them', (
    tester,
  ) async {
    await open(tester, null);
    await tap(tester, find.widgetWithText(Tab, 'Homestay'));
    await search(tester);
    expect(
      shown(tester).every((item) => item.kind == ListingKind.homestay),
      isTrue,
    );
  });

  testWidgets('the dates, guests and rooms go on to the booking', (
    tester,
  ) async {
    await open(tester, TravelCategory.hotels);
    await tap(tester, field('City or Location'));
    await tester.enterText(find.byType(TextField), 'kash');
    await settle(tester);
    await tap(tester, find.widgetWithText(ListTile, 'Kashmir'));
    await tap(tester, field('Guest'));
    await tap(tester, find.byTooltip('More adults'));
    await tap(tester, find.text('Done'));
    expect(find.text('3 Guests'), findsOneWidget);
    expect(find.text('2 Rooms'), findsOneWidget);
    await search(tester);
    expect(
      shown(tester),
      Catalog.staysOf(ListingKind.hotel)
          .where((stay) => stay.destination == 'Kashmir'),
    );
    await tap(tester, find.text('View Rooms').first);
    expect(find.byType(StayDetailScreen), findsOneWidget);
    final draft = tester.widget<ListingPage>(find.byType(ListingPage)).draft;
    expect(draft.start, DateTime.now().dateOnly.addDays(7));
    expect((draft.nights, draft.adults, draft.rooms), (2, 3, 2));
  });

  testWidgets('check-out moves with check-in', (tester) async {
    await open(tester, TravelCategory.homestays);
    await tap(tester, field('Check-in Date'));
    final day = DateTime.now().dateOnly.addDays(7);
    // The picker opens on the chosen day; keep it.
    await tap(tester, find.text('OK'));
    expect(find.text(day.short), findsOneWidget);
    expect(find.text(day.addDays(2).short), findsOneWidget);
  });

  testWidgets('an enquiry starts with what was filled in', (tester) async {
    await open(tester, TravelCategory.visa);
    await tap(tester, field('Starting City'));
    await tap(tester, find.widgetWithText(ListTile, 'Mumbai'));
    await search(tester, 'Continue');
    final form = tester.widget<EnquiryScreen>(find.byType(EnquiryScreen));
    expect(
      (form.from, form.destination),
      ('Mumbai', TravelCategory.visa.places.first.name),
    );
    expect(find.text('Mumbai'), findsOneWidget);
  });

  testWidgets('searching by name is still there', (tester) async {
    await open(tester, TravelCategory.packages);
    await tap(tester, find.text('Search by name instead'));
    expect(find.byType(SearchScreen), findsOneWidget);
    expect(find.byType(SearchPanel), findsNothing);
  });

  test('a place is only kept where it has something to find', () {
    SearchQuery to(String place) => SearchQuery.start(
      TravelCategory.packages,
      type: PackageType.personal,
    ).to(place);
    final bali = to('Bali');
    expect(bali.show(type: PackageType.personal).place, 'Bali');
    expect(bali.show(type: PackageType.group).place, isNull);
    expect(to('Ladakh').show(category: TravelCategory.hotels).place, isNull);
  });

  testWidgets('best selling shows its own tickets, which open', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (section, accepts) in <(BestSelling, bool Function(Listing))>[
      for (final type in PackageType.values)
        (
          BestSelling.packages(type),
          (item) => item is TourPackage && item.type == type,
        ),
      (
        const BestSelling.stays(TravelCategory.hotels),
        (item) => item.kind == ListingKind.hotel,
      ),
      (
        const BestSelling.stays(TravelCategory.homestays),
        (item) => item.kind == ListingKind.homestay,
      ),
    ]) {
      expect(section.listings, hasLength(4));
      expect(section.listings.every(accepts), isTrue);
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: AppTheme.light,
          home: Scaffold(body: SingleChildScrollView(child: section)),
        ),
      );
      final isPackage = section.category == TravelCategory.packages;
      await tap(tester, find.text(isPackage ? 'View Trip' : 'View Rooms').last);
      expect(
        find.byType(isPackage ? PackageDetailScreen : StayDetailScreen),
        findsOneWidget,
      );
    }
  });

  testWidgets('the search page stays open behind its results', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const SearchPage()),
    );
    await tap(tester, find.widgetWithText(Tab, 'Hotel'));
    await tap(tester, find.widgetWithText(ChoiceChip, 'Kashmir'));
    await search(tester);
    expect(
      shown(tester),
      Catalog.staysOf(ListingKind.hotel)
          .where((stay) => stay.destination == 'Kashmir'),
    );
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await settle(tester);
    expect(find.byType(SearchPage), findsOneWidget);
    expect(find.widgetWithText(SearchField, 'Kashmir'), findsOneWidget);
  });
}
