import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/listings/screens/listings_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/models/trip_plan.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';
import 'package:tripquickly/shared/widgets/notched_photo.dart';

/// One listing from every destination, then a second from each, and so on.
Iterable<T> mixedByPlace<T extends Listing>(Iterable<T> all) sync* {
  final byPlace = <String, List<T>>{};
  for (final item in all) {
    (byPlace[item.destination] ??= []).add(item);
  }
  for (var round = 0; round < all.length; round++) {
    for (final items in byPlace.values) {
      if (round < items.length) yield items[round];
    }
  }
}

/// Holiday packages on Home, two in a row, or four on tablets.
class HolidayPackages extends StatelessWidget {
  const HolidayPackages(this.type, {super.key});

  final PackageType type;

  static const count = 16;

  static List<TourPackage> packagesOf(PackageType type) =>
      mixedByPlace(Catalog.packagesOf(type)).take(count).toList();

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 752),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(
              'Holiday Packages',
              action: 'View all',
              onAction: () => context.open<void>(ListingsScreen(type: type)),
            ),
            TileGrid(
              children: [
                for (final package in packagesOf(type)) PackageTile(package),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// A package in a grid: a photo with an arrow button set into its cut-out
/// corner, and the price below it.
class PackageTile extends StatelessWidget {
  const PackageTile(this.package, {super.key, this.isSmall = false, this.trip});

  final TourPackage package;

  /// For three in a row on a phone.
  final bool isSmall;

  /// The date and guests searched for.
  final TripPlan? trip;

  @override
  Widget build(BuildContext context) {
    final inset = isSmall ? 8.0 : 12.0;
    void open() => openListing(context, package, trip: trip);
    final photo = AspectRatio(
      aspectRatio: isSmall ? 0.68 : 0.8,
      child: NotchedPhoto(
        image: package.image,
        label: 'Open ${package.title}',
        onTap: open,
        corner: isSmall ? 16 : 22,
        elevation: 4,
        buttonSize: isSmall ? 30 : 42,
        // Many photos are open at once.
        cacheHeight:
            ((isSmall ? 180 : 230) * MediaQuery.devicePixelRatioOf(context))
                .round(),
        background: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(0, -0.45),
                end: Alignment.bottomCenter,
                colors: [Color(0x0004356D), Color(0xF004356D)],
              ),
            ),
          ),
          Positioned(
            left: inset,
            right: inset,
            bottom: inset,
            child: _details(),
          ),
        ],
        foreground: [
          if (package.discountPercent > 0)
            Positioned(
              top: isSmall ? 7 : 10,
              left: isSmall ? 6 : 10,
              // Ends before the wishlist button.
              right: isSmall ? 39 : 52,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topLeft,
                child: SaleBadge(
                  package.discountPercent,
                  scale: isSmall ? 0.72 : 0.9,
                ),
              ),
            ),
          Positioned(
            top: isSmall ? 5 : 8,
            right: isSmall ? 5 : 8,
            child: WishButton(package, size: isSmall ? 32 : 40),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        photo,
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          // The arrow button does the same for screen readers.
          excludeFromSemantics: true,
          onTap: open,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              isSmall ? 3 : 6,
              8,
              0,
              isSmall ? 6 : 8,
            ),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: isSmall ? 1.15 : 1.3,
              child: PriceLine(
                package,
                scale: isSmall ? 0.72 : 0.9,
                keepsFirstLine: true,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _details() {
    final small = TextStyle(
      color: Colors.white,
      fontSize: isSmall ? 12 : 13,
      height: isSmall ? 1.2 : null,
      fontWeight: FontWeight.w700,
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: isSmall ? 1.15 : 1.3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _line(
            'Explore\n${package.destination}',
            TextStyle(
              color: Colors.white,
              fontSize: isSmall ? 15 : 20,
              fontWeight: FontWeight.w900,
              height: 1.12,
            ),
          ),
          SizedBox(height: isSmall ? 2 : 4),
          _line(plural(package.days, 'day'), small),
          // Keeps the days above the cut-out corner.
          SizedBox(height: isSmall ? 12 : 14),
          Padding(
            // Ends before the cut-out corner.
            padding: EdgeInsets.only(right: isSmall ? 33 : 41),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: IncludesIcons(package.includes, size: isSmall ? 15 : 23),
            ),
          ),
        ],
      ),
    );
  }

  /// Made smaller when there is no room.
  Widget _line(String text, TextStyle style) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text(text, softWrap: false, style: style),
  );
}
