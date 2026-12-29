import 'package:tripquickly/shared/models/listing.dart';

typedef Json = Map<String, dynamic>;

/// Everything the hotel API tells about a hotel beyond what a [Stay] holds.
/// Parts that the hotel has not filled in are null or empty.
class HotelDetails {
  const HotelDetails({
    required this.categories,
    required this.typeLabel,
    required this.shortDescription,
    required this.description,
    required this.highlights,
    required this.checkIn,
    required this.checkOut,
    required this.rooms,
    required this.extras,
    required this.address,
    required this.landmark,
    required this.position,
    required this.nearby,
    required this.rules,
    required this.reviews,
    required this.starCounts,
    required this.phone,
    required this.whatsapp,
    required this.website,
    required this.email,
  });

  factory HotelDetails.fromJson(Json json) {
    final entry = _map(json['details']);
    final place = _map(entry['location']);
    final address = _map(json['address']);
    final geo = _map(json['geo']);
    final contact = _map(json['contact']);
    final policies = _map(json['policies']);
    final short = _text(json['shortDescription']);

    // Weekend prices, late cancellation and the number of rooms are only in the
    // entry.
    final entries = {
      for (final room in _maps(entry['rooms'])) room['room_id']: room,
    };
    final nearby = [
      for (final item in _maps(entry['nearby']))
        if (_text(item['name']) case final name?)
          NearbyPlace(
            name: name,
            type: _text(item['type']) ?? '',
            km: (item['distance_km'] as num?)?.toDouble(),
          ),
    ]..sort((a, b) => (a.km ?? 9999).compareTo(b.km ?? 9999));
    return HotelDetails(
      categories: [
        for (final item in _maps(json['categories'])) ?_text(item['name']),
      ],
      typeLabel: _text(json['propertyTypeLabel']) ?? 'Hotel',
      shortDescription: short,
      description: [
        // The first paragraph is often the short description again.
        for (final paragraph in _paragraphs(_text(json['description'])))
          if (paragraph != short) paragraph,
      ],
      highlights: _texts(json['highlights']),
      checkIn: _clock(_text(json['checkInTime'])),
      checkOut: _clock(_text(json['checkOutTime'])),
      rooms: [
        for (final room in _maps(json['rooms']))
          if (HotelRoom.fromJson(room, entries[room['id']] ?? const {})
              case final parsed when parsed.plans.isNotEmpty)
            parsed,
      ],
      extras: [
        for (final item in _maps(json['stayPackages']))
          StayExtra.fromJson(item),
      ],
      address: [
        ?_text(address['line']),
        ?_text(address['state']),
        ?_text(address['postcode']),
      ].join(', '),
      landmark: _text(place['landmark']),
      position: geo['lat'] == null || geo['lng'] == null
          ? null
          : '${geo['lat']},${geo['lng']}',
      nearby: nearby,
      rules: _rules(policies),
      reviews: [
        for (final item in _maps(json['reviews'])) GuestReview.fromJson(item),
      ],
      starCounts: {
        for (final MapEntry(:key, :value) in _map(
          _map(json['reviewSummary'])['stars'],
        ).entries)
          int.parse(key): value as int,
      },
      phone: _text(contact['phone']),
      whatsapp: _text(_map(entry['contact'])['whatsapp']),
      website: _text(_map(entry['contact'])['website']),
      email: _text(contact['email']),
    );
  }

  final List<String> categories;
  final String typeLabel;
  final String? shortDescription;

  /// In paragraphs.
  final List<String> description;
  final List<String> highlights;

  /// Such as "1:00 PM".
  final String? checkIn;
  final String? checkOut;
  final List<HotelRoom> rooms;
  final List<StayExtra> extras;
  final String address;
  final String? landmark;

  /// Latitude and longitude, as the map app wants them.
  final String? position;

  /// The closest first.
  final List<NearbyPlace> nearby;
  final List<HouseRule> rules;
  final List<GuestReview> reviews;

  /// How many reviews gave each number of stars.
  final Map<int, int> starCounts;
  final String? phone;
  final String? whatsapp;
  final String? website;
  final String? email;

  static List<HouseRule> _rules(Json policies) => [
    if (policies['coupleFriendly'] case final bool isAllowed)
      HouseRule(
        RuleKind.couples,
        isAllowed ? 'Couples are welcome.' : 'Unmarried couples cannot stay.',
      ),
    if (policies['localIdAllowed'] case final bool isAllowed)
      HouseRule(
        RuleKind.localId,
        isAllowed
            ? 'Guests with a local ID can stay.'
            : 'Guests with a local ID cannot stay.',
      ),
    if (_text(policies['idProof']) case final text?)
      HouseRule(RuleKind.idProof, text),
    if (_text(policies['children']) case final text?)
      HouseRule(RuleKind.children, text),
    if (policies['smokingAllowed'] case final bool isAllowed)
      HouseRule(
        RuleKind.smoking,
        isAllowed ? 'Smoking is allowed.' : 'Smoking is not allowed.',
      ),
    if (_text(policies['pets']) case final text?)
      HouseRule(RuleKind.pets, text),
    if (_text(policies['other']) case final text?)
      HouseRule(RuleKind.other, text),
  ];
}

class HotelRoom {
  const HotelRoom({
    required this.name,
    required this.category,
    required this.description,
    required this.bed,
    required this.view,
    required this.sizeSqft,
    required this.maxAdults,
    required this.maxChildren,
    required this.extraAdultPrice,
    required this.extraChildPrice,
    required this.isSmoking,
    required this.amenities,
    required this.images,
    required this.plans,
    required this.roomsLeft,
    required this.totalRooms,
  });

  /// For stays that are not from the API, which list everything as facilities.
  factory HotelRoom.simple(RoomType room) {
    String? bed;
    String? view;
    var adults = 2;
    final rest = <String>[];
    for (final facility in room.facilities) {
      if (RegExp(r'^For (\d+) adults$').firstMatch(facility)
          case final match?) {
        adults = int.parse(match[1]!);
      } else if (bed == null && facility.contains('bed')) {
        bed = facility;
      } else if (view == null && facility.contains('view')) {
        view = facility;
      } else if (facility != room.acLabel && facility != 'Breakfast') {
        rest.add(facility);
      }
    }
    return HotelRoom(
      name: room.name,
      category: null,
      description: null,
      bed: bed,
      view: view,
      sizeSqft: null,
      maxAdults: adults,
      maxChildren: 0,
      extraAdultPrice: null,
      extraChildPrice: null,
      isSmoking: false,
      amenities: rest,
      images: const [],
      plans: [room],
      roomsLeft: null,
      totalRooms: null,
    );
  }

  factory HotelRoom.fromJson(Json json, Json entry) {
    final plans = {
      for (final plan in _maps(entry['rate_plans'])) plan['rate_plan_id']: plan,
    };
    final left = _whole(json['roomsLeft']);
    final total = _whole(_map(entry['inventory'])['total_rooms']);
    final bed = _map(json['bed']);
    final occupancy = _map(json['occupancy']);
    final name = _text(json['name']) ?? 'Room';
    final count = _whole(bed['count']) ?? 1;
    final label = _text(bed['label']);
    return HotelRoom(
      name: name,
      category: _text(json['categoryLabel']),
      description: _text(json['description']),
      bed: label == null || count < 2 ? label : '$count × $label',
      view: _text(json['viewLabel']),
      sizeSqft: _whole(json['sizeSqft']),
      maxAdults: _whole(occupancy['maxAdults']) ?? 2,
      maxChildren: _whole(occupancy['maxChildren']) ?? 0,
      extraAdultPrice: _whole(json['extraAdultPrice']),
      extraChildPrice: _whole(json['extraChildPrice']),
      isSmoking: json['smoking'] == true,
      amenities: [
        for (final item in _maps(json['amenities'])) ?_text(item['label']),
      ],
      images: _images(json['images']),
      plans: [
        for (final offer in _maps(json['offers']))
          RatePlan.fromJson(
            offer,
            name,
            plans[offer['ratePlanId']] ?? {},
            left ?? total,
          ),
      ],
      roomsLeft: left,
      totalRooms: total,
    );
  }

  final String name;
  final String? category;
  final String? description;
  final String? bed;
  final String? view;
  final int? sizeSqft;
  final int maxAdults;
  final int maxChildren;
  final int? extraAdultPrice;
  final int? extraChildPrice;
  final bool isSmoking;
  final List<String> amenities;
  final List<String> images;
  final List<RoomType> plans;

  /// Free rooms for the chosen dates. The API only knows it for given dates.
  final int? roomsLeft;
  final int? totalRooms;
}

/// One way to book a room: with or without meals, and how it is paid.
class RatePlan extends RoomType {
  const RatePlan({
    required super.name,
    required super.price,
    required super.oldPrice,
    required super.facilities,
    required this.meals,
    super.weekendPrice,
    super.weekendDays,
    super.freeCancelDays,
    super.lateCancelPercent,
    super.payment,
    super.inventory,
  });

  factory RatePlan.fromJson(
    Json offer,
    String room,
    Json entry,
    int? inventory,
  ) {
    final price = _whole(offer['fromPerNight']) ?? 0;
    final meals = _text(offer['mealPlanLabel']) ?? _text(offer['name']) ?? '';
    return RatePlan(
      name: [room, ?_text(offer['name'])].join(', '),
      price: price,
      oldPrice: price,
      facilities: [?_text(offer['acTypeLabel'])],
      // "Room only (EP)" becomes "Room only".
      meals: meals.replaceFirst(RegExp(r' \([A-Z]+\)$'), ''),
      weekendPrice: _whole(entry['weekend_rate']),
      weekendDays: [
        for (final day in _texts(entry['weekend_days']))
          if (RoomType.weekdays.indexOf(day) case final index when index >= 0)
            index + 1,
      ],
      freeCancelDays: offer['refundable'] == true
          ? _whole(offer['freeCancelDays']) ?? 0
          : null,
      lateCancelPercent: _whole(entry['cancel_fee_percent']) ?? 100,
      payment: switch (offer['payment']) {
        'at_hotel' => StayPayment.atHotel,
        'full' => StayPayment.online,
        _ => StayPayment.either,
      },
      // Sold out rooms cannot be booked, so at least one here.
      inventory: inventory == null || inventory < 1 ? null : inventory,
    );
  }

  @override
  final String meals;
}

/// How often an extra is charged.
enum ExtraCharge {
  perStay('per_stay', 'per stay'),
  perNight('per_night', 'per night'),
  perGuest('per_guest', 'per guest'),
  perGuestNight('per_guest_night', 'per guest per night'),
  perRoomNight('per_room_night', 'per room per night');

  const ExtraCharge(this.key, this.label);

  final String key;
  final String label;

  int units({required int nights, required int guests, required int rooms}) =>
      switch (this) {
        perStay => 1,
        perNight => nights,
        perGuest => guests,
        perGuestNight => guests * nights,
        perRoomNight => rooms * nights,
      };
}

/// Something to add to a stay, such as an airport pickup.
class StayExtra {
  const StayExtra({
    required this.name,
    required this.description,
    required this.price,
    required this.charge,
    required this.maxQuantity,
    required this.taxPercent,
  });

  factory StayExtra.fromJson(Json json) => StayExtra(
    name: _text(json['name']) ?? '',
    description: _text(json['description']),
    price: _whole(json['price']) ?? 0,
    charge: ExtraCharge.values.firstWhere(
      (charge) => charge.key == json['charge'],
      orElse: () => ExtraCharge.perStay,
    ),
    maxQuantity: _whole(json['maxQuantity']) ?? 1,
    taxPercent: _whole(json['gstPercent']) ?? 18,
  );

  final String name;
  final String? description;
  final int price;
  final ExtraCharge charge;
  final int maxQuantity;
  final int taxPercent;
}

class NearbyPlace {
  const NearbyPlace({required this.name, required this.type, required this.km});

  final String name;
  final String type;
  final double? km;

  /// Such as "4 km" or "1.5 km".
  String? get distance => switch (km) {
    null => null,
    final km when km == km.roundToDouble() => '${km.round()} km',
    final km => '$km km',
  };
}

enum RuleKind { couples, localId, idProof, children, smoking, pets, other }

class HouseRule {
  const HouseRule(this.kind, this.text);

  final RuleKind kind;
  final String text;
}

/// A published review from the website.
class GuestReview {
  const GuestReview({
    required this.name,
    required this.stars,
    required this.title,
    required this.text,
    required this.travelled,
    required this.isVerified,
    required this.reply,
  });

  factory GuestReview.fromJson(Json json) => GuestReview(
    name: _text(json['name']) ?? 'Guest',
    stars: _whole(json['rating']) ?? 0,
    title: _text(json['title']),
    text: _text(json['body']),
    travelled: DateTime.tryParse('${_text(json['travelDate'])}-01'),
    isVerified: json['verified'] == true,
    reply: _text(json['reply']),
  );

  final String name;
  final int stars;
  final String? title;
  final String? text;

  /// The first day of the month of travel.
  final DateTime? travelled;
  final bool isVerified;
  final String? reply;
}

/// Reads the `data` of the hotel API. [destination] is the app's own name for
/// the place, such as "Kashmir".
///
/// TODO(backend): sale prices (`onSale`, `salesPriceSplit`) are not read yet.
Stay stayFromJson(Json json, {required String destination}) {
  final details = HotelDetails.fromJson(json);
  final from = _map(json['fromPrice']);
  final rating = _map(json['rating']);
  final price =
      _whole(from['perNight']) ?? details.rooms.first.plans.first.price;
  final path = _text(_map(json['location'])['path']) ?? '';
  return Stay(
    id: json['slug'] as String,
    title: json['name'] as String,
    destination: destination,
    // The area and the city: "Dal Lake, Srinagar".
    area: path.split(' › ').reversed.take(2).join(', '),
    images: _images(json['gallery']),
    price: price,
    oldPrice: price,
    stars: _whole(json['starRating']),
    rating: (rating['average'] as num?)?.toDouble(),
    ratingCount: _whole(rating['count']) ?? 0,
    amenities: [
      for (final item in _maps(json['amenities']))
        // Several can be typed into one field.
        ...?_text(item['label'])?.split(' · '),
    ],
    nearby: [
      for (final place in details.nearby)
        [place.name, ?place.distance].join(' '),
    ],
    rooms: [for (final room in details.rooms) ...room.plans],
    taxPercent: _whole(_map(from['perNightSplit'])['taxRate']),
    details: details,
  );
}

Json _map(Object? value) => value is Json ? value : const {};

List<Json> _maps(Object? value) =>
    value is List ? value.whereType<Json>().toList() : const [];

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

List<String> _texts(Object? value) =>
    value is List ? [for (final item in value) ?_text(item)] : const [];

int? _whole(Object? value) => value is num ? value.round() : null;

List<String> _images(Object? value) => [
  for (final item in _maps(value)) ?_text(item['url']),
];

/// The paragraphs of an HTML text, without their tags.
List<String> _paragraphs(String? html) => [
  for (final part in (html ?? '').split(RegExp('</p>|<br */?>')))
    ?_text(
      part
          .replaceAll(RegExp('<[^>]*>'), '')
          .replaceAll('&nbsp;', ' ')
          .replaceAll('&lt;', '<')
          .replaceAll('&gt;', '>')
          .replaceAll('&quot;', '"')
          .replaceAll('&#39;', "'")
          .replaceAll('&amp;', '&'),
    ),
];

/// "13:00" becomes "1:00 PM".
String? _clock(String? time) {
  final parts = time?.split(':');
  final hour = int.tryParse(parts?.first ?? '');
  if (parts == null || parts.length < 2 || hour == null) return null;
  return '${hour % 12 == 0 ? 12 : hour % 12}:${parts[1]} '
      '${hour < 12 ? 'AM' : 'PM'}';
}
