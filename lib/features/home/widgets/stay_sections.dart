import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/home/widgets/deal_deck.dart';
import 'package:tripquickly/features/home/widgets/holiday_packages.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/models/trip_plan.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';
import 'package:tripquickly/shared/widgets/notched_photo.dart';

/// A titled part of Home, no wider than is easy to read on tablets.
class HomeSection extends StatelessWidget {
  const HomeSection({
    super.key,
    required this.title,
    required this.onViewAll,
    required this.children,
  });

  final String title;
  final VoidCallback onViewAll;
  final List<Widget> children;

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
            SectionTitle(title, action: 'View all', onAction: onViewAll),
            ...children,
          ],
        ),
      ),
    ),
  );
}

/// Hotels with the best rating, or homestays from every destination, which have
/// no ratings.
class StayGrid extends StatelessWidget {
  const StayGrid(this.kind, {super.key});

  static const count = 8;

  final ListingKind kind;

  static List<Stay> staysOf(ListingKind kind) {
    final all = Catalog.staysOf(kind);
    if (kind == ListingKind.homestay) {
      return mixedByPlace(all).take(count).toList();
    }
    final rated = [...all]
      ..sort((a, b) {
        final order = (b.rating ?? 0).compareTo(a.rating ?? 0);
        return order != 0 ? order : b.ratingCount.compareTo(a.ratingCount);
      });
    return rated.take(count).toList();
  }

  @override
  Widget build(BuildContext context) => HomeSection(
    title: kind == ListingKind.hotel
        ? 'Top Rated Hotels'
        : TravelCategory.homestays.title,
    onViewAll: () => context.open<void>(_categoryOf(kind).allScreen),
    children: [
      TileGrid(children: [for (final stay in staysOf(kind)) StayTile(stay)]),
    ],
  );
}

/// The biggest discounts on hotels or homestays.
class StayDeals extends StatelessWidget {
  const StayDeals(this.kind, {super.key});

  static const count = 8;

  final ListingKind kind;

  /// The cheaper one first when the discount is the same.
  static List<Stay> staysOf(ListingKind kind) {
    final deals =
        [
          for (final stay in Catalog.staysOf(kind))
            if (stay.discountPercent > 0) stay,
        ]..sort((a, b) {
          final order = b.discountPercent.compareTo(a.discountPercent);
          return order != 0 ? order : a.price.compareTo(b.price);
        });
    return deals.take(count).toList();
  }

  @override
  Widget build(BuildContext context) => DealDeck(
    title: 'Best Deals',
    listings: staysOf(kind),
    onViewAll: () => context.open<void>(_categoryOf(kind).allScreen),
  );
}

TravelCategory _categoryOf(ListingKind kind) => kind == ListingKind.hotel
    ? TravelCategory.hotels
    : TravelCategory.homestays;

/// A hotel or homestay in a grid, like a package tile.
class StayTile extends StatelessWidget {
  const StayTile(this.stay, {super.key, this.isSmall = false, this.trip});

  final Stay stay;

  /// For three in a row on a phone.
  final bool isSmall;

  /// The dates and guests searched for.
  final TripPlan? trip;

  @override
  Widget build(BuildContext context) {
    final inset = isSmall ? 8.0 : 12.0;
    void open() => openListing(context, stay, trip: trip);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: isSmall ? 0.68 : 0.8,
          child: NotchedPhoto(
            image: stay.image,
            label: 'Open ${stay.title}',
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
              if (stay.discountPercent > 0)
                Positioned(
                  top: isSmall ? 7 : 10,
                  left: isSmall ? 6 : 10,
                  // Ends before the wishlist button.
                  right: isSmall ? 39 : 52,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topLeft,
                    child: SaleBadge(
                      stay.discountPercent,
                      scale: isSmall ? 0.72 : 0.9,
                    ),
                  ),
                ),
              Positioned(
                top: isSmall ? 5 : 8,
                right: isSmall ? 5 : 8,
                child: WishButton(stay, size: isSmall ? 32 : 40),
              ),
            ],
          ),
        ),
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
                stay,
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
      fontWeight: FontWeight.w700,
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: isSmall ? 1.1 : 1.2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            stay.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: isSmall ? 13 : 17,
              height: 1.15,
              fontWeight: FontWeight.w900,
            ),
          ),
          // Keeps the name above the cut-out corner.
          const SizedBox(height: 20),
          Padding(
            // Ends before the cut-out corner.
            padding: EdgeInsets.only(right: isSmall ? 33 : 46),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Icon(
                    stay.rating == null
                        ? Icons.place_rounded
                        : Icons.star_rounded,
                    size: 17,
                    color: AppColors.cyan,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    [?stay.rating?.toString(), stay.destination].join(' • '),
                    style: small,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
