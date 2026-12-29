import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/destinations/screens/destination_detail_screen.dart';
import 'package:tripquickly/features/destinations/screens/destination_listing_screen.dart';
import 'package:tripquickly/features/home/widgets/holiday_packages.dart';
import 'package:tripquickly/features/hotels/screens/stay_collection_screen.dart';
import 'package:tripquickly/features/packages/data/package_categories.dart';
import 'package:tripquickly/features/packages/screens/package_list_screen.dart';
import 'package:tripquickly/features/visa/data/visa_catalog.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/catalog.dart';

const _samples = 'assets/images/samples';

/// A card in Where 2 Go.
sealed class FeedItem {
  const FeedItem(this.image);

  final String image;
}

/// A destination, with a line about it on the photo.
class PlaceItem extends FeedItem {
  PlaceItem(this.category, this.place, {this.type}) : super(place.image);

  final TravelCategory category;
  final Destination place;

  /// Shows only the packages of this type.
  final PackageType? type;
}

/// A package, hotel or homestay.
class ListingItem extends FeedItem {
  ListingItem(this.listing, [String? image]) : super(image ?? listing.image);

  final Listing listing;
}

/// Help with one visa.
class VisaItem extends FeedItem {
  const VisaItem(this.country, this.service, super.image);

  final VisaCountry country;
  final VisaService service;
}

/// Several things with something in common, on a page of their own.
class CollectionItem extends FeedItem {
  const CollectionItem({
    required this.intro,
    required this.title,
    required this.count,
    required String image,
    required this.screen,
  }) : super(image);

  final String intro;
  final String title;

  /// Such as "8 packages".
  final String count;
  final Widget screen;
}

/// What Where 2 Go shows for a category, and for packages of one [type]. No
/// photo comes twice.
List<FeedItem> whereToGo(TravelCategory category, [PackageType? type]) =>
    type == null ? _feeds[category]! : _packageFeeds[type]!;

final _packageFeeds = {
  PackageType.group: _mix(
    'CPLPLPCLPLPLCPLL',
    TravelCategory.packages,
    mixedByPlace(Catalog.packagesOf(PackageType.group)).map(ListingItem.new),
    [
      _packages(
        ['Holidays', 'Beach'],
        'Sun, sand and new friends',
        'Group Trips to the Beach',
        'andaman_beach',
        type: PackageType.group,
      ),
      _packages(
        ['Holidays', 'Hill Station'],
        'Up in the cool air',
        'Hill Tours with a Group',
        'spiti_valley',
        type: PackageType.group,
      ),
      _packages(
        ['Budget'],
        'Share the trip, spend less',
        'Group Tours on a Budget',
        'stay_meadow',
        type: PackageType.group,
      ),
    ],
    type: PackageType.group,
  ),
  PackageType.personal: _mix(
    'CPLPLPCPLPLPCPLP',
    TravelCategory.packages,
    mixedByPlace(Catalog.packagesOf(PackageType.personal)).map(ListingItem.new),
    [
      _packages(
        ['Honeymoon'],
        'For just the two of you',
        'Honeymoon Trips to Remember',
        'andaman_beach',
        type: PackageType.personal,
      ),
      _packages(
        ['Adventure'],
        'High passes and quiet valleys',
        'Road Trips in the Mountains',
        'spiti_valley',
        type: PackageType.personal,
      ),
      _packages(
        ['Weekend'],
        'Three nights or less',
        'Quick Weekend Breaks',
        'goa_huts',
        type: PackageType.personal,
      ),
    ],
    type: PackageType.personal,
  ),
};

final _feeds = {
  TravelCategory.hotels: _mix(
    'CPLLPLCPLPLLCPLP',
    TravelCategory.hotels,
    mixedByPlace(Catalog.staysOf(ListingKind.hotel)).map(ListingItem.new),
    [
      _stays(
        ListingKind.hotel,
        'Swim before breakfast',
        'Hotels with a Pool',
        'stay_pool_2',
        _hasPool,
      ),
      _stays(
        ListingKind.hotel,
        'A little more comfort',
        'Five-Star Hotels',
        'stay_lobby_3',
        (stay) => stay.stars == 5,
      ),
      _stays(
        ListingKind.hotel,
        'Good rooms, small prices',
        'Hotels under ₹3,000',
        'stay_room_1',
        (stay) => stay.price < 3000,
      ),
    ],
  ),
  TravelCategory.homestays: _mix(
    'CPLLPLCPLLPLCLPL',
    TravelCategory.homestays,
    mixedByPlace(
          Catalog.staysOf(ListingKind.homestay),
          // Their first photo is of the bathroom.
        )
        .where(
          (stay) => !const {
            'Green Mountain',
            'Iceland',
            'Tourist Palace',
          }.contains(stay.title),
        )
        .map(ListingItem.new),
    [
      _stays(
        ListingKind.homestay,
        'The whole house is yours',
        'Villas with a Pool',
        'stay_pool_1',
        _hasPool,
      ),
      _stays(
        ListingKind.homestay,
        'Wake up to the mountains',
        'Homes in the Hills',
        'himachal',
        (stay) => const {
          'Himachal',
          'Darjeeling',
          'Sikkim',
        }.contains(stay.destination),
      ),
      _stays(
        ListingKind.homestay,
        'Simple, clean and friendly',
        'Homestays under ₹2,500',
        'stay_room_2',
        (stay) => stay.price < 2500,
      ),
    ],
  ),
  TravelCategory.visa: _mix(
    'CPLPLCPLP',
    TravelCategory.visa,
    const [
      ('Dubai', '$_samples/dubai_marina.jpg'),
      ('Singapore', '$_samples/singapore_night.jpg'),
      ('Bali', 'assets/images/places/bali.jpg'),
    ].map((entry) {
      final country = visaCountries.firstWhere(
        (country) => country.place.name == entry.$1,
      );
      return VisaItem(country, country.services.first, entry.$2);
    }),
    [
      _packages(
        ['International'],
        'Visa done, now the trip',
        'Holidays Outside India',
        'stay_pool_1',
      ),
      _stays(
        ListingKind.hotel,
        'You may need a booking for the visa',
        'Hotels Outside India',
        'stay_lobby_1',
        (stay) => Catalog.destinations.any(
          (place) => place.isInternational && place.name == stay.destination,
        ),
      ),
    ],
  ),
};

bool _hasPool(Stay stay) => stay.amenities.contains('Swimming Pool');

/// The packages in the category at [path], such as Holidays, then Beach.
CollectionItem _packages(
  List<String> path,
  String intro,
  String title,
  String image, {
  PackageType? type,
}) {
  PackageCategory find(List<PackageCategory> all, String name) =>
      all.firstWhere((item) => item.name == name);
  var chosen = find(packageCategoriesOf(type), path.first);
  for (final name in path.skip(1)) {
    chosen = find(chosen.children, name);
  }
  return CollectionItem(
    intro: intro,
    title: title,
    count: plural(chosen.packages.length, 'package'),
    image: '$_samples/$image.jpg',
    screen: PackageListScreen(category: chosen),
  );
}

CollectionItem _stays(
  ListingKind kind,
  String intro,
  String title,
  String image,
  bool Function(Stay stay) test,
) {
  final stays = Catalog.staysOf(kind).where(test).toList();
  return CollectionItem(
    intro: intro,
    title: title,
    count: plural(stays.length, kind == ListingKind.hotel ? 'hotel' : 'stay'),
    image: '$_samples/$image.jpg',
    screen: StayCollectionScreen(title: title, stays: stays),
  );
}

/// Puts cards in the order of [pattern]: C for a collection, P for a place and
/// L for something to book. When its photo is taken, a package shows another of
/// its own, and anything else is left out.
List<FeedItem> _mix(
  String pattern,
  TravelCategory category,
  Iterable<FeedItem> listings,
  List<CollectionItem> collections, {
  PackageType? type,
}) {
  final places = [
    for (final place in category.places)
      if (type == null ||
          Catalog.packagesOf(type).any((p) => p.destination == place.name))
        PlaceItem(category, place, type: type),
  ];
  final photos = {for (final item in places) item.image};
  photos.addAll(collections.map((item) => item.image));
  // Main photos first, so that they are not taken as another's second one.
  final free = [
    for (final item in listings)
      if (photos.add(item.image)) item,
  ];
  final shown = {
    for (final item in free)
      if (item is ListingItem) item.listing,
  };
  for (final item in listings) {
    if (item case ListingItem(listing: final TourPackage package)
        when !shown.contains(package)) {
      for (final image in package.images) {
        // The theme photos are small, and not of the place itself.
        if (image.contains('/theme_') || !photos.add(image)) continue;
        free.add(ListingItem(package, image));
        break;
      }
    }
  }
  final next = {
    'C': collections.iterator,
    'P': places.iterator,
    'L': free.iterator,
  };
  return [
    for (final kind in pattern.split(''))
      if (next[kind]!.moveNext()) next[kind]!.current,
  ];
}

/// The page an item opens.
Widget? screenOf(FeedItem item) => switch (item) {
  PlaceItem(:final place, :final type?) => DestinationDetailScreen(
    destination: place,
    type: type,
  ),
  PlaceItem(:final category, :final place) => DestinationListingScreen(
    category: category,
    place: place,
  ),
  VisaItem(:final country) => DestinationListingScreen(
    category: TravelCategory.visa,
    place: country.place,
  ),
  CollectionItem(:final screen) => screen,
  // Opened with openListing.
  ListingItem() => null,
};
