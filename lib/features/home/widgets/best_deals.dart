import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/home/widgets/deal_deck.dart';
import 'package:tripquickly/features/listings/screens/listings_screen.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/catalog.dart';

/// The packages with the biggest discounts.
class BestDeals extends StatelessWidget {
  const BestDeals(this.type, {super.key});

  final PackageType type;

  static const count = 8;

  static List<TourPackage> packagesOf(PackageType type) {
    final deals = [
      for (final package in Catalog.packagesOf(type))
        if (package.discountPercent > 0) package,
    ]..sort(_byDiscount);
    return deals.take(count).toList();
  }

  /// The cheaper one first when the discount is the same.
  static int _byDiscount(TourPackage a, TourPackage b) {
    final order = b.discountPercent.compareTo(a.discountPercent);
    return order != 0 ? order : a.price.compareTo(b.price);
  }

  @override
  Widget build(BuildContext context) => DealDeck(
    title: 'Best Deals',
    listings: packagesOf(type),
    onViewAll: () => context.open<void>(ListingsScreen(type: type)),
  );
}
