import 'package:tripquickly/shared/models/account.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/sample_packages.dart';
import 'package:tripquickly/shared/models/hotel_details.dart';
import 'package:tripquickly/shared/services/sample_hotel_response.dart';
import 'package:tripquickly/shared/services/sample_stays.dart';

/// Sample catalogue, copied from the website's own demo pages.
///
/// TODO(backend): replace with /store/packages/list and /hotels/search. Every
/// price, rating and package here is sample data.
abstract final class Catalog {
  static const _place = 'assets/images/places';
  static const _hotel = 'assets/images/hotels';
  static const _sample = 'assets/images/samples';

  static const cities = [
    'Kolkata',
    'Siliguri',
    'Guwahati',
    'New Delhi',
    'Mumbai',
    'Bengaluru',
  ];

  static const themes = [
    (theme: PackageTheme.hill, image: '$_place/theme_hill.jpg'),
    (theme: PackageTheme.beach, image: '$_place/theme_beach.jpg'),
    (theme: PackageTheme.desert, image: '$_place/theme_desert.jpg'),
    (theme: PackageTheme.forest, image: '$_place/theme_forest.jpg'),
  ];

  static const destinations = [
    Destination(
      name: 'Goa',
      region: 'India',
      image: '$_sample/goa.jpg',
      about:
          'Beaches, dolphin trips and evening cruises in the north and '
          'south.',
    ),
    Destination(
      name: 'Kashmir',
      region: 'India',
      image: '$_place/kashmir.jpg',
      about:
          'Shikara rides in Srinagar, and the valleys of Gulmarg and '
          'Pahalgam.',
    ),
    Destination(
      name: 'Andaman',
      region: 'India',
      image: '$_sample/andaman.jpg',
      about:
          'Port Blair, Havelock and Neil Island, with clear water for '
          'diving.',
    ),
    Destination(
      name: 'Darjeeling',
      region: 'India',
      image: '$_place/mirik.jpg',
      about: 'Green hills and cool air in Darjeeling and nearby Mirik.',
    ),
    Destination(
      name: 'Himachal',
      region: 'India',
      image: '$_sample/himachal.jpg',
      about:
          'Spiti, Kinnaur, Shimla and Manali: high valleys, monasteries '
          'and mountain roads.',
    ),
    Destination(
      name: 'Sikkim',
      region: 'India',
      image: '$_sample/sikkim.jpg',
      about:
          'Gangtok, Lachung and Pelling, with Yumthang Valley and Tsomgo '
          'Lake.',
    ),
    Destination(
      name: 'Ladakh',
      region: 'India',
      image: '$_sample/ladakh.jpg',
      about: 'Leh, Nubra and Pangong Lake, across Khardung La.',
    ),
    Destination(
      name: 'Dubai',
      region: 'UAE',
      image: '$_sample/dubai.jpg',
      about: 'Desert safaris, skyline views and world-class shopping.',
      isInternational: true,
    ),
    Destination(
      name: 'Singapore',
      region: 'Singapore',
      image: '$_sample/singapore.jpg',
      about: 'Gardens by the Bay, Sentosa Island and street-food trails.',
      isInternational: true,
    ),
    Destination(
      name: 'Bali',
      region: 'Indonesia',
      image: '$_sample/bali.jpg',
      about: 'Cliffs, beaches and island scenery.',
      isInternational: true,
    ),
    Destination(
      name: 'Malaysia',
      region: 'Malaysia',
      image: '$_place/malaysia.jpg',
      about: 'City lights and tall skylines.',
      isInternational: true,
    ),
  ];

  static const packages = [
    TourPackage(
      id: 'goa-beach-holiday',
      title: 'Goa Beach Holiday',
      destination: 'Goa',
      images: ['$_sample/goa.jpg', '$_place/theme_beach.jpg'],
      price: 25990,
      oldPrice: 28589,
      nights: 7,
      route: [(place: 'South Goa', nights: 4), (place: 'North Goa', nights: 3)],
      includes: ['AC Hotel', 'Train Tickets', 'Food', 'Car'],
      highlights: ['DJ cruise party', 'Dolphin show', 'Baga Beach'],
      themes: {PackageTheme.beach, PackageTheme.honeymoon},
      isPremium: true,
    ),
    TourPackage(
      id: 'spiti-valley',
      title: 'Spiti Valley',
      destination: 'Himachal',
      images: ['$_sample/spiti_valley.jpg', '$_place/spiti.jpg'],
      price: 25990,
      oldPrice: 28589,
      nights: 11,
      route: [
        (place: 'Shimla', nights: 2),
        (place: 'Sarahan', nights: 1),
        (place: 'Sangla', nights: 2),
        (place: 'Kalpa', nights: 1),
        (place: 'Kaja', nights: 2),
      ],
      includes: ['Hotel', 'Train Tickets', 'Food', 'Car'],
      highlights: [
        'Heritage toy train from Shimla to Kalka',
        'Key and Tabo monasteries',
        "World's highest post office at Hikkim",
        'Fossil hunting at Langza',
        'Kunzum Pass',
      ],
      themes: {PackageTheme.hill, PackageTheme.offbeat, PackageTheme.group},
      itinerary: [
        DayPlan(
          'Kolkata to Bikaner',
          'Pick up from Howrah station and board the train.',
        ),
        DayPlan('On the train', 'The train journey continues.'),
        DayPlan(
          'Bikaner to Shimla by road',
          'Our representative meets you on arrival and drives you to Shimla. '
              'Dinner and overnight at the hotel.',
        ),
        DayPlan(
          'Shimla to Sarahan',
          'Drive to Sarahan, with a stop at Rampur Market. Overnight at the '
              'hotel.',
          sights: ['Rampur Market'],
        ),
        DayPlan(
          'Sarahan to Sangla',
          'Visit the Bhimakali Temple, then drive along the Baspa river to '
              'Sangla. The evening is free.',
          sights: ['Bhimakali Temple'],
        ),
        DayPlan(
          'Chitkul excursion',
          'Day trip to Chitkul, the last inhabited village near the '
              'Indo-Tibet border.',
          sights: ['Chitkul Village', 'Baspa River'],
        ),
        DayPlan(
          'Sangla to Kalpa',
          'Drive to Kalpa, facing the Kinner Kailash range. Visit Roghi '
              'village in the afternoon.',
          sights: ['Roghi Village'],
        ),
        DayPlan(
          'Kalpa to Kaja',
          'An early drive to Kaja, stopping at Nako Lake and the '
              '1,000-year-old Tabo Monastery.',
          sights: ['Nako Lake', 'Tabo Monastery'],
        ),
        DayPlan(
          'Kaja sightseeing',
          'Key Monastery, Kibber, the Langza Buddha statue and Hikkim.',
          sights: ['Key Monastery', 'Kibber', 'Langza', 'Hikkim'],
        ),
        DayPlan(
          'Kaja to Shimla',
          'The long drive back over Kunzum Pass. The evening is free for a '
              'walk on Mall Road.',
          sights: ['Kunzum Pass', 'Mall Road'],
        ),
        DayPlan(
          'Shimla to Kalka by toy train',
          'Ride the heritage toy train, then board the train to Kolkata.',
        ),
        DayPlan('Arrive in Kolkata', 'Reach Howrah station. The tour ends.'),
      ],
    ),
    TourPackage(
      id: 'kashmir-paradise',
      title: 'Kashmir - Paradise on Earth',
      destination: 'Kashmir',
      images: ['$_place/kashmir.jpg', '$_place/theme_hill.jpg'],
      price: 29699,
      oldPrice: 32999,
      nights: 6,
      route: [
        (place: 'Srinagar', nights: 3),
        (place: 'Gulmarg', nights: 1),
        (place: 'Pahalgam', nights: 2),
      ],
      includes: ['Houseboat', 'Hotel', 'Food', 'Car'],
      highlights: ['Shikara ride', 'Gondola ride', 'Betaab Valley'],
      themes: {PackageTheme.hill, PackageTheme.honeymoon},
      isPremium: true,
    ),
    TourPackage(
      id: 'andaman-escape',
      title: 'Andaman Island Escape',
      destination: 'Andaman',
      images: ['$_sample/andaman.jpg', '$_place/theme_beach.jpg'],
      price: 13700,
      oldPrice: 13700,
      nights: 6,
      route: [
        (place: 'Port Blair', nights: 3),
        (place: 'Havelock', nights: 2),
        (place: 'Neil Island', nights: 1),
      ],
      includes: ['Hotel', 'Food', 'Car'],
      highlights: ['Havelock Island', 'Neil Island'],
      themes: {PackageTheme.beach, PackageTheme.group},
    ),
    TourPackage(
      id: 'ladakh',
      title: 'Ladakh Explorer',
      destination: 'Ladakh',
      images: ['$_sample/ladakh.jpg', '$_sample/ladakh_lake.jpg'],
      price: 35099,
      oldPrice: 38999,
      nights: 6,
      route: [
        (place: 'Leh', nights: 3),
        (place: 'Nubra', nights: 2),
        (place: 'Pangong', nights: 1),
      ],
      includes: ['Hotel', 'Flight', 'Food', 'Car'],
      highlights: ['Khardung La', 'Pangong Lake', 'Camel safari'],
      themes: {PackageTheme.hill, PackageTheme.desert, PackageTheme.offbeat},
      isPremium: true,
    ),
    TourPackage(
      id: 'manali',
      title: 'Shimla & Manali',
      destination: 'Himachal',
      images: ['$_sample/himachal.jpg', '$_place/theme_hill.jpg'],
      price: 21559,
      oldPrice: 24499,
      nights: 5,
      route: [(place: 'Shimla', nights: 2), (place: 'Manali', nights: 3)],
      includes: ['AC Hotel', 'Train Tickets', 'Food', 'Car'],
      highlights: ['Solang Valley', 'Rohtang Pass', 'Toy train'],
      themes: {PackageTheme.hill, PackageTheme.honeymoon, PackageTheme.group},
    ),
    TourPackage(
      id: 'kinnaur',
      title: 'Kinnaur Valley',
      destination: 'Himachal',
      images: ['$_place/spiti.jpg', '$_place/theme_hill.jpg'],
      price: 21159,
      oldPrice: 22999,
      nights: 5,
      route: [
        (place: 'Sarahan', nights: 1),
        (place: 'Sangla', nights: 2),
        (place: 'Kalpa', nights: 2),
      ],
      includes: ['Hotel', 'Food', 'Car'],
      highlights: ['Chitkul Village', 'Bhimakali Temple'],
      themes: {PackageTheme.hill, PackageTheme.offbeat},
    ),
    TourPackage(
      id: 'sikkim',
      title: 'Sikkim Highlights',
      destination: 'Sikkim',
      images: ['$_sample/sikkim.jpg', '$_place/theme_hill.jpg'],
      price: 23849,
      oldPrice: 26499,
      nights: 6,
      route: [
        (place: 'Gangtok', nights: 3),
        (place: 'Lachung', nights: 1),
        (place: 'Pelling', nights: 2),
      ],
      includes: ['Hotel', 'Train Tickets', 'Food', 'Car'],
      highlights: ['Yumthang Valley', 'Tsomgo Lake', 'Ropeway'],
      themes: {PackageTheme.hill, PackageTheme.forest, PackageTheme.group},
    ),
    TourPackage(
      id: 'darjeeling',
      title: 'Darjeeling & Mirik',
      destination: 'Darjeeling',
      images: ['$_place/mirik.jpg', '$_place/theme_forest.jpg'],
      price: 15299,
      oldPrice: 16999,
      nights: 4,
      route: [(place: 'Darjeeling', nights: 3), (place: 'Mirik', nights: 1)],
      includes: ['Hotel', 'Food', 'Car'],
      highlights: ['Tiger Hill', 'Toy train ride', 'Mirik Lake'],
      themes: {PackageTheme.hill, PackageTheme.forest, PackageTheme.budget},
    ),
    ...samplePackages,
  ];

  static const packageIncludes = [
    'Hotels or homestays on a twin-sharing basis',
    'Daily breakfast and dinner',
    'Transfers and sightseeing by private vehicle',
    'Driver allowance, tolls and parking',
  ];

  static const packageExcludes = [
    'Meals during train journeys',
    'Entry fees at monuments and monasteries',
    'Adventure activity charges',
    'Personal expenses such as laundry, calls and tips',
    'Travel insurance',
    'Anything not listed under Included',
  ];

  static const _pool = 'Swimming Pool';
  static const _wifi = 'Wi-Fi';
  static const _food = 'Restaurant';
  static const _service = 'Room Service';
  static const _parking = 'Parking';
  static const amenities = [_pool, _wifi, _food, _service, _parking, 'Lift'];

  static final List<Stay> stays = [
    ..._hotels,
    ...sampleHotels,
    stayFromJson(sampleHotelResponse, destination: 'Kashmir'),
    ..._homestays,
    ...sampleHomestays,
  ];

  static final _hotels = [
    _goaHotel(
      id: 'calangute-bay-inn',
      title: 'Calangute Bay Inn',
      area: 'Calangute, North Goa',
      photos: ['tpp', 'habak_resort_1', 'iceland', 'tourist_palace'],
      price: 3400,
      oldPrice: 4200,
      stars: 3,
      rating: 4.0,
      ratingCount: 1320,
      nearby: ['Calangute Beach 0.2 km', 'Baga Beach 1.5 km'],
      amenities: [_pool, _wifi, _food, _service, _parking],
      rooms: const [
        RoomType(
          name: 'Deluxe Room',
          price: 3400,
          oldPrice: 4200,
          facilities: ['Non-AC', 'King bed', 'Free Wi-Fi'],
        ),
        RoomType(
          name: 'Deluxe Room with Breakfast',
          price: 4200,
          oldPrice: 5100,
          facilities: ['AC', 'Breakfast', 'King bed', 'Pool view'],
        ),
        RoomType(
          name: 'Super Deluxe Room',
          price: 4900,
          oldPrice: 5900,
          facilities: ['AC', 'King bed', 'Pool view', 'Free Wi-Fi'],
        ),
        RoomType(
          name: 'Suite Room',
          price: 6800,
          oldPrice: 8200,
          facilities: ['AC', 'Breakfast', 'King and single bed', 'Pool view'],
        ),
      ],
    ),
    _goaHotel(
      id: 'sea-breeze',
      title: 'Sea Breeze Beach Resort',
      area: 'Candolim, North Goa',
      photos: ['curio', 'best_view', 'tpp', 'al_mehar'],
      price: 7450,
      oldPrice: 9800,
      stars: 5,
      rating: 4.6,
      ratingCount: 2140,
      nearby: ['Candolim Beach 0.3 km', 'Fort Aguada 3 km'],
      amenities: [_pool, _wifi, _food, _service, _parking],
    ),
    _goaHotel(
      id: 'royal-palms',
      title: 'Royal Palms Resort',
      area: 'Cavelossim, South Goa',
      photos: ['sangam_palace', 'green_mountain', 'iceland'],
      price: 9500,
      oldPrice: 12000,
      stars: 5,
      rating: 4.7,
      ratingCount: 3210,
      nearby: ['Cavelossim Beach 0.2 km', 'Mobor Beach 1.5 km'],
      amenities: [_pool, _wifi, _food, _service, _parking],
    ),
    _goaHotel(
      id: 'fort-view',
      title: 'Fort View Heritage',
      area: 'Panaji, North Goa',
      photos: ['al_mehar', 'habak_resort_1', 'habak_resort_2'],
      price: 5200,
      oldPrice: 6500,
      stars: 4,
      rating: 4.4,
      ratingCount: 980,
      nearby: ['Fontainhas 0.8 km', 'Miramar Beach 1 km'],
      amenities: [_wifi, _food, _service, _parking],
    ),
    _goaHotel(
      id: 'anjuna-cliff',
      title: 'Anjuna Cliff Resort',
      area: 'Anjuna, North Goa',
      photos: ['triden', 'al_mehar', 'ibni_gani'],
      price: 4600,
      oldPrice: 5800,
      stars: 4,
      rating: 4.3,
      ratingCount: 1050,
      nearby: ['Anjuna Beach 0.3 km', 'Anjuna Flea Market 1 km'],
      amenities: [_pool, _wifi, _food, _service],
    ),
    _goaHotel(
      id: 'palm-grove',
      title: 'Palm Grove Cottages',
      area: 'Benaulim, South Goa',
      photos: ['best_view', 'ibni_gani', 'triden'],
      price: 2850,
      oldPrice: 3600,
      stars: 3,
      rating: 4.2,
      ratingCount: 860,
      nearby: ['Benaulim Beach 0.5 km', 'Colva Beach 2 km'],
      amenities: [_wifi, _food, _parking],
    ),
    _goaHotel(
      id: 'colva-residency',
      title: 'Colva Residency',
      area: 'Colva, South Goa',
      photos: ['sangam_palace', 'habak_resort_1', 'habak_resort_3'],
      price: 2500,
      oldPrice: 3000,
      stars: 3,
      rating: 3.9,
      ratingCount: 720,
      nearby: ['Colva Beach 0.4 km', 'Margao 6 km'],
      amenities: [_wifi, _food, _service, _parking],
    ),
    _goaHotel(
      id: 'baga-sunset',
      title: 'Baga Sunset Hotel',
      area: 'Baga, North Goa',
      photos: ['ibni_gani', 'curio', 'best_view'],
      price: 1650,
      oldPrice: 2200,
      stars: 2,
      rating: 3.6,
      ratingCount: 540,
      nearby: ['Baga Beach 0.4 km', 'Calangute Market 2 km'],
      amenities: [_wifi, _parking],
    ),
  ];

  static final _homestays = [
    _homestay('curio', "Curio's", 'Srinagar', 2200, 2800),
    _homestay('best_view', 'Best View', 'Pahalgam', 2500, 3000),
    _homestay('tpp', 'New Tourist Palace', 'Pahalgam', 2400, 3000),
    _homestay('al_mehar', 'Al-Mehar', 'Srinagar', 3200, 3700),
    _homestay('triden', 'Triden', 'Srinagar', 2750, 3200),
    _homestay('green_mountain', 'Green Mountain', 'Pahalgam', 4900, 5400),
    _homestay('iceland', 'Iceland', 'Pahalgam', 3500, 4000),
    _homestay('tourist_palace', 'Tourist Palace', 'Pahalgam', 3500, 4000),
    _homestay('sangam_palace', 'Sangam Palace', 'Pahalgam', 2000, 2500),
    _homestay('ibni_gani', 'Ibni Gani', 'Srinagar', 2000, 2400, hasLift: true),
  ];

  static Stay _goaHotel({
    required String id,
    required String title,
    required String area,
    required List<String> photos,
    required int price,
    required int oldPrice,
    required int stars,
    required double rating,
    required int ratingCount,
    required List<String> nearby,
    required List<String> amenities,
    List<RoomType>? rooms,
  }) => Stay(
    id: id,
    title: title,
    destination: 'Goa',
    images: [for (final photo in photos) '$_hotel/$photo.jpg'],
    price: price,
    oldPrice: oldPrice,
    area: area,
    amenities: amenities,
    stars: stars,
    rating: rating,
    ratingCount: ratingCount,
    nearby: nearby,
    rooms:
        rooms ??
        [
          RoomType(
            name: 'Deluxe Room',
            price: price,
            oldPrice: oldPrice,
            facilities: const ['King bed', 'Free Wi-Fi'],
          ),
        ],
  );

  static Stay _homestay(
    String photo,
    String title,
    String town,
    int price,
    int oldPrice, {
    bool hasLift = false,
  }) => Stay(
    id: 'homestay-$photo',
    title: title,
    destination: 'Kashmir',
    images: ['$_hotel/$photo.jpg'],
    price: price,
    oldPrice: oldPrice,
    area: '$town, Kashmir',
    amenities: [_wifi, _food, if (hasLift) 'Lift'],
    isHomestay: true,
    rooms: [
      RoomType(
        name: 'AC Deluxe',
        price: price,
        oldPrice: oldPrice,
        facilities: const ['AC', 'For 2 adults'],
      ),
    ],
  );

  static final List<Listing> all = [...packages, ...stays];

  static Iterable<TourPackage> packagesOf(PackageType type) =>
      packages.where((package) => package.type == type);

  static Listing byId(String id) => all.firstWhere((item) => item.id == id);

  static Iterable<Stay> staysOf(ListingKind kind) =>
      stays.where((stay) => stay.kind == kind);

  static const coupons = [
    Coupon(
      code: 'DEMO500',
      title: 'Sample coupon: ₹500 off bookings above ₹10,000',
      amount: 500,
      minimum: 10000,
    ),
    Coupon(
      code: 'DEMO200',
      title: 'Sample coupon: ₹200 off bookings above ₹3,000',
      amount: 200,
      minimum: 3000,
    ),
  ];
}
