import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';

/// Large photo cards. The one in the middle stands out, with its neighbours
/// peeking in at the sides.
class RecommendedCarousel extends StatefulWidget {
  const RecommendedCarousel(this.listings, {super.key});

  final List<Listing> listings;

  @override
  State<RecommendedCarousel> createState() => _RecommendedCarouselState();
}

class _RecommendedCarouselState extends State<RecommendedCarousel> {
  static const _cardWidth = 224.0;

  /// Starts on the second card, so there is one on each side.
  PageController _pages = PageController(initialPage: 1);

  /// Keeps the cards the same size however wide the screen is.
  void _fit(double width) {
    final fraction = (_cardWidth / width).clamp(0.1, 0.72);
    if (_pages.viewportFraction == fraction) return;
    final old = _pages;
    _pages = PageController(
      initialPage: old.hasClients ? old.page!.round() : old.initialPage,
      viewportFraction: fraction,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  double get _page => _pages.hasClients && _pages.position.hasContentDimensions
      ? _pages.page!
      : _pages.initialPage.toDouble();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _fit(constraints.maxWidth);
      return SizedBox(
        height: 270,
        child: PageView.builder(
          controller: _pages,
          itemCount: widget.listings.length,
          itemBuilder: (context, index) => AnimatedBuilder(
            animation: _pages,
            builder: (context, child) {
              final distance = math.min(1, (_page - index).abs());
              return Transform.scale(scale: 1 - 0.14 * distance, child: child);
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(5, 4, 5, 14),
              child: _Card(widget.listings[index]),
            ),
          ),
        ),
      );
    },
  );
}

class _Card extends StatelessWidget {
  const _Card(this.listing);

  final Listing listing;

  @override
  Widget build(BuildContext context) => Material(
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    elevation: 5,
    shadowColor: const Color(0x8004356D),
    child: Stack(
      fit: StackFit.expand,
      children: [
        Photo(listing.image),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(0, -0.1),
              end: Alignment.bottomCenter,
              colors: [Color(0x0004356D), Color(0xF004356D)],
            ),
          ),
        ),
        Positioned(
          left: 14,
          right: 14,
          bottom: 14,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                listing.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    size: 16,
                    color: AppColors.cyan,
                  ),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      listing.destination,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                  _fact(),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${listing.price.rupees} ${listing.priceUnit}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.cyan,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        Material(
          type: MaterialType.transparency,
          child: Semantics(
            button: true,
            child: InkWell(onTap: () => openListing(context, listing)),
          ),
        ),
        Positioned(right: 6, top: 6, child: WishButton(listing)),
      ],
    ),
  );

  /// The rating of a hotel, or the length of a tour, which has no rating.
  Widget _fact() {
    final item = listing;
    const style = TextStyle(
      color: Colors.white,
      fontSize: 13,
      fontWeight: FontWeight.w700,
    );
    return switch (item) {
      TourPackage() => Text(item.duration, style: style),
      Stay(:final rating?) => Row(
        children: [
          const Icon(Icons.star_rounded, size: 16, color: AppColors.cyan),
          const SizedBox(width: 2),
          Text('$rating', semanticsLabel: 'Rated $rating', style: style),
        ],
      ),
      Stay() => const SizedBox.shrink(),
    };
  }
}
