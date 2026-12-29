import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/listings/screens/listings_screen.dart';
import 'package:tripquickly/features/listings/widgets/view_switch.dart';
import 'package:tripquickly/features/destinations/screens/destination_detail_screen.dart';
import 'package:tripquickly/features/destinations/screens/destination_listing_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';

/// Destinations fanned out like photos: one in front, with its neighbours
/// leaning away behind it. They slide by themselves or with a finger, round and
/// round.
class TopDestinations extends StatefulWidget {
  const TopDestinations._({
    super.key,
    required this.category,
    required this.places,
    required this.linesOf,
    required this.onOpen,
    this.type = PackageType.group,
  });

  /// Places with packages of [type].
  TopDestinations.packages(PackageType type, {Key? key})
    : this._(
        key: key,
        category: TravelCategory.packages,
        type: type,
        places: placesOf(type),
        linesOf: (place) {
          bool isHere(Listing item) => item.destination == place.name;
          final packages = Catalog.packagesOf(type).where(isHere).length;
          final stays = Catalog.stays.where(isHere).length;
          return [
            if (packages > 0) plural(packages, 'package'),
            if (stays > 0) plural(stays, 'stay'),
          ];
        },
        onOpen: (context, place) => context.open<void>(
          DestinationDetailScreen(destination: place, type: type),
        ),
      );

  /// Places with hotels or homestays.
  TopDestinations.stays(TravelCategory category, {Key? key})
    : this._(
        key: key,
        category: category,
        places: category.places,
        linesOf: (place) {
          final (count, price) = category.offerIn(place);
          return [count, price.replaceAll(' / night', '')];
        },
        onOpen: (context, place) => context.open<void>(
          DestinationListingScreen(category: category, place: place),
        ),
      );

  final TravelCategory category;

  /// For packages only.
  final PackageType type;
  final List<Destination> places;

  /// The small lines under the name of a place.
  final List<String> Function(Destination place) linesOf;
  final void Function(BuildContext context, Destination place) onOpen;

  /// Those with packages of [type].
  static List<Destination> placesOf(PackageType type) => [
    for (final place in Catalog.destinations)
      if (Catalog.packagesOf(type).any((p) => p.destination == place.name))
        place,
  ];

  @override
  State<TopDestinations> createState() => _TopDestinationsState();
}

class _TopDestinationsState extends State<TopDestinations>
    with SingleTickerProviderStateMixin {
  static const _lean = 0.24;
  static const _pause = Duration(seconds: 4);
  static final _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 110,
  );

  late final _places = widget.places;

  /// Which card is in front. It has no end, and is between two whole numbers
  /// while moving.
  late final _front = AnimationController.unbounded(vsync: this);

  /// The card in front when a swipe began.
  int _swipedFrom = 0;

  Timer? _next;

  @override
  void dispose() {
    _next?.cancel();
    _front.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _waitForNext();
  }

  /// Slides on by itself after a pause, unless motion would be in the way.
  void _waitForNext() {
    _next?.cancel();
    if (MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context)) {
      return;
    }
    _next = Timer(_pause, () {
      // Waits here while the page is hidden, as its animations are paused.
      _front
          .animateTo(
            _front.value.round() + 1,
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeInOutCubic,
          )
          .then((_) => _waitForNext());
    });
  }

  /// Glides to [card], carrying on at the speed of the finger, in cards a
  /// second.
  void _goTo(int card, {double speed = 0}) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _front.value = card.toDouble();
      return;
    }
    _front
        .animateWith(
          SpringSimulation(
            _spring,
            _front.value,
            card.toDouble(),
            speed,
            snapToEnd: true,
          ),
        )
        .then((_) => _waitForNext());
  }

  void _tap(int card) {
    if (card == _front.value.round()) {
      widget.onOpen(context, _places[card % _places.length]);
    } else {
      _next?.cancel();
      _goTo(card);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: Text(
          'Top Destinations',
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onPrimaryContainer,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      const SizedBox(height: 16),
      LayoutBuilder(
        builder: (context, constraints) => _fan(constraints.maxWidth),
      ),
      Center(
        heightFactor: 1,
        child: TextButton(
          onPressed: () => context.open<void>(
            ListingsScreen(
              category: widget.category,
              type: widget.type,
              view: ListingsView.destinations,
            ),
          ),
          child: const Text('View all destinations'),
        ),
      ),
    ],
  );

  Widget _fan(double width) {
    final card = Size(
      math.min(width * 0.43, 280).floorToDouble(),
      math.min(width * 0.54, 300).floorToDouble(),
    );
    // How far a leaning card reaches to each side of its middle.
    final reach =
        (card.width * math.cos(_lean) + card.height * math.sin(_lean)) / 2;
    final step = math.min(card.width * 0.78, width / 2 - reach + 22);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (_) {
        _next?.cancel();
        _front.stop();
        _swipedFrom = _front.value.round();
      },
      onHorizontalDragUpdate: (drag) =>
          _front.value -= drag.primaryDelta! / step,
      onHorizontalDragCancel: () => _goTo(_front.value.round()),
      onHorizontalDragEnd: (drag) {
        final speed = drag.primaryVelocity ?? 0;
        final nearest = _front.value.round();
        // A short, quick swipe still moves on by one card.
        final isFlick = nearest == _swipedFrom && speed.abs() > 200;
        _goTo(
          isFlick ? nearest - speed.sign.toInt() : nearest,
          speed: (-speed / step).clamp(-8, 8),
        );
      },
      child: SizedBox(
        height: card.height + 52,
        child: ClipRect(
          clipper: const _SidesOnly(),
          child: AnimatedBuilder(
            animation: _front,
            builder: (context, _) {
              final front = _front.value;
              final cards =
                  [
                      for (
                        var i = front.floor() - 1;
                        i <= front.floor() + 2;
                        i++
                      )
                        if ((i - front).abs() < 1.99) i,
                    ]
                    // The nearest is drawn last, on top.
                    ..sort(
                      (a, b) => (b - front).abs().compareTo((a - front).abs()),
                    );
              return Stack(
                alignment: Alignment.topCenter,
                clipBehavior: Clip.none,
                children: [
                  for (final i in cards)
                    KeyedSubtree(
                      key: ValueKey(i),
                      child: _placed(i, i - front, card, step),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// [offset] is 0 in front, -1 on the left and 1 on the right.
  Widget _placed(int index, double offset, Size size, double step) {
    final side = offset.clamp(-1.0, 1.0);
    // Two cards changing places move apart, so neither jumps over the other.
    final apart = math.sin(side * math.pi) * (size.width - step) * 0.3;
    return Transform.translate(
      offset: Offset(side * step + apart, side.abs() * 18),
      child: Transform.rotate(
        angle: side * _lean,
        child: Opacity(
          // Beyond the sides, cards fade behind the ones there.
          opacity: (2 - offset.abs()).clamp(0, 1),
          child: SizedBox.fromSize(
            size: size,
            child: TopDestinationCard(
              _places[index % _places.length],
              lines: widget.linesOf(_places[index % _places.length]),
              side: side,
              onTap: () => _tap(index),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cuts off what leans over the edges of the screen, but not the shadows
/// above and below.
class _SidesOnly extends CustomClipper<Rect> {
  const _SidesOnly();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, -60, size.width, size.height + 60);

  @override
  bool shouldReclip(_SidesOnly old) => false;
}

class TopDestinationCard extends StatelessWidget {
  const TopDestinationCard(
    this.place, {
    super.key,
    required this.lines,
    required this.side,
    required this.onTap,
  });

  final Destination place;
  final List<String> lines;

  /// From -1 on the left, through 0 in front, to 1 on the right.
  final double side;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // The right card keeps its text away from the card in front.
    final toRight = math.max(0.0, side);
    final align = Alignment(-1 + 2 * toRight, 1);
    final small = TextStyle(
      color: Colors.white,
      fontSize: 13 - side.abs(),
      height: 1.35,
      fontWeight: FontWeight.w700,
    );
    return Material(
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      elevation: 8 - 4 * side.abs(),
      shadowColor: const Color(0xB3021F40),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Photo(place.image),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(0, -0.1),
                end: Alignment.bottomCenter,
                colors: [Color(0x0004356D), Color(0xE604356D)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Align(
              alignment: align,
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: toRight > 0.5
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20 - 4 * side.abs(),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    for (final line in lines) Text(line, style: small),
                  ],
                ),
              ),
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: Semantics(button: true, child: InkWell(onTap: onTap)),
          ),
        ],
      ),
    );
  }
}
