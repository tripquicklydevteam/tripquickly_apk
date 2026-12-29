import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/destinations/screens/destination_detail_screen.dart';
import 'package:tripquickly/features/destinations/screens/destination_listing_screen.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/shared/widgets/facility_icons.dart';
import 'package:tripquickly/features/hotels/screens/stay_collection_screen.dart';
import 'package:tripquickly/features/packages/data/package_categories.dart';
import 'package:tripquickly/features/packages/screens/package_list_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/catalog.dart';

/// A category of packages, hotels or homestays, or a sub-category inside one.
class BrowseCategory {
  const BrowseCategory(
    this.name,
    this.icon,
    this.items, {
    this.children = const [],
    this.showsIcon = false,
  });

  final String name;
  final IconData icon;
  final List<Listing> items;
  final List<BrowseCategory> children;

  /// Whether [icon] says more than a photo, as for a swimming pool.
  final bool showsIcon;

  List<Listing> itemsIn(Destination place) => [
    for (final item in items)
      if (item.destination == place.name) item,
  ];
}

/// Everything the Category tab shows for one thing to book.
class BrowseSection {
  BrowseSection._(this.category, this.categories, {this.type})
    : places = [
        for (final place in Catalog.destinations)
          if (_all(category, type).any((i) => i.destination == place.name))
            place,
      ];

  /// Group and Personal Package, hotels and homestays.
  static BrowseSection of(TravelCategory category, PackageType type) =>
      category == TravelCategory.packages
      ? _packages[type]!
      : _stays[category]!;

  final TravelCategory category;

  /// For packages only.
  final PackageType? type;
  final List<BrowseCategory> categories;

  /// Only those with something to book.
  final List<Destination> places;

  List<Listing> itemsIn(Destination place) => [
    for (final item in _all(category, type))
      if (item.destination == place.name) item,
  ];

  /// Such as "3 hotels".
  String count(int number) => plural(number, switch (category) {
    TravelCategory.packages => 'package',
    TravelCategory.hotels => 'hotel',
    _ => 'stay',
  });

  /// Such as "Hotels".
  String get pluralName => switch (category) {
    TravelCategory.packages => 'Packages',
    TravelCategory.hotels => 'Hotels',
    _ => 'Homestays',
  };

  /// What is in [chosen], and in [place] when given.
  Widget listScreen(BrowseCategory chosen, [Destination? place]) {
    final items = place == null ? chosen.items : chosen.itemsIn(place);
    final name = place == null ? chosen.name : '${place.name} ${chosen.name}';
    return category == TravelCategory.packages
        ? PackageListScreen(
            category: PackageCategory(name, test: items.contains),
          )
        : StayCollectionScreen(
            title: '$name $pluralName',
            stays: items.cast<Stay>(),
          );
  }

  Widget placeScreen(Destination place) => type == null
      ? DestinationListingScreen(category: category, place: place)
      : DestinationDetailScreen(destination: place, type: type);
}

Iterable<Listing> _all(TravelCategory category, PackageType? type) =>
    switch (category) {
      TravelCategory.packages => Catalog.packagesOf(type!),
      TravelCategory.hotels => Catalog.staysOf(ListingKind.hotel),
      _ => Catalog.staysOf(ListingKind.homestay),
    };

/// A photo for each of [groups], not used twice while there is another.
List<String> photosFor(Iterable<List<Listing>> groups) {
  final used = <String>{};
  return [
    for (final items in groups)
      () {
        final photos = [
          for (final item in items)
            if (!_bathrooms.any(item.image.endsWith)) item.image,
        ];
        final photo = photos.firstWhere(
          (photo) => !used.contains(photo),
          orElse: () => photos.firstOrNull ?? items.first.image,
        );
        used.add(photo);
        return photo;
      }(),
  ];
}

/// Main photos that show a bathroom.
const _bathrooms = {'green_mountain.jpg', 'iceland.jpg', 'tourist_palace.jpg'};

final _packages = {
  for (final type in PackageType.values)
    type: BrowseSection._(
      TravelCategory.packages,
      packageCategoriesOf(type).map(_fromPackages).toList(),
      type: type,
    ),
};

BrowseCategory _fromPackages(PackageCategory category) => BrowseCategory(
  category.name,
  category.icon,
  category.packages,
  children: category.children.map(_fromPackages).toList(),
);

typedef _Test = bool Function(Stay stay);

_Group _place(String name) => _Group(name, Icons.place_rounded, _in({name}));

const _beaches = {'Goa', 'Bali'};
const _cities = {'Dubai', 'Singapore'};

/// By what is around, and by destination inside those. What is not in the
/// category above is left out later.
final _around = [
  _Group(
    'Beach',
    Icons.beach_access_rounded,
    _in(_beaches),
    _beaches.map(_place).toList(),
  ),
  _Group(
    'Hill Station',
    Icons.terrain_rounded,
    _in(_hills),
    _hills.map(_place).toList(),
  ),
  _Group(
    'City',
    Icons.location_city_rounded,
    _in(_cities),
    _cities.map(_place).toList(),
  ),
];

/// The same without the destinations, for level 3.
final _settings = [
  for (final group in _around) _Group(group.name, group.icon, group.test),
];

/// By price, and by destination inside those.
List<_Group> _comfort(Set<String> places) => [
  for (final (name, from, to) in const [
    ('Budget Stays', 0, 3500),
    ('Mid-range Stays', 3500, 7000),
    ('Premium Stays', 7000, 1 << 30),
  ])
    _price(name, from, to, places.map(_place).toList()),
];

/// Category, sub-category and type, three levels deep.
///
/// TODO(backend): replace with the hotel categories of the API. Which stay is
/// in which category is only a guess from its details until then.
final _stays = {
  TravelCategory.hotels: BrowseSection._(
    TravelCategory.hotels,
    _build(Catalog.staysOf(ListingKind.hotel), [
      _Group('Star Rating', Icons.star_rounded, null, [
        for (final stars in [5, 4, 3, 2])
          _Group(
            '$stars Star',
            Icons.star_rounded,
            (stay) => stay.stars == stars,
            _settings,
          ),
      ]),
      _Group(
        'Luxury',
        Icons.workspace_premium_rounded,
        (stay) => stay.price >= 9000,
        _around,
      ),
      _Group('Budget', Icons.savings_rounded, null, [
        _price('Under ₹3,000', 0, 3000, _settings),
        _price('₹3,000 to ₹5,000', 3000, 5001, _settings),
      ]),
      _Group(
        'Beach',
        Icons.beach_access_rounded,
        _in(_beaches),
        _comfort(_beaches),
      ),
      _Group(
        'Hill Station',
        Icons.terrain_rounded,
        _in(_hills),
        _comfort(_hills),
      ),
      _Group(
        'City',
        Icons.location_city_rounded,
        _in(_cities),
        _comfort(_cities),
      ),
      _Group(
        'Resorts',
        Icons.holiday_village_rounded,
        _named(['Resort']),
        _around,
      ),
      _Group(
        'Heritage',
        Icons.account_balance_rounded,
        _named(['Heritage']),
        _around,
      ),
      _Group(
        'Top Rated',
        Icons.thumb_up_rounded,
        (stay) => (stay.rating ?? 0) >= 4.5,
        _around,
      ),
      _facilities,
    ]),
  ),
  TravelCategory.homestays: BrowseSection._(
    TravelCategory.homestays,
    _build(Catalog.staysOf(ListingKind.homestay), [
      _Group('Villas', Icons.villa_rounded, _named(['Villa']), _around),
      _Group(
        'Cabins & Cottages',
        Icons.cabin_rounded,
        _named(['Cabin', 'Cottage']),
        _around,
      ),
      _Group(
        'Family Homes',
        Icons.family_restroom_rounded,
        _named(['Home', 'House', 'Bungalow']),
        _around,
      ),
      _Group('Budget', Icons.savings_rounded, null, [
        _price('Under ₹2,500', 0, 2500, _settings),
        _price('₹2,500 to ₹4,000', 2500, 4001, _settings),
      ]),
      _Group(
        'Luxury',
        Icons.workspace_premium_rounded,
        (stay) => stay.price >= 8000,
        _around,
      ),
      _Group(
        'Beach',
        Icons.beach_access_rounded,
        _in({'Goa'}),
        _comfort({'Goa'}),
      ),
      _Group(
        'Hill Station',
        Icons.terrain_rounded,
        _in(_hills),
        _comfort(_hills),
      ),
      _Group(
        'Lake & River',
        Icons.water_rounded,
        _named(['Lake', 'River']),
        _around,
      ),
      _facilities,
    ]),
  ),
};

const _hills = {'Kashmir', 'Darjeeling', 'Sikkim', 'Himachal'};

final _facilities = _Group('Facilities', Icons.room_service_rounded, null, [
  for (final name in [
    'Swimming Pool',
    'Restaurant',
    'Room Service',
    'Parking',
    'Wi-Fi',
    'Lift',
    'Spa',
  ])
    _Group(
      name,
      facilityIcon(name),
      (stay) => stay.amenities.any(
        (item) => item.toLowerCase().contains(name.toLowerCase()),
      ),
      _settings,
      true,
    ),
]);

/// A category before it is filled. Has what is in its [children] when [test]
/// is null.
class _Group {
  const _Group(
    this.name,
    this.icon,
    this.test, [
    this.children = const [],
    this.showsIcon = false,
  ]);

  final String name;
  final IconData icon;
  final _Test? test;
  final List<_Group> children;
  final bool showsIcon;

  bool contains(Stay stay) =>
      test?.call(stay) ?? children.any((child) => child.contains(stay));
}

_Test _in(Set<String> places) =>
    (stay) => places.contains(stay.destination);

_Test _named(List<String> words) =>
    (stay) => words.any(stay.title.contains);

_Group _price(String name, int from, int to, List<_Group> children) => _Group(
  name,
  Icons.savings_rounded,
  (stay) => stay.price >= from && stay.price < to,
  children,
);

/// [groups] with what each has of [all]. Leaves out the empty ones.
List<BrowseCategory> _build(Iterable<Stay> all, List<_Group> groups) => [
  for (final group in groups)
    if (all.where(group.contains).toList() case final items
        when items.isNotEmpty)
      BrowseCategory(
        group.name,
        group.icon,
        items,
        children: _build(items, group.children),
        showsIcon: group.showsIcon,
      ),
];
