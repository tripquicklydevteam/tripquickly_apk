import 'package:tripquickly/shared/extensions/format.dart';

/// The dates and guests chosen in a search, carried on to the booking.
class TripPlan {
  const TripPlan({
    required this.start,
    this.nights = 2,
    this.adults = 2,
    this.children = 0,
    this.rooms = 1,
  });

  final DateTime start;

  /// For stays only. A package has its own number of nights.
  final int nights;
  final int adults;
  final int children;
  final int rooms;

  DateTime get end => start.addDays(nights);
  int get guests => adults + children;

  TripPlan copyWith({
    DateTime? start,
    int? nights,
    int? adults,
    int? children,
    int? rooms,
  }) => TripPlan(
    start: start ?? this.start,
    nights: nights ?? this.nights,
    adults: adults ?? this.adults,
    children: children ?? this.children,
    rooms: rooms ?? this.rooms,
  );
}
