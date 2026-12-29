import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/filter_bar.dart';

enum PriceBand {
  low('Below ₹15,000', 0, 14999),
  middle('₹15,000 to ₹25,000', 15000, 25000),
  high('Above ₹25,000', 25001, 1 << 30);

  const PriceBand(this.label, this.min, this.max);

  final String label;
  final int min;
  final int max;

  bool contains(int price) => price >= min && price <= max;
}

enum TripLength {
  short('Up to 4 nights', 1, 4),
  medium('5–7 nights', 5, 7),
  long('8 nights or more', 8, 99);

  const TripLength(this.label, this.min, this.max);

  final String label;
  final int min;
  final int max;

  bool contains(int nights) => nights >= min && nights <= max;
}

class PackageFilter {
  final Set<PriceBand> prices = {};
  final Set<TripLength> lengths = {};
  final Set<PackageTheme> themes = {};
  bool premiumOnly = false;
  bool onSaleOnly = false;

  int get count =>
      prices.length +
      lengths.length +
      themes.length +
      (premiumOnly ? 1 : 0) +
      (onSaleOnly ? 1 : 0);

  bool accepts(TourPackage package) =>
      (prices.isEmpty || prices.any((band) => band.contains(package.price))) &&
      (lengths.isEmpty ||
          lengths.any((length) => length.contains(package.nights))) &&
      (themes.isEmpty || themes.any(package.themes.contains)) &&
      (!premiumOnly || package.isPremium) &&
      (!onSaleOnly || package.discountPercent > 0);

  void clear() {
    prices.clear();
    lengths.clear();
    themes.clear();
    premiumOnly = false;
    onSaleOnly = false;
  }
}

List<T> sorted<T extends Listing>(Iterable<T> items, SortOrder order) {
  final list = [...items];
  switch (order) {
    case SortOrder.popular:
      break;
    case SortOrder.lowPrice:
      list.sort((a, b) => a.price.compareTo(b.price));
    case SortOrder.highPrice:
      list.sort((a, b) => b.price.compareTo(a.price));
    case SortOrder.discount:
      list.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
  }
  return list;
}
