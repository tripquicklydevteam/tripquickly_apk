import 'package:material_ui/material_ui.dart';

/// The icon for what a room or stay offers, found by a word in its name.
IconData facilityIcon(String facility) {
  final name = facility.toLowerCase();
  // Too short to look for inside other words.
  if (name == 'ac') return Icons.ac_unit_rounded;
  if (name == 'tv') return Icons.tv_rounded;
  if (name == 'car') return Icons.directions_car_rounded;
  for (final (words, icon) in _icons) {
    if (words.any(name.contains)) return icon;
  }
  return Icons.check_circle_rounded;
}

/// The first match counts, so "Room Service" comes before "Room".
const _icons = [
  (['premium'], Icons.workspace_premium_rounded),
  // Before "river".
  (['driver'], Icons.directions_car_rounded),
  (['pool'], Icons.pool_rounded),
  (['wi-fi', 'wifi'], Icons.wifi_rounded),
  (['room service'], Icons.room_service_rounded),
  (['front desk', 'reception'], Icons.support_agent_rounded),
  (['travel desk', 'sightseeing'], Icons.tour_rounded),
  (['pickup', 'transfer'], Icons.local_taxi_rounded),
  (['honeymoon'], Icons.favorite_rounded),
  (['spa'], Icons.spa_rounded),
  (['breakfast'], Icons.free_breakfast_rounded),
  (['home-cooked'], Icons.soup_kitchen_rounded),
  (['houseboat'], Icons.houseboat_rounded),
  (['shikara', 'boat', 'cruise'], Icons.rowing_rounded),
  (['lake', 'beach', 'sea', 'river'], Icons.water_rounded),
  (['restaurant', 'dinner', 'meal'], Icons.restaurant_rounded),
  (['parking'], Icons.local_parking_rounded),
  (['lift'], Icons.elevator_rounded),
  (['bonfire', 'heater', 'fireplace'], Icons.local_fire_department_rounded),
  (['tea /', 'coffee'], Icons.coffee_rounded),
  (['hot water'], Icons.shower_rounded),
  (['air conditioning'], Icons.ac_unit_rounded),
  (['non-ac'], Icons.air_rounded),
  (['balcony'], Icons.balcony_rounded),
  (['bed'], Icons.bed_rounded),
  (['view'], Icons.landscape_rounded),
  (['train'], Icons.train_rounded),
  (['flight'], Icons.flight_rounded),
  (['food'], Icons.restaurant_rounded),
  (['hotel'], Icons.hotel_rounded),
];
