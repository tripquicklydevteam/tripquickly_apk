import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/hotel_details.dart';

enum ListingKind {
  package('Holiday Package'),
  hotel('Hotel'),
  homestay('Homestay & Villa');

  const ListingKind(this.label);

  final String label;
}

/// How much lower [price] is, in percent. 0 when it is not lower.
int discountOf(int price, int oldPrice) =>
    oldPrice <= price ? 0 : ((oldPrice - price) * 100 / oldPrice).round();

/// Anything that can be booked, reviewed or saved to the wishlist.
sealed class Listing {
  const Listing({
    required this.id,
    required this.title,
    required this.destination,
    required this.images,
    required this.price,
    required this.oldPrice,
  });

  final String id;
  final String title;
  final String destination;
  final List<String> images;

  /// Per person for packages, per room and night for stays.
  final int price;

  /// The price before the discount. Same as [price] when not on sale.
  final int oldPrice;

  ListingKind get kind;
  String get subtitle;
  String get priceUnit;

  String get image => images.first;

  int get discountPercent => discountOf(price, oldPrice);

  bool matches(String query) => '$title $destination $subtitle'
      .toLowerCase()
      .contains(query.trim().toLowerCase());
}

enum PackageTheme {
  budget('Budget Weekend'),
  international('International'),
  offbeat('Offbeat Destination'),
  ladies('Ladies Special'),
  spiritual('Spiritual'),
  honeymoon('Honeymoon'),
  group('Group Tour'),
  hill('Hill'),
  beach('Beach'),
  desert('Desert'),
  forest('Forest');

  const PackageTheme(this.label);

  final String label;
}

/// The two ways to travel, as on the website.
enum PackageType {
  group('Group Package'),
  personal('Personal Package');

  const PackageType(this.label);

  final String label;
}

/// A stop on a tour and the nights spent there.
typedef RouteStop = ({String place, int nights});

class DayPlan {
  const DayPlan(this.title, this.details, {this.sights = const []});

  final String title;
  final String details;
  final List<String> sights;
}

class TourPackage extends Listing {
  const TourPackage({
    required super.id,
    required super.title,
    required super.destination,
    required super.images,
    required super.price,
    required super.oldPrice,
    required this.nights,
    required this.route,
    required this.includes,
    required this.highlights,
    this.themes = const {},
    this.isPremium = false,
    this.itinerary = const [],
  });

  final int nights;
  final List<RouteStop> route;

  /// Short labels such as "AC Hotel" and "Food".
  final List<String> includes;
  final List<String> highlights;
  final Set<PackageTheme> themes;
  final bool isPremium;
  final List<DayPlan> itinerary;

  /// TODO(backend): use the package's own type, `group-package` or
  /// `personal-package`.
  PackageType get type => themes.contains(PackageTheme.group)
      ? PackageType.group
      : PackageType.personal;

  int get days => nights + 1;
  String get duration => '${nights}N / ${days}D';

  @override
  ListingKind get kind => ListingKind.package;

  @override
  String get subtitle =>
      route.map((stop) => '${stop.place} ${stop.nights}N').join(' • ');

  @override
  String get priceUnit => 'per person';
}

/// How a stay can be paid.
enum StayPayment { either, atHotel, online }

class RoomType {
  const RoomType({
    required this.name,
    required this.price,
    required this.oldPrice,
    required this.facilities,
    this.weekendPrice,
    this.weekendDays = const [],
    this.freeCancelDays = 1,
    this.lateCancelPercent = 100,
    this.payment = StayPayment.either,
    this.inventory,
  });

  static const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  final String name;
  final int price;
  final int oldPrice;
  final List<String> facilities;

  /// For the nights in [weekendDays], as numbered by [DateTime.weekday].
  final int? weekendPrice;
  final List<int> weekendDays;

  /// Free to cancel until this many days before check-in. Null when it never is.
  final int? freeCancelDays;
  final int lateCancelPercent;
  final StayPayment payment;

  /// How many rooms can be booked at once, when known.
  final int? inventory;

  /// What to eat is included, such as "Breakfast included".
  String get meals => facilities.contains('Breakfast')
      ? 'Breakfast included'
      : facilities.contains('Home-cooked meals')
      ? 'Meals included'
      : 'Standard rate';

  static final _ac = RegExp(r'^(non[- ]?)?ac$', caseSensitive: false);

  /// "AC" or "Non-AC", when known.
  String? get acLabel => facilities.where(_ac.hasMatch).firstOrNull;

  int priceOn(DateTime night) =>
      weekendDays.contains(night.weekday) ? weekendPrice ?? price : price;
}

class Stay extends Listing {
  const Stay({
    required super.id,
    required super.title,
    required super.destination,
    required super.images,
    required super.price,
    required super.oldPrice,
    required this.area,
    required this.amenities,
    required this.rooms,
    this.isHomestay = false,
    this.nearby = const [],
    this.stars,
    this.rating,
    this.ratingCount = 0,
    this.taxPercent,
    this.details,
  });

  final String area;
  final List<String> amenities;
  final List<RoomType> rooms;
  final bool isHomestay;
  final List<String> nearby;
  final int? stars;

  /// Google rating out of 5, when known.
  final double? rating;
  final int ratingCount;

  /// Added to the price. Null for the usual rate.
  final int? taxPercent;

  /// Known for hotels from the API only.
  final HotelDetails? details;

  /// Reviews from the API were written by our own guests.
  String get reviewsLabel => details == null
      ? '${ratingCount.grouped} Google reviews'
      : plural(ratingCount, 'review');

  @override
  ListingKind get kind => isHomestay ? ListingKind.homestay : ListingKind.hotel;

  @override
  String get subtitle => area;

  @override
  String get priceUnit => 'per night';
}

class Destination {
  const Destination({
    required this.name,
    required this.region,
    required this.image,
    required this.about,
    this.isInternational = false,
  });

  final String name;
  final String region;
  final String image;
  final String about;
  final bool isInternational;
}
