import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/constants/lottie_assets.dart';
import 'package:tripquickly/features/homestays/data/homestay_places.dart';
import 'package:tripquickly/features/hotels/data/hotel_places.dart';
import 'package:tripquickly/features/listings/screens/listings_screen.dart';
import 'package:tripquickly/features/listings/widgets/view_switch.dart';
import 'package:tripquickly/features/packages/data/package_places.dart';
import 'package:tripquickly/features/visa/data/visa_catalog.dart';
import 'package:tripquickly/features/visa/visa_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/catalog.dart';

/// The four things to book. Each has destinations and listings of its own.
enum TravelCategory {
  packages(
    title: 'Packages',
    tagline: 'Tours with stay, food and travel',
    icon: Icons.beach_access_rounded,
    illustration: LottieAssets.iconHoliday,
  ),
  hotels(
    title: 'Hotels',
    tagline: 'Rooms for every budget',
    icon: Icons.apartment_rounded,
    illustration: LottieAssets.iconHotel,
  ),
  homestays(
    title: 'Homestays & Villas',
    tagline: 'Local homes and private villas',
    icon: Icons.cottage_rounded,
    illustration: LottieAssets.iconHomestay,
  ),
  visa(
    title: 'Visa',
    tagline: 'Help with your visa papers',
    icon: Icons.airplane_ticket_rounded,
    illustration: LottieAssets.iconVisa,
  );

  const TravelCategory({
    required this.title,
    required this.tagline,
    required this.icon,
    required this.illustration,
  });

  final String title;
  final String tagline;
  final IconData icon;
  final String illustration;

  /// As on the tabs.
  String get shortName => switch (this) {
    packages => 'Package',
    hotels => 'Hotel',
    homestays => 'Homestay',
    visa => 'Visa',
  };

  List<Destination> get places => switch (this) {
    packages => packagePlaces,
    hotels => hotelPlaces,
    homestays => homestayPlaces,
    visa => [for (final country in visaCountries) country.place],
  };

  /// What can be booked in [place]. Empty for visas, which are by enquiry.
  List<Listing> listingsIn(Destination place) {
    final Iterable<Listing> all = switch (this) {
      packages => Catalog.packages,
      hotels => Catalog.staysOf(ListingKind.hotel),
      homestays => Catalog.staysOf(ListingKind.homestay),
      visa => const [],
    };
    return [
      for (final item in all)
        if (item.destination == place.name) item,
    ];
  }

  /// What there is in [place], and the lowest price.
  (String, String) offerIn(Destination place) {
    if (this == visa) {
      final country = visaCountry(place);
      return (country.visaType, 'From ${country.lowestPrice.rupees}');
    }
    final items = listingsIn(place);
    final prices = items.map((item) => item.price).toList()..sort();
    final (word, unit) = switch (this) {
      packages => ('package', ''),
      hotels => ('hotel', ' / night'),
      _ => ('stay', ' / night'),
    };
    return (
      plural(items.length, word),
      prices.isEmpty ? 'Ask for a quote' : 'From ${prices.first.rupees}$unit',
    );
  }

  /// Where to choose a destination.
  Widget get destinationsScreen => switch (this) {
    visa => const VisaScreen(),
    _ => ListingsScreen(category: this, view: ListingsView.destinations),
  };

  /// Everything in the category, for all destinations.
  Widget get allScreen => switch (this) {
    visa => const VisaScreen(),
    _ => ListingsScreen(category: this),
  };
}
