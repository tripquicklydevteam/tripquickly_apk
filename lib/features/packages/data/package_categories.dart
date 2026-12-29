import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/catalog.dart';

typedef _Test = bool Function(TourPackage package);

/// A package category, or a sub-category inside one. A category also has
/// everything its sub-categories have.
class PackageCategory {
  const PackageCategory(
    this.name, {
    this.icon = Icons.luggage_rounded,
    this.test,
    this.children = const [],
  });

  final String name;
  final IconData icon;

  /// Whether a package belongs here. Null when [children] decide.
  final bool Function(TourPackage package)? test;
  final List<PackageCategory> children;

  bool contains(TourPackage package) =>
      test?.call(package) ?? children.any((child) => child.contains(package));

  /// The most popular first.
  List<TourPackage> get packages => Catalog.packages.where(contains).toList();
}

/// Packages with every one of these themes.
_Test _themes(PackageTheme first, [PackageTheme? second]) =>
    (package) =>
        package.themes.contains(first) &&
        (second == null || package.themes.contains(second));

_Test _in(Set<String> destinations, [Set<String> ids = const {}]) =>
    (package) =>
        destinations.contains(package.destination) || ids.contains(package.id);

_Test _price(int from, int to) =>
    (package) => package.price >= from && package.price < to;

_Test _ids(Set<String> ids) =>
    (package) => ids.contains(package.id);

bool _isAbroad(TourPackage package) =>
    package.themes.contains(PackageTheme.international);

/// One for each of [destinations]. What is not in the category above is left
/// out later.
List<PackageCategory> _places(List<String> destinations) => [
  for (final name in destinations)
    PackageCategory(name, icon: Icons.place_rounded, test: _in({name})),
];

final _goaOrIslands = [
  ..._places(['Goa', 'Andaman']),
  PackageCategory(
    'Beaches Abroad',
    icon: Icons.public_rounded,
    test: _isAbroad,
  ),
];

final _hillPlaces = _places([
  'Kashmir',
  'Himachal',
  'Darjeeling',
  'Sikkim',
  'Ladakh',
]);

final _beachOrHills = [
  PackageCategory('Beaches', test: _themes(PackageTheme.beach)),
  PackageCategory('Mountains', test: _themes(PackageTheme.hill)),
  PackageCategory('Cities Abroad', test: _isAbroad),
];

final _lengths = [
  PackageCategory('Short Trips', test: (package) => package.nights <= 4),
  PackageCategory('Long Holidays', test: (package) => package.nights > 4),
];

/// Category, sub-category and type, three levels deep. The first two of
/// Holidays, International, Adventure, Pilgrimage and Wildlife are the
/// backend's Package Category tree. The rest is the app's.
///
/// TODO(backend): replace with /store/packages/meta. Which package is in which
/// category is only a guess from its details until then.
final _tree = [
  PackageCategory(
    'Holidays',
    icon: Icons.beach_access_rounded,
    children: [
      PackageCategory(
        'Honeymoon',
        test: _themes(PackageTheme.honeymoon),
        children: _beachOrHills,
      ),
      PackageCategory(
        'Family',
        test: (package) =>
            package.themes.contains(PackageTheme.group) ||
            package.id == 'singapore-family',
        children: _lengths,
      ),
      PackageCategory(
        'Beach',
        test: _themes(PackageTheme.beach),
        children: _goaOrIslands,
      ),
      PackageCategory(
        'Hill Station',
        test: _themes(PackageTheme.hill),
        children: _hillPlaces,
      ),
    ],
  ),
  PackageCategory(
    'International',
    icon: Icons.public_rounded,
    children: [
      PackageCategory(
        'South-East Asia',
        test: _in({'Singapore', 'Bali', 'Malaysia'}),
        children: _places(['Singapore', 'Bali', 'Malaysia']),
      ),
      PackageCategory('Middle East', test: _in({'Dubai'}), children: _lengths),
      PackageCategory(
        'Island Getaways',
        test: _in({'Bali'}, {'malaysia-langkawi'}),
        children: [
          ..._places(['Bali']),
          PackageCategory('Langkawi', test: _ids({'malaysia-langkawi'})),
        ],
      ),
    ],
  ),
  PackageCategory(
    'Adventure',
    icon: Icons.terrain_rounded,
    children: [
      PackageCategory(
        'Trekking',
        test: _ids({'hampta-trek', 'triund-trek', 'sandakphu-trek'}),
        children: [
          PackageCategory('Weekend Treks', test: (item) => item.nights <= 3),
          PackageCategory('Long Treks', test: (item) => item.nights > 3),
        ],
      ),
      PackageCategory(
        'Water Sports',
        test: _ids({'andaman-scuba', 'goa-water-sports'}),
        children: [
          PackageCategory('Scuba Diving', test: _ids({'andaman-scuba'})),
          PackageCategory('Beach Sports', test: _ids({'goa-water-sports'})),
        ],
      ),
      PackageCategory(
        'Road Trips',
        test: _themes(PackageTheme.offbeat),
        children: _hillPlaces,
      ),
    ],
  ),
  PackageCategory(
    'Honeymoon',
    icon: Icons.favorite_rounded,
    test: _themes(PackageTheme.honeymoon),
    children: [
      PackageCategory(
        'Beach',
        test: _themes(PackageTheme.beach),
        children: _goaOrIslands,
      ),
      PackageCategory(
        'Hill Station',
        test: _themes(PackageTheme.hill),
        children: _hillPlaces,
      ),
      PackageCategory(
        'International',
        test: _isAbroad,
        children: _places(['Dubai', 'Bali']),
      ),
    ],
  ),
  PackageCategory(
    'Weekend',
    icon: Icons.weekend_rounded,
    // Up to three nights.
    test: (package) => package.nights <= 3,
    children: [
      PackageCategory(
        'India',
        test: (package) => !_isAbroad(package),
        children: _beachOrHills,
      ),
      PackageCategory(
        'International',
        test: _isAbroad,
        children: _places(['Malaysia']),
      ),
    ],
  ),
  PackageCategory(
    'Budget',
    icon: Icons.savings_rounded,
    children: [
      PackageCategory(
        'Under ₹15,000',
        test: _price(0, 15000),
        children: _beachOrHills,
      ),
      PackageCategory(
        '₹15,000 to ₹25,000',
        test: _price(15000, 25001),
        children: _beachOrHills,
      ),
    ],
  ),
  PackageCategory(
    'Nature',
    icon: Icons.forest_rounded,
    children: [
      PackageCategory(
        'Forest',
        test: _themes(PackageTheme.forest),
        children: _hillPlaces,
      ),
      PackageCategory(
        'Desert',
        test: _themes(PackageTheme.desert),
        children: _places(['Ladakh', 'Dubai']),
      ),
    ],
  ),
  PackageCategory(
    'Premium',
    icon: Icons.workspace_premium_rounded,
    test: (package) => package.isPremium,
    children: [
      PackageCategory(
        'Beach',
        test: _themes(PackageTheme.beach),
        children: _goaOrIslands,
      ),
      PackageCategory(
        'Hill Station',
        test: _themes(PackageTheme.hill),
        children: _hillPlaces,
      ),
    ],
  ),
  PackageCategory(
    'Pilgrimage',
    icon: Icons.temple_hindu_rounded,
    test: _themes(PackageTheme.spiritual),
    children: [
      const PackageCategory('Char Dham'),
      const PackageCategory('Jyotirlinga'),
      PackageCategory(
        'Vaishno Devi',
        test: _ids({'vaishno-devi', 'vaishno-devi-helicopter'}),
        children: [
          PackageCategory('Yatra on Foot', test: _ids({'vaishno-devi'})),
          PackageCategory(
            'By Helicopter',
            test: _ids({'vaishno-devi-helicopter'}),
          ),
        ],
      ),
      PackageCategory(
        'Monasteries',
        test: _ids({'ladakh-monasteries', 'sikkim-monasteries'}),
        children: _places(['Ladakh', 'Sikkim']),
      ),
    ],
  ),
  PackageCategory(
    'Ladies Special',
    icon: Icons.woman_rounded,
    test: _themes(PackageTheme.ladies),
    children: [
      PackageCategory(
        'Beach',
        test: _themes(PackageTheme.beach),
        children: _goaOrIslands,
      ),
      PackageCategory(
        'Hill Station',
        test: _themes(PackageTheme.hill),
        children: _hillPlaces,
      ),
    ],
  ),
  PackageCategory(
    'Wildlife',
    icon: Icons.pets_rounded,
    children: [
      PackageCategory(
        'National Parks',
        test: _ids({'kashmir-wildlife', 'sikkim-wildlife', 'sandakphu-trek'}),
        children: _hillPlaces,
      ),
      PackageCategory(
        'Marine Life',
        test: _ids({'andaman-scuba'}),
        children: _places(['Andaman']),
      ),
    ],
  ),
];

/// The categories of one [PackageType], with only its packages in them, or of
/// all packages. Leaves out those with nothing to book, so that no tab is empty.
List<PackageCategory> packageCategoriesOf(PackageType? type) => _byType[type]!;

final _byType = {
  for (final type in [null, ...PackageType.values])
    type: _only((item) => type == null || item.type == type, _tree),
};

/// [all], with only what passes [isIn] in them and in those inside them.
List<PackageCategory> _only(_Test isIn, List<PackageCategory> all) {
  final found = <PackageCategory>[];
  for (final category in all) {
    bool test(TourPackage item) => isIn(item) && category.contains(item);
    if (Catalog.packages.any(test)) {
      found.add(
        PackageCategory(
          category.name,
          icon: category.icon,
          test: test,
          children: _only(test, category.children),
        ),
      );
    }
  }
  return found;
}
