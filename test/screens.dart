import 'package:tripquickly/features/bookings/widgets/trip_card.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/features/categories/screens/category_screen.dart';
import 'package:tripquickly/features/categories/data/browse_section.dart';
import 'package:tripquickly/features/destinations/screens/place_screen.dart';
import 'package:tripquickly/features/destinations/data/place_tree.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/listings/screens/listings_screen.dart';
import 'package:tripquickly/features/listings/widgets/view_switch.dart';
import 'package:tripquickly/features/search/screens/search_page.dart';
import 'package:tripquickly/features/categories/screens/category_tab.dart';
import 'package:tripquickly/features/bookings/data/booking_draft.dart';
import 'package:tripquickly/features/bookings/screens/booking_confirmed_screen.dart';
import 'package:tripquickly/features/bookings/screens/booking_detail_screen.dart';
import 'package:tripquickly/features/bookings/screens/cancel_booking_screen.dart';
import 'package:tripquickly/features/bookings/screens/guests_screen.dart';
import 'package:tripquickly/features/bookings/screens/invoice_screen.dart';
import 'package:tripquickly/features/bookings/screens/review_booking_screen.dart';
import 'package:tripquickly/features/bookings/screens/trip_details_screen.dart';
import 'package:tripquickly/features/bookings/screens/trips_tab.dart';
import 'package:tripquickly/features/destinations/screens/destination_detail_screen.dart';
import 'package:tripquickly/features/destinations/screens/destination_list_screen.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/destinations/screens/destination_listing_screen.dart';
import 'package:tripquickly/features/explore/screens/explore_tab.dart';
import 'package:tripquickly/features/explore/screens/search_screen.dart';
import 'package:tripquickly/features/search/data/search_query.dart';
import 'package:tripquickly/features/search/screens/search_results_screen.dart';
import 'package:tripquickly/features/search/widgets/search_panel.dart';
import 'package:tripquickly/features/home/home_screen.dart';
import 'package:tripquickly/features/hotels/screens/stay_collection_screen.dart';
import 'package:tripquickly/features/hotels/screens/hotel_reviews_screen.dart';
import 'package:tripquickly/features/hotels/screens/stay_detail_screen.dart';
import 'package:tripquickly/features/notifications/screens/notifications_screen.dart';
import 'package:tripquickly/features/offers/screens/offers_screen.dart';
import 'package:tripquickly/features/offers/screens/refer_screen.dart';
import 'package:tripquickly/features/packages/data/package_categories.dart';
import 'package:tripquickly/features/packages/screens/package_detail_screen.dart';
import 'package:tripquickly/features/packages/screens/package_list_screen.dart';
import 'package:tripquickly/features/payments/screens/payment_screen.dart';
import 'package:tripquickly/features/profile/screens/account_tab.dart';
import 'package:tripquickly/features/profile/screens/edit_profile_screen.dart';
import 'package:tripquickly/features/profile/screens/wallet_screen.dart';
import 'package:tripquickly/features/reviews/screens/listing_reviews_screen.dart';
import 'package:tripquickly/features/reviews/screens/my_reviews_screen.dart';
import 'package:tripquickly/features/reviews/screens/write_review_screen.dart';
import 'package:tripquickly/features/settings/screens/info_screens.dart';
import 'package:tripquickly/features/settings/screens/settings_screen.dart';
import 'package:tripquickly/features/support/screens/enquiry_screen.dart';
import 'package:tripquickly/features/support/screens/support_screen.dart';
import 'package:tripquickly/features/travelers/screens/traveller_form_screen.dart';
import 'package:tripquickly/features/travelers/screens/traveller_list_screen.dart';
import 'package:tripquickly/features/wishlist/screens/wishlist_screen.dart';
import 'package:tripquickly/features/visa/data/visa_catalog.dart';
import 'package:tripquickly/features/visa/visa_kind_screen.dart';
import 'package:tripquickly/features/visa/visa_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/account.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/services/catalog.dart';

const _guests = [
  Traveller(id: 'a', name: 'Asha Roy', age: 34, gender: 'Female'),
  Traveller(id: 'b', name: 'Ravi Roy', age: 36, gender: 'Male'),
];

/// Fills the session, and returns every screen behind the login by name.
Map<String, Widget> sampleScreens() {
  session.signIn(phone: '9876543210', name: 'Asha Roy', referral: 'ABCD1234');
  _guests.forEach(session.saveTraveller);
  final spiti = Catalog.byId('spiti-valley') as TourPackage;
  final inn = Catalog.byId('calangute-bay-inn') as Stay;
  final heritage = Catalog.byId('dal-lake-heritage-stay') as Stay;
  final homestay = Catalog.byId('homestay-curio') as Stay;
  final start = DateTime.now().dateOnly.addDays(75);

  BookingDraft trip() => BookingDraft(spiti)
    ..start = start
    ..travellers = _guests;
  final stayDraft = BookingDraft(inn, room: inn.rooms.first)
    ..start = start
    ..stayNights = 3
    ..travellers = [_guests.first];

  session
    ..toggleWish(spiti)
    ..toggleWish(inn);
  final booking = session.book(trip(), paid: 12995);
  final onHold = session.book(stayDraft, paid: 0);
  final cancelled = session.book(trip(), paid: 12995);
  session.cancel(cancelled);
  final done = session.bookingById('TQP-SAMPLE');

  return {
    'home': const HomeScreen(),
    'visa': const VisaScreen(),
    for (final category in TravelCategory.values)
      'places_${category.name}': category.destinationsScreen,
    for (final category in TravelCategory.values)
      'in_place_${category.name}': DestinationListingScreen(
        category: category,
        place: category.places.first,
      ),
    'explore': const ExploreTab(),
    'visa_kind': const VisaKindScreen(VisaKind.tourist),
    'search': const SearchScreen(),
    for (final category in TravelCategory.values)
      'search_sheet_${category.name}': Scaffold(
        backgroundColor: Colors.black54,
        body: Align(
          alignment: Alignment.bottomCenter,
          child: Material(
            child: SearchPanel(
              SearchQuery.start(category),
              showsSections: category == TravelCategory.packages,
            ),
          ),
        ),
      ),
    'search_results': SearchResultsScreen(
      SearchQuery.start(TravelCategory.packages),
    ),
    'search_results_stay': SearchResultsScreen(
      SearchQuery.start(TravelCategory.homestays),
    ),
    'packages': const ListingsScreen(),
    'search_page': const SearchPage(),
    for (final view in [ListingsView.destinations, ListingsView.categories])
      for (final category in [
        TravelCategory.packages,
        TravelCategory.hotels,
        TravelCategory.homestays,
      ])
        'all_${view.name}_${category.name}': ListingsScreen(
          category: category,
          view: view,
        ),
    'packages_category': PackageListScreen(
      category: packageCategoriesOf(PackageType.personal).last,
    ),
    'packages_empty': const PackageListScreen(theme: PackageTheme.spiritual),
    'package': PackageDetailScreen(package: spiti),
    for (final (section, category) in [
      ('packages', TravelCategory.packages),
      ('homestays', TravelCategory.homestays),
    ])
      for (final place in PlaceNode.of(
        BrowseSection.of(category, PackageType.personal),
      ).first.all.take(3))
        'place_${section}_${place.level}': PlaceScreen(place),
    for (final category in [TravelCategory.packages, TravelCategory.hotels])
      if (BrowseSection.of(category, PackageType.group) case final section)
        if (section.categories.first case final top)
          'category_${category.name}': CategoryScreen(section, [
            top,
            top.children.first,
          ]),
    'hotels': const ListingsScreen(category: TravelCategory.hotels),
    'hotel': StayDetailScreen(stay: inn),
    'hotel_reviews': HotelReviewsScreen(
      stay: heritage,
      details: heritage.details!,
    ),
    'hotel_details': StayDetailScreen(stay: heritage),
    'homestays': const ListingsScreen(category: TravelCategory.homestays),
    'stay_collection': StayCollectionScreen(title: 'Hotels', stays: [inn]),
    'homestay': StayDetailScreen(stay: homestay),
    'destinations': const DestinationListScreen(),
    'destination': DestinationDetailScreen(
      destination: Catalog.destinations.first,
    ),
    'destination_abroad': DestinationDetailScreen(
      destination: Catalog.destinations.last,
    ),
    'book_trip': TripDetailsScreen(draft: trip()),
    'book_stay': TripDetailsScreen(draft: stayDraft),
    'book_guests': GuestsScreen(draft: trip()),
    'book_review': ReviewBookingScreen(draft: trip()),
    'book_review_stay': ReviewBookingScreen(draft: stayDraft),
    'payment': PaymentScreen(
      isBookingStep: true,
      options: const [
        PaymentOption(label: 'Pay in parts', note: 'Then more.', amount: 12995),
        PaymentOption(label: 'Pay in full', note: 'All done.', amount: 51980),
      ],
      onPaid: (_, _) {},
    ),
    'confirmed': BookingConfirmedScreen(bookingId: booking.id),
    'confirmed_hold': BookingConfirmedScreen(bookingId: onHold.id),
    'trips': TripsTab(onExplore: () {}),
    'trip_card': AppPage(
      title: 'Card',
      children: [TripCard(session.bookingById('TQP-SAMPLE-1'))],
    ),
    'trip': BookingDetailScreen(bookingId: booking.id),
    'invoice': InvoiceScreen.full(booking),
    'trip_stay': BookingDetailScreen(bookingId: 'TQH-SAMPLE-1'),
    'trip_done': BookingDetailScreen(bookingId: done.id),
    'trip_cancelled': BookingDetailScreen(bookingId: cancelled.id),
    'cancel': CancelBookingScreen(booking: booking),
    'categories': const CategoryTab(),
    'wishlist': const WishlistScreen(),
    'notifications': const NotificationsScreen(),
    'account': const AccountTab(),
    'profile': const EditProfileScreen(),
    'wallet': const WalletScreen(),
    'travellers': const TravellerListScreen(),
    'traveller_form': const TravellerFormScreen(),
    'reviews': ListingReviewsScreen(listing: inn),
    'my_reviews': const MyReviewsScreen(),
    'write_review': WriteReviewScreen(booking: done),
    'offers': const OffersScreen(),
    'refer': const ReferScreen(),
    'support': const SupportScreen(),
    'enquiry': const EnquiryScreen(destination: 'Bali'),
    'settings': const SettingsScreen(),
    'about': const AboutScreen(),
    'policies': const PolicyScreen(),
  };
}
