import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';
import 'package:tripquickly/shared/widgets/notched_photo.dart';

/// Packages, hotels or homestays as a stack of large cards. The next ones show
/// their edge on the left. A swipe to the right takes the front card away and
/// a swipe to the left brings it back, round and round.
class DealDeck extends StatefulWidget {
  const DealDeck({
    super.key,
    required this.title,
    required this.listings,
    required this.onViewAll,
  });

  final String title;
  final List<Listing> listings;
  final VoidCallback onViewAll;

  @override
  State<DealDeck> createState() => _DealDeckState();
}

class _DealDeckState extends State<DealDeck>
    with SingleTickerProviderStateMixin {
  /// How much of each card behind can be seen.
  static const _edge = 22.0;
  static const _behind = 2;
  static final _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 130,
  );

  /// Which card is in front. It has no end, and is between two whole numbers
  /// while moving.
  late final _front = AnimationController.unbounded(vsync: this);

  int _swipedFrom = 0;

  @override
  void dispose() {
    _front.dispose();
    super.dispose();
  }

  void _goTo(int card, {double speed = 0}) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _front.value = card.toDouble();
      return;
    }
    _front.animateWith(
      SpringSimulation(
        _spring,
        _front.value,
        card.toDouble(),
        speed,
        snapToEnd: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 752),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionTitle(
              widget.title,
              action: 'View all',
              onAction: widget.onViewAll,
            ),
          ),
          Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: LayoutBuilder(
                builder: (context, constraints) => _deck(constraints.maxWidth),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    ),
  );

  Widget _deck(double width) {
    final behind = math.min(_behind, widget.listings.length - 1);
    final card = Size(
      width - 32 - behind * _edge,
      math.max(330, (width - 32) * 0.98),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (_) {
        _front.stop();
        _swipedFrom = _front.value.round();
      },
      onHorizontalDragUpdate: (drag) =>
          _front.value += drag.primaryDelta! / card.width,
      onHorizontalDragCancel: () => _goTo(_front.value.round()),
      onHorizontalDragEnd: (drag) {
        final speed = drag.primaryVelocity ?? 0;
        final nearest = _front.value.round();
        // A short, quick swipe still moves on by one card.
        final isFlick = nearest == _swipedFrom && speed.abs() > 200;
        _goTo(
          isFlick ? nearest + speed.sign.toInt() : nearest,
          speed: (speed / card.width).clamp(-8, 8),
        );
      },
      child: ClipRect(
        clipper: const _SidesOnly(),
        child: SizedBox(
          height: card.height,
          child: AnimatedBuilder(
            animation: _front,
            builder: (context, _) {
              final front = _front.value;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // The one furthest behind is drawn first.
                  for (
                    var i = (front + behind + 0.99).floor();
                    i >= front.floor();
                    i--
                  )
                    _placed(i, i - front, card, behind),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// [depth] is 0 in front, 1 for the next card, and below 0 for one leaving
  /// to the right.
  Widget _placed(int index, double depth, Size size, int behind) {
    final back = math.max(0.0, depth);
    final gone = math.max(0.0, -depth);
    final isFront = depth.abs() < 0.5;
    final listing = widget.listings[index % widget.listings.length];
    return Positioned(
      key: ValueKey(index),
      left:
          16 +
          (behind - math.min(back, behind)) * _edge +
          gone * (size.width + 40),
      top: 0,
      width: size.width,
      height: size.height,
      child: Opacity(
        // A new card appears behind the last one.
        opacity: (behind + 1 - back).clamp(0, 1),
        child: Transform.rotate(
          angle: gone * 0.08,
          child: Transform.scale(
            alignment: Alignment.centerLeft,
            scale: 1 - 0.08 * back,
            child: ExcludeSemantics(
              excluding: !isFront,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DealCard(listing, cover: back.clamp(0, 1)),
                  if (!isFront)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _goTo(index),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cuts off the cards that leave, but not the shadows above and below.
class _SidesOnly extends CustomClipper<Rect> {
  const _SidesOnly();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, -60, size.width, size.height + 60);

  @override
  bool shouldReclip(_SidesOnly old) => false;
}

/// A photo with the name and price on top, and the buttons at the bottom.
class DealCard extends StatelessWidget {
  const DealCard(this.listing, {super.key, this.cover = 0});

  final Listing listing;

  /// From 0 in front to 1 behind another card, where only a handle shows.
  final double cover;

  @override
  Widget build(BuildContext context) {
    void open() => openListing(context, listing);
    return Material(
      color: AppColors.navy,
      elevation: 6,
      shadowColor: const Color(0x99021F40),
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Photo(
            listing.image,
            cacheHeight: (480 * MediaQuery.devicePixelRatioOf(context)).round(),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, 0.5, 0.68, 1],
                colors: [
                  Color(0xF0032A57),
                  Color(0x73032A57),
                  Color(0x26032A57),
                  Color(0xB3032A57),
                ],
              ),
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: InkWell(onTap: open, excludeFromSemantics: true),
          ),
          if (cover < 1)
            Opacity(
              opacity: 1 - cover,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: IgnorePointer(child: _details())),
                    const SizedBox(height: 10),
                    _buttons(open),
                  ],
                ),
              ),
            ),
          if (cover > 0)
            Positioned(
              left: 8,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  width: 4,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9 * cover),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _details() {
    final item = listing;
    const small = TextStyle(
      color: Colors.white,
      fontSize: 14.5,
      fontWeight: FontWeight.w700,
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              height: 1.15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            switch (item) {
              TourPackage() =>
                '${item.destination} • ${plural(item.days, 'day')}',
              Stay() => item.area,
            },
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: small,
          ),
          const SizedBox(height: 12),
          _shrunk(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.discountPercent > 0)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      Text(
                        '₹ ${item.oldPrice.grouped}',
                        semanticsLabel: 'was ${item.oldPrice.rupees}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: AppColors.sale,
                          decorationThickness: 2,
                        ),
                      ),
                      SaleBadge(item.discountPercent),
                    ],
                  ),
                Text.rich(
                  TextSpan(
                    text: '₹ ${item.price.grouped}',
                    children: [
                      if (item is Stay)
                        const TextSpan(text: ' / night', style: small),
                    ],
                  ),
                  semanticsLabel: '${item.price.rupees} ${item.priceUnit}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    height: 1.3,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          switch (item) {
            TourPackage() => IncludesIcons(item.includes),
            Stay(:final rating?) => Row(
              spacing: 5,
              children: [
                const Icon(Icons.star_rounded, size: 20, color: AppColors.cyan),
                Flexible(
                  child: Text(
                    '$rating (${item.reviewsLabel})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: small,
                  ),
                ),
              ],
            ),
            Stay() => Text(
              item.amenities.take(3).join(', '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: small,
            ),
          },
        ],
      ),
    );
  }

  /// Made smaller when there is no room.
  static Widget _shrunk(Widget child) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: child,
  );

  Widget _buttons(VoidCallback open) => Row(
    spacing: 10,
    children: [
      Expanded(
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.navy,
            minimumSize: const Size(0, 50),
            shape: const StadiumBorder(),
            textStyle: const TextStyle(
              fontFamily: 'Lato',
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          onPressed: open,
          child: Text(
            listing is TourPackage ? 'View Package' : 'View Rooms',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
      WishButton(listing, size: 50),
    ],
  );
}
