import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/models/trip_plan.dart';
import 'package:tripquickly/shared/services/catalog.dart';

/// Everything filled in on the search sheet.
class SearchQuery {
  const SearchQuery({
    required this.category,
    required this.trip,
    required this.from,
    this.type = PackageType.group,
    this.place,
  });

  /// Two people for two nights in the first destination, a week from now.
  factory SearchQuery.start(
    TravelCategory category, {
    PackageType type = PackageType.group,
  }) {
    final query = SearchQuery(
      category: category,
      type: type,
      trip: TripPlan(start: DateTime.now().dateOnly.addDays(7)),
      from: Catalog.cities.first,
    );
    return query.to(query.places.first.name);
  }

  /// What to look for. Visas are by enquiry.
  final TravelCategory category;

  /// For packages only.
  final PackageType type;

  /// TODO(backend): packages have no starting city yet, so this doesn't change
  /// what is found. It is passed on with an enquiry.
  final String from;

  /// The name of a destination, or null for anywhere.
  final String? place;
  final TripPlan trip;

  /// Changes what to look for. The place is dropped when it has none of it.
  SearchQuery show({TravelCategory? category, PackageType? type}) {
    final next = SearchQuery(
      category: category ?? this.category,
      type: type ?? this.type,
      from: from,
      trip: trip,
    );
    return next.places.any((option) => option.name == place)
        ? next.to(place)
        : next;
  }

  SearchQuery to(String? place) => SearchQuery(
    category: category,
    type: type,
    from: from,
    trip: trip,
    place: place,
  );

  SearchQuery copyWith({String? from, TripPlan? trip}) => SearchQuery(
    category: category,
    type: type,
    place: place,
    from: from ?? this.from,
    trip: trip ?? this.trip,
  );

  /// The destinations with something to find.
  List<Destination> get places {
    if (category == TravelCategory.visa) return category.places;
    final names = {
      for (final item in Catalog.all)
        if (switch (item) {
          TourPackage() =>
            category == TravelCategory.packages && item.type == type,
          Stay() => item.kind == stayKind,
        })
          item.destination,
    };
    return [
      for (final place in Catalog.destinations)
        if (names.contains(place.name)) place,
    ];
  }

  bool get isStay => stayKind != null;

  ListingKind? get stayKind => switch (category) {
    TravelCategory.hotels => ListingKind.hotel,
    TravelCategory.homestays => ListingKind.homestay,
    _ => null,
  };

  /// The first day to choose. Packages take a little time to arrange.
  DateTime get earliest => DateTime.now().dateOnly.addDays(isStay ? 0 : 3);
}

/// The state and country of the starting cities.
String cityRegion(String city) => switch (city) {
  'Kolkata' || 'Siliguri' => 'West Bengal, India',
  'Guwahati' => 'Assam, India',
  'Mumbai' => 'Maharashtra, India',
  'Bengaluru' => 'Karnataka, India',
  _ => 'India',
};
