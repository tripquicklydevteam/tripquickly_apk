import 'package:tripquickly/features/categories/data/browse_section.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/catalog.dart';

/// A destination (level 1), an area in it (level 2), or a place in that area
/// (level 3), with what one section has there.
class PlaceNode {
  PlaceNode._(
    this.section,
    this.name,
    this.destination,
    this.parents,
    this.items,
    this.stays,
    this.image,
  );

  final BrowseSection section;
  final String name;

  /// The level 1 this belongs to.
  final Destination destination;

  /// From level 1 down. Empty for a destination.
  final List<PlaceNode> parents;

  /// The packages, hotels or homestays of the section.
  final List<Listing> items;

  /// For packages: every place to stay here.
  final List<Stay> stays;
  final String image;

  /// Only those with something to book.
  late final List<PlaceNode> children;

  int get level => parents.length + 1;

  /// Such as "North Goa, Goa".
  String get within => parents.reversed.map((place) => place.name).join(', ');

  /// How much there is, for its card.
  List<String> get lines {
    final prices = items.map((item) => item.price).toList()..sort();
    return [
      section.count(items.length),
      if (section.category != TravelCategory.packages)
        'From ${prices.first.rupees}'
      else if (stays.isNotEmpty)
        plural(stays.length, 'stay'),
    ];
  }

  /// This place and all below it.
  Iterable<PlaceNode> get all sync* {
    yield this;
    for (final child in children) {
      yield* child.all;
    }
  }

  static final _trees = <BrowseSection, List<PlaceNode>>{};

  /// The destinations of [section], with their areas and places.
  static List<PlaceNode> of(BrowseSection section) => _trees[section] ??= [
    for (final place in section.places)
      _build(
        section,
        _Place(place.name, const [], _areas[place.name] ?? const []),
        place,
        const [],
        section.itemsIn(place),
        [
          if (section.category == TravelCategory.packages)
            for (final stay in Catalog.stays)
              if (stay.destination == place.name) stay,
        ],
        place.image,
      ),
  ];

  static PlaceNode _build(
    BrowseSection section,
    _Place place,
    Destination destination,
    List<PlaceNode> parents,
    List<Listing> items,
    List<Stay> stays,
    String image,
  ) {
    final node = PlaceNode._(
      section,
      place.name,
      destination,
      parents,
      items,
      stays,
      image,
    );
    final used = <String>{};
    node.children = [
      for (final child in place.children)
        if (items.where(child.has).toList() case final found
            when found.isNotEmpty)
          _build(
            section,
            child,
            destination,
            [...parents, node],
            found,
            stays.where(child.has).toList(),
            _photo(found, used),
          ),
    ];
    return node;
  }

  /// A photo of what is there, not used twice while there is another.
  static String _photo(List<Listing> items, Set<String> used) {
    final photos = [
      for (final item in items)
        // The other photos of a stay are of its rooms.
        if (item is TourPackage)
          ...item.images
        else
          ...photosFor([
            [item],
          ]),
    ];
    final photo = photos.firstWhere(
      (photo) => !used.contains(photo),
      orElse: () => photos.first,
    );
    used.add(photo);
    return photo;
  }
}

/// An area or place before it is filled.
class _Place {
  const _Place(this.name, [this.words = const [], this.children = const []]);

  final String name;

  /// What a listing calls it, when that is not [name].
  final List<String> words;
  final List<_Place> children;

  bool has(Listing item) {
    final texts = switch (item) {
      TourPackage() => [
        for (final stop in item.route) stop.place,
        ...item.highlights,
        for (final day in item.itinerary) ...day.sights,
      ],
      Stay() => [item.area],
    };
    final names = words.isEmpty ? [name] : words;
    return texts.any((text) => names.any(text.contains)) ||
        children.any((child) => child.has(item));
  }
}

/// TODO(backend): use the location tree of the API. Which listing is where is
/// read from its route, sights or address until then.
const _areas = {
  'Goa': [
    _Place('North Goa', [], [
      _Place('Baga'),
      _Place('Calangute'),
      _Place('Candolim'),
      _Place('Anjuna'),
      _Place('Panaji'),
      _Place('Assagao'),
      _Place('Aguada Fort'),
    ]),
    _Place('South Goa', [], [
      _Place('Palolem'),
      _Place('Colva'),
      _Place('Benaulim'),
      _Place('Cavelossim'),
      _Place('Agonda'),
      _Place('Butterfly Beach'),
      _Place('Cabo de Rama'),
    ]),
  ],
  'Kashmir': [
    _Place('Srinagar', [], [
      _Place('Dal Lake'),
      _Place('Boulevard Road'),
      _Place('Mughal Gardens', ['Mughal gardens']),
      _Place('Pampore'),
      _Place('Dachigam National Park'),
    ]),
    _Place('Katra', [], [_Place('Vaishno Devi Temple')]),
    _Place('Gulmarg', [], [
      _Place('Gulmarg Gondola', ['Gondola']),
    ]),
    _Place('Pahalgam', [], [_Place('Betaab Valley')]),
    _Place('Sonmarg', [], [_Place('Thajiwas Glacier')]),
  ],
  'Andaman': [
    _Place('Port Blair', [], [_Place('Cellular Jail'), _Place('Chidiya Tapu')]),
    _Place(
      'Havelock Island',
      ['Havelock'],
      [_Place('Radhanagar Beach'), _Place('Elephant Beach')],
    ),
    _Place('Neil Island', [], [_Place('Natural Bridge')]),
  ],
  'Darjeeling': [
    _Place(
      'Darjeeling Town',
      ['Darjeeling'],
      [
        _Place('Tiger Hill'),
        _Place('Batasia Loop'),
        _Place('Peace Pagoda'),
        _Place('Mall Road'),
        _Place('Lebong Road'),
        _Place('Sukhia Pokhri'),
        _Place('Lepchajagat'),
      ],
    ),
    _Place('Mirik', [], [_Place('Mirik Lake')]),
    _Place('Kalimpong', [], [_Place('Deolo Hill')]),
    _Place('Sandakphu', [], [_Place('Singalila National Park')]),
  ],
  'Himachal': [
    _Place('Shimla', [], [_Place('Mashobra')]),
    _Place('Manali', [], [
      _Place('Old Manali'),
      _Place('Solang Valley'),
      _Place('Rohtang Pass'),
      _Place('Hampta Pass'),
    ]),
    _Place('McLeod Ganj', [], [_Place('Triund')]),
    _Place(
      'Spiti Valley',
      ['Kaja'],
      [
        _Place('Key Monastery', ['Key and Tabo']),
        _Place('Hikkim'),
        _Place('Langza'),
        _Place('Kunzum Pass'),
      ],
    ),
    _Place('Kinnaur', [], [
      _Place('Sangla'),
      _Place('Kalpa'),
      _Place('Chitkul'),
    ]),
    _Place('Sarahan', [], [_Place('Bhimakali Temple')]),
    _Place('Tirthan Valley', [], [_Place('Jibhi')]),
  ],
  'Sikkim': [
    _Place('Gangtok', [], [
      _Place('Tsomgo Lake'),
      _Place('Rumtek'),
      _Place('MG Marg'),
    ]),
    _Place('Lachung', [], [_Place('Yumthang Valley')]),
    _Place('Lachen', [], [_Place('Gurudongmar Lake')]),
    _Place('Pelling', [], [_Place('Pemayangtse Monastery')]),
    _Place('Yuksom', [], [_Place('Khangchendzonga National Park')]),
  ],
  'Ladakh': [
    _Place('Leh', [], [
      _Place('Shanti Stupa'),
      _Place('Magnetic Hill'),
      _Place('Khardung La'),
      _Place('Hemis Monastery'),
      _Place('Thiksey Monastery'),
    ]),
    _Place('Nubra Valley', ['Nubra']),
    _Place('Pangong Lake', ['Pangong']),
  ],
  'Dubai': [
    _Place(
      'Dubai City',
      ['Dubai'],
      [
        _Place('Burj Khalifa'),
        _Place('Palm Jumeirah'),
        _Place('Dubai Mall'),
        _Place('Dubai Marina'),
        _Place('Deira'),
        _Place('Bur Dubai'),
      ],
    ),
    _Place('Abu Dhabi', [], [
      _Place('Sheikh Zayed Mosque', ['Sheikh Zayed']),
    ]),
  ],
  'Singapore': [
    _Place('Marina Bay', [], [
      _Place('Gardens by the Bay'),
      _Place('Merlion Park'),
    ]),
    _Place('Sentosa Island'),
    _Place('Night Safari'),
    _Place('Orchard Road'),
    _Place('Little India'),
  ],
  'Bali': [
    _Place('Seminyak'),
    _Place('Ubud', [], [
      _Place('Rice Terraces', ['rice terraces']),
    ]),
    _Place('Kuta'),
    _Place('Nusa Dua'),
    _Place('Nusa Penida'),
    _Place('Uluwatu Temple'),
    _Place('Tanah Lot'),
  ],
  'Malaysia': [
    _Place('Kuala Lumpur', [], [
      _Place('Petronas Towers', ['Petronas']),
      _Place('Batu Caves'),
      _Place('Genting Highlands'),
    ]),
    _Place('Langkawi', [], [_Place('Langkawi Sky Bridge')]),
  ],
};
