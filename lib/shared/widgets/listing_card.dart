import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/hotels/screens/stay_detail_screen.dart';
import 'package:tripquickly/features/packages/screens/package_detail_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/models/trip_plan.dart';
import 'package:tripquickly/shared/services/app_session.dart';

/// [trip] is what was searched for, and fills in the booking.
void openListing(BuildContext context, Listing listing, {TripPlan? trip}) {
  session.addViewed(listing);
  context.open<void>(switch (listing) {
    TourPackage() => PackageDetailScreen(package: listing, trip: trip),
    Stay() => StayDetailScreen(stay: listing, trip: trip),
  });
}

/// A package or stay in a list. Give it a [width] inside a carousel.
class ListingCard extends StatelessWidget {
  const ListingCard(this.listing, {super.key, this.width});

  final Listing listing;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final item = listing;
    return SizedBox(
      width: width,
      child: Card(
        child: InkWell(
          onTap: () => openListing(context, listing),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  AspectRatio(aspectRatio: 16 / 9, child: Photo(listing.image)),
                  if (item.discountPercent > 0)
                    Positioned(
                      left: 12,
                      top: 12,
                      child: SaleBadge(item.discountPercent),
                    ),
                  Positioned(right: 6, top: 6, child: WishButton(listing)),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onPrimaryContainer,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      listing.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 14,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 8),
                    switch (item) {
                      TourPackage() => Text(
                        '${item.duration}  •  '
                        '${item.includes.take(2).join(', ')}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      Stay(rating: _?) => RatingLine(item),
                      Stay() => Text(
                        item.amenities.take(3).join(', '),
                        style: const TextStyle(fontSize: 14),
                      ),
                    },
                    const SizedBox(height: 10),
                    PriceLine(listing),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Photo extends StatelessWidget {
  const Photo(this.asset, {super.key, this.cacheHeight});

  final String asset;

  /// In physical pixels. Keeps many small photos from filling the memory.
  final int? cacheHeight;

  @override
  Widget build(BuildContext context) => Image.asset(
    asset,
    cacheHeight: cacheHeight,
    fit: BoxFit.cover,
    width: double.infinity,
    height: double.infinity,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );
}

class HighlightBadge extends StatelessWidget {
  const HighlightBadge(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      gradient: AppGradients.highlight,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: AppColors.navy,
        fontSize: 12,
        fontWeight: FontWeight.w900,
      ),
    ),
  );
}

/// The [SalePrice] of a package or stay.
class PriceLine extends StatelessWidget {
  const PriceLine(
    this.listing, {
    super.key,
    this.scale = 1,
    this.keepsFirstLine = false,
    this.showsDiscount = false,
  });

  final Listing listing;
  final double scale;
  final bool keepsFirstLine;
  final bool showsDiscount;

  @override
  Widget build(BuildContext context) => SalePrice(
    price: listing.price,
    oldPrice: listing.oldPrice,
    isPerNight: listing is Stay,
    scale: scale,
    keepsFirstLine: keepsFirstLine,
    showsDiscount: showsDiscount,
  );
}

/// The discount, for the top left of its photo.
class SaleBadge extends StatelessWidget {
  const SaleBadge(this.percent, {super.key, this.scale = 1});

  final int percent;
  final double scale;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: 7 * scale, vertical: 3 * scale),
    decoration: BoxDecoration(
      color: AppColors.sale,
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      '$percent% OFF',
      style: TextStyle(
        color: Colors.white,
        fontSize: 13 * scale,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// The old price with a red line through it, and the new one in large figures.
class SalePrice extends StatelessWidget {
  const SalePrice({
    required this.price,
    required this.oldPrice,
    this.isPerNight = false,
    super.key,
    this.scale = 1,
    this.keepsFirstLine = false,
    this.showsDiscount = false,
  });

  final int price;
  final int oldPrice;

  /// For places to stay. Otherwise the price is per person.
  final bool isPerNight;

  /// Makes everything smaller, for narrow cards.
  final double scale;

  /// Leaves the first line empty when there is no discount, so that prices
  /// next to each other line up.
  final bool keepsFirstLine;

  /// For where there is no photo with a [SaleBadge].
  final bool showsDiscount;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final discount = discountOf(price, oldPrice);
    final hasDiscount = discount > 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasDiscount || keepsFirstLine)
          Visibility(
            visible: hasDiscount,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: _shrunk(
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 7 * scale,
                children: [
                  Text(
                    '₹ ${oldPrice.grouped}',
                    semanticsLabel: 'was ${oldPrice.rupees}',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 15 * scale,
                      height: 1.3,
                      decoration: TextDecoration.lineThrough,
                      decorationColor: AppColors.sale,
                      decorationThickness: 1.6,
                    ),
                  ),
                  if (showsDiscount) SaleBadge(discount, scale: scale),
                ],
              ),
            ),
          ),
        _shrunk(
          Text.rich(
            TextSpan(
              text: '₹ ${price.grouped}',
              children: [
                if (isPerNight)
                  TextSpan(
                    text: ' / night',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 13 * scale,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
            semanticsLabel:
                '${price.rupees} per ${isPerNight ? 'night' : 'person'}',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 26 * scale,
              height: 1.25,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }

  /// Made smaller when there is no room.
  static Widget _shrunk(Widget child) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: child,
  );
}

class RatingLine extends StatelessWidget {
  const RatingLine(this.stay, {super.key});

  final Stay stay;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(
        Icons.star_rounded,
        size: 18,
        color: Theme.of(context).colorScheme.primary,
      ),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          '${stay.rating} (${stay.reviewsLabel})',
          style: const TextStyle(fontSize: 14),
        ),
      ),
    ],
  );
}

class WishButton extends StatelessWidget {
  const WishButton(this.listing, {super.key, this.size});

  final Listing listing;

  /// The usual button size when null.
  final double? size;

  @override
  Widget build(BuildContext context) => SessionBuilder(
    builder: (context, session) {
      final isWished = session.isWished(listing);
      return IconButton(
        tooltip: isWished ? 'Remove from wishlist' : 'Save to wishlist',
        style: IconButton.styleFrom(
          backgroundColor: const Color(0xE6FFFFFF),
          padding: size == null ? null : EdgeInsets.zero,
          fixedSize: size == null ? null : Size.square(size!),
          minimumSize: size == null ? null : Size.square(size!),
          tapTargetSize: size == null ? null : MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: () => session.toggleWish(listing),
        icon: Icon(
          isWished ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          size: size == null ? null : size! * 0.6,
          color: isWished ? AppColors.error : AppColors.navy,
        ),
      );
    },
  );
}

/// Cards that scroll sideways, all as tall as the tallest one.
class CardCarousel extends StatelessWidget {
  const CardCarousel({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: children,
      ),
    ),
  );
}

/// A photo with a name over it, for destinations and themes.
class PhotoTile extends StatelessWidget {
  const PhotoTile({
    super.key,
    required this.image,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.width,
    this.aspectRatio = 1,
  });

  final String image;
  final String title;
  final String? subtitle;
  final double? width;
  final double aspectRatio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Card(
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Photo(image),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(0, -0.2),
                  end: Alignment.bottomCenter,
                  colors: [Color(0x0004356D), Color(0xE604356D)],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: Semantics(button: true, child: InkWell(onTap: onTap)),
            ),
          ],
        ),
      ),
    ),
  );
}

class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= 600 ? 4 : 2;
      final width = (constraints.maxWidth - 12 * (columns - 1)) / columns;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}
