import 'package:tripquickly/shared/models/listing.dart';

enum NightPrice {
  low('Below ₹2,500', 0, 2499),
  middle('₹2,500 to ₹5,000', 2500, 5000),
  high('Above ₹5,000', 5001, 1 << 30);

  const NightPrice(this.label, this.min, this.max);

  final String label;
  final int min;
  final int max;

  bool contains(int price) => price >= min && price <= max;
}

class StayFilter {
  final Set<NightPrice> prices = {};
  final Set<int> stars = {};
  final Set<String> amenities = {};

  /// Lowest Google rating to show, or null for any.
  double? minRating;
  bool onSaleOnly = false;

  int get count =>
      prices.length +
      stars.length +
      amenities.length +
      (minRating == null ? 0 : 1) +
      (onSaleOnly ? 1 : 0);

  bool accepts(Stay stay) =>
      (prices.isEmpty || prices.any((band) => band.contains(stay.price))) &&
      (stars.isEmpty || stars.contains(stay.stars)) &&
      amenities.every(stay.amenities.contains) &&
      (minRating == null || (stay.rating ?? 0) >= minRating!) &&
      (!onSaleOnly || stay.discountPercent > 0);

  void clear() {
    prices.clear();
    stars.clear();
    amenities.clear();
    minRating = null;
    onSaleOnly = false;
  }
}
