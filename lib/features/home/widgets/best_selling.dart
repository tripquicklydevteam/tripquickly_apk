import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/home/widgets/stay_sections.dart';
import 'package:tripquickly/features/listings/screens/listings_screen.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/listing_tickets.dart';

/// A few tickets from the lists.
///
/// TODO(backend): these are examples. Show what sells best once bookings are
/// counted.
class BestSelling extends StatelessWidget {
  const BestSelling.packages(PackageType this.type, {super.key})
    : category = TravelCategory.packages;

  const BestSelling.stays(this.category, {super.key}) : type = null;

  final TravelCategory category;
  final PackageType? type;

  static const _group = ['goa-weekend', 'kashmir-family', 'manali', 'sikkim'];
  static const _personal = [
    'goa-beach-holiday',
    'ladakh',
    'darjeeling',
    'bali-beach',
  ];
  static const _hotels = [
    'seminyak-palms',
    'dal-lake-heritage-stay',
    'marina-pearl',
    'meadow-view-gulmarg',
  ];
  static const _homestays = [
    'casa-palmeira',
    'tea-garden-bungalow',
    'coconut-lane',
    'pine-cabin-lepcha',
  ];

  List<Listing> get listings => switch (category) {
    TravelCategory.hotels => _hotels,
    TravelCategory.homestays => _homestays,
    _ => type == PackageType.group ? _group : _personal,
  }.map(Catalog.byId).toList();

  @override
  Widget build(BuildContext context) => HomeSection(
    title: 'Best Selling',
    onViewAll: () => context.open<void>(
      ListingsScreen(category: category, type: type ?? PackageType.group),
    ),
    children: [ListingTickets(listings)],
  );
}
