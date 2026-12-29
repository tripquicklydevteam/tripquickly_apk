import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/home/data/where_to_go_feed.dart';
import 'package:tripquickly/features/home/widgets/stay_sections.dart';
import 'package:tripquickly/features/listings/screens/listings_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';

/// Ideas for one category: places, things to book and collections, in columns
/// of cards with different heights.
class WhereToGo extends StatelessWidget {
  const WhereToGo(this.category, {super.key, this.type});

  final TravelCategory category;

  /// For packages only.
  final PackageType? type;

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) => HomeSection(
    title: 'Where 2 Go',
    onViewAll: () => context.open<void>(
      type == null ? category.destinationsScreen : ListingsScreen(type: type!),
    ),
    children: [
      LayoutBuilder(
        builder: (context, constraints) {
          final count = constraints.maxWidth >= 560 ? 3 : 2;
          // Every other column starts lower.
          final tops = [for (var i = 0; i < count; i++) i.isEven ? 0.12 : 0.0];
          final heights = [...tops];
          final columns = [for (final _ in tops) <FeedItem>[]];
          final feed = whereToGo(category, type);
          // The same number in each column, so that they end close together.
          for (final item in feed.take(feed.length - feed.length % count)) {
            var shortest = 0;
            for (var i = 1; i < count; i++) {
              if (heights[i] < heights[shortest]) shortest = i;
            }
            columns[shortest].add(item);
            heights[shortest] += FeedCard.heightOf(item) + 0.06;
          }
          final width = (constraints.maxWidth - _gap * (count - 1)) / count;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _gap,
            children: [
              for (final (index, items) in columns.indexed)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: tops[index] * width),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: _gap,
                      children: [for (final item in items) FeedCard(item)],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}

/// One card. What it is decides whether the text is on the photo or below it.
class FeedCard extends StatelessWidget {
  const FeedCard(this.item, {super.key});

  final FeedItem item;

  /// Packages, homestays and visas have a name and price below the photo.
  /// Hotels show their rating on it instead.
  static bool _hasCaption(FeedItem item) => switch (item) {
    ListingItem(listing: Stay(rating: _?)) => false,
    ListingItem() || VisaItem() => true,
    _ => false,
  };

  /// The height of the photo when the card is 1 wide.
  static double _photoHeight(FeedItem item) => switch (item) {
    CollectionItem() => 1.65,
    PlaceItem() => 1.5,
    _ when _hasCaption(item) => 1.15,
    _ => 1.35,
  };

  /// About how tall the card is when it is 1 wide.
  static double heightOf(FeedItem item) =>
      _photoHeight(item) + (_hasCaption(item) ? 0.4 : 0);

  String get _name => switch (item) {
    PlaceItem(:final place) => place.name,
    ListingItem(:final listing) => listing.title,
    VisaItem(:final service) => service.name,
    CollectionItem(:final title) => title,
  };

  void _open(BuildContext context) {
    if (item case ListingItem(:final listing)) {
      openListing(context, listing);
    } else {
      context.open<void>(screenOf(item)!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: theme.cardTheme.color,
      clipBehavior: Clip.antiAlias,
      elevation: isDark ? 0 : 2,
      shadowColor: const Color(0x66021F40),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: isDark
            ? const BorderSide(color: AppColors.nightBorder)
            : BorderSide.none,
      ),
      child: Stack(
        children: [
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.25,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 1 / _photoHeight(item),
                  child: _photo(context),
                ),
                if (_hasCaption(item)) _caption(context),
              ],
            ),
          ),
          Positioned.fill(
            child: Semantics(
              button: true,
              label: 'Open $_name',
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: () => _open(context)),
              ),
            ),
          ),
          if (item case ListingItem(:final listing)) ...[
            if (listing.discountPercent > 0)
              Positioned(
                top: 9,
                left: 8,
                child: IgnorePointer(
                  child: SaleBadge(listing.discountPercent, scale: 0.85),
                ),
              ),
            Positioned(top: 6, right: 6, child: WishButton(listing, size: 34)),
          ],
        ],
      ),
    );
  }

  Widget _photo(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset(
        item.image,
        fit: BoxFit.cover,
        // Many photos are open at once.
        cacheHeight: (290 * MediaQuery.devicePixelRatioOf(context)).round(),
        excludeFromSemantics: true,
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.4, 1],
            colors: item is CollectionItem
                ? const [Color(0x99021F40), Color(0xE6021F40)]
                : [
                    const Color(0x00021F40),
                    Color(_hasCaption(item) ? 0xA6021F40 : 0xE6021F40),
                  ],
          ),
        ),
      ),
      Positioned(left: 11, right: 11, bottom: 12, child: _onPhoto()),
    ],
  );

  Widget _onPhoto() => switch (item) {
    PlaceItem(:final place) => _lines([
      _pinned(place.name, 17),
      _text(place.about, 13, FontWeight.w400, lines: 3),
    ]),
    CollectionItem(:final intro, :final title, :final count) => _lines([
      _text(intro, 12.5, FontWeight.w400),
      _text(title, 18, FontWeight.w900, lines: 4),
      Container(
        margin: const EdgeInsets.only(top: 5),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white, width: 1.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: _text(count, 13, FontWeight.w700),
      ),
    ]),
    ListingItem(listing: Stay(:final rating?, :final title, :final area)) =>
      _lines([
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.royalBlue,
            borderRadius: BorderRadius.circular(5),
          ),
          child: _text('$rating/5', 12.5, FontWeight.w900),
        ),
        _text(title, 16, FontWeight.w900),
        _text(area, 13, FontWeight.w400, lines: 1),
      ]),
    ListingItem(:final listing) => _pinned(listing.destination, 14),
    VisaItem(:final country) => _pinned(country.place.name, 14),
  };

  Widget _lines(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 3,
    children: children,
  );

  Widget _pinned(String name, double size) => Row(
    children: [
      Icon(Icons.place_outlined, size: size + 1, color: Colors.white),
      const SizedBox(width: 3),
      Expanded(child: _text(name, size, FontWeight.w900, lines: 1)),
    ],
  );

  Widget _text(String text, double size, FontWeight weight, {int lines = 2}) =>
      Text(
        text,
        maxLines: lines,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white,
          fontSize: size,
          height: 1.25,
          fontWeight: weight,
        ),
      );

  Widget _caption(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (details, price) = switch (item) {
      ListingItem(listing: final TourPackage package) => (
        package.duration,
        package.price.rupees,
      ),
      ListingItem(:final listing) => (
        listing.subtitle,
        '${listing.price.rupees} / night',
      ),
      VisaItem(:final service) => (service.processing, service.price.rupees),
      _ => ('', ''),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text(
            _name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.onPrimaryContainer,
              fontSize: 15,
              height: 1.2,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            details,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
          ),
          Text(
            price,
            style: TextStyle(
              color: colors.onPrimaryContainer,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
