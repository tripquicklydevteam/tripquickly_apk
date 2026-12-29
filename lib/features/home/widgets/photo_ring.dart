import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/home/widgets/holiday_packages.dart';
import 'package:tripquickly/features/listings/screens/listings_screen.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';

/// A photo in the ring, and what it opens.
typedef RingPhoto = ({Listing listing, String image});

/// Leaning photos of packages, hotels or homestays that circle round a button
/// for all of them. The ring turns slowly by itself, or with a finger.
class PhotoRing extends StatefulWidget {
  const PhotoRing._({
    super.key,
    required this.name,
    required this.icon,
    required this.photos,
    required this.allScreen,
  });

  PhotoRing.packages(PackageType type, {Key? key})
    : this._(
        key: key,
        name: switch (type) {
          PackageType.group => 'Group Packages',
          PackageType.personal => 'Personal Packages',
        },
        icon: TravelCategory.packages.icon,
        photos: photosOf(Catalog.packagesOf(type)),
        allScreen: ListingsScreen(type: type),
      );

  PhotoRing.stays(TravelCategory category, ListingKind kind, {Key? key})
    : this._(
        key: key,
        name: kind == ListingKind.hotel ? 'Hotels' : 'Homestays',
        icon: category.icon,
        photos: photosOf(Catalog.staysOf(kind)),
        allScreen: category.allScreen,
      );

  static const count = 8;

  final String name;
  final IconData icon;
  final List<RingPhoto> photos;
  final Widget allScreen;

  /// Different photos from different places. When there are too few main
  /// photos, the others of the same listings follow.
  static List<RingPhoto> photosOf(Iterable<Listing> all) {
    final listings = mixedByPlace(all).toList();
    final seen = <String>{};
    return [
      for (final listing in listings) (listing: listing, image: listing.image),
      for (final listing in listings.reversed)
        for (final image in listing.images.skip(1))
          // The theme photos are not of the place itself.
          if (!image.contains('/theme_')) (listing: listing, image: image),
    ].where((photo) => seen.add(photo.image)).take(count).toList();
  }

  @override
  State<PhotoRing> createState() => _PhotoRingState();
}

class _PhotoRingState extends State<PhotoRing>
    with SingleTickerProviderStateMixin {
  /// How far the ring has turned, in radians. It has no end.
  late final _turn = AnimationController.unbounded(vsync: this);

  /// Which way a swipe turns the ring: 1 above its middle and -1 below.
  double _side = 1;

  bool _isHeld = false;

  bool get _isStill =>
      MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.accessibleNavigationOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isStill) {
      _turn.stop();
    } else if (!_isHeld && !_turn.isAnimating) {
      _letGo(0);
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  /// Carries on at [speed], in radians a second, and slows to the usual pace.
  void _letGo(double speed) {
    _isHeld = false;
    if (!_isStill) _turn.animateWith(_Spin(_turn.value, speed));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 24, 8, 24),
      child: Column(
        children: [
          Semantics(
            header: true,
            child: Text(
              'Explore ${widget.name}',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onPrimaryContainer,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Swipe to turn, tap a photo to open',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) =>
                _ring(math.min(constraints.maxWidth, 480)),
          ),
        ],
      ),
    );
  }

  Widget _ring(double side) {
    final tile = side * 0.215;
    // Leaves room for the corners of a leaning photo.
    final radius = side / 2 - tile * 0.62;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (drag) {
        _isHeld = true;
        _turn.stop();
        _side = drag.localPosition.dy < side / 2 ? 1 : -1;
      },
      onHorizontalDragUpdate: (drag) =>
          _turn.value += _side * drag.primaryDelta! / radius,
      onHorizontalDragCancel: () => _letGo(0),
      onHorizontalDragEnd: (drag) => _letGo(
        (_side * (drag.primaryVelocity ?? 0) / radius).clamp(-7.0, 7.0),
      ),
      child: SizedBox.square(
        dimension: side,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: Flow(
                clipBehavior: Clip.none,
                delegate: _RingDelegate(_turn, tile: tile, radius: radius),
                children: [for (final photo in widget.photos) RingTile(photo)],
              ),
            ),
            _middle(side),
          ],
        ),
      ),
    );
  }

  Widget _middle(double side) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    void open() => context.open<void>(widget.allScreen);
    return SizedBox(
      width: side * 0.4,
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              SizedBox.square(
                dimension: side * 0.2,
                child: Material(
                  color: theme.cardTheme.color,
                  elevation: isDark ? 0 : 3,
                  shadowColor: const Color(0x66021F40),
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedSuperellipseBorder(
                    borderRadius: BorderRadius.circular(side * 0.065),
                    side: BorderSide(
                      color: isDark ? AppColors.nightBorder : AppColors.sky,
                      width: 1.5,
                    ),
                  ),
                  child: InkWell(
                    onTap: open,
                    child: Icon(
                      widget.icon,
                      size: side * 0.095,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: open,
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.2,
                  child: Text(
                    'View all ${widget.name}',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontSize: 13.5,
                      height: 1.25,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Turns on without an end. A faster start slows down to [_pace].
class _Spin extends Simulation {
  _Spin(this._start, this._speed);

  /// Once round in 50 seconds.
  static const _pace = 2 * math.pi / 50;
  static const _drag = 2.2;

  final double _start;
  final double _speed;

  @override
  double x(double time) =>
      _start +
      _pace * time +
      (_speed - _pace) * (1 - math.exp(-_drag * time)) / _drag;

  @override
  double dx(double time) => _pace + (_speed - _pace) * math.exp(-_drag * time);

  @override
  bool isDone(double time) => false;
}

/// Places the photos evenly round the middle, each leaning its own way.
class _RingDelegate extends FlowDelegate {
  _RingDelegate(this.turn, {required this.tile, required this.radius})
    : super(repaint: turn);

  /// In radians. Small enough for the names to be read.
  static const _leans = [0.1, -0.2, 0.22, -0.12, 0.18, -0.24, 0.12, -0.16];

  final Animation<double> turn;
  final double tile;
  final double radius;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      BoxConstraints.tight(Size.square(tile));

  @override
  void paintChildren(FlowPaintingContext context) {
    final middle = context.size.center(Offset.zero);
    for (var i = 0; i < context.childCount; i++) {
      final angle =
          turn.value + 2 * math.pi * i / context.childCount - math.pi / 2;
      final at = middle + Offset.fromDirection(angle, radius);
      context.paintChild(
        i,
        transform: Matrix4.translationValues(at.dx, at.dy, 0)
          ..rotateZ(_leans[i % _leans.length])
          ..multiply(Matrix4.translationValues(-tile / 2, -tile / 2, 0)),
      );
    }
  }

  @override
  bool shouldRepaint(_RingDelegate old) =>
      old.turn != turn || old.tile != tile || old.radius != radius;

  @override
  bool shouldRelayout(_RingDelegate old) => old.tile != tile;
}

class RingTile extends StatelessWidget {
  const RingTile(this.photo, {super.key});

  final RingPhoto photo;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = constraints.maxWidth;
      return Material(
        elevation: 4,
        shadowColor: const Color(0x99021F40),
        clipBehavior: Clip.antiAlias,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(side * 0.36),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Photo(
              photo.image,
              cacheHeight: (120 * MediaQuery.devicePixelRatioOf(context))
                  .round(),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(0, -0.1),
                  end: Alignment.bottomCenter,
                  colors: [Color(0x0004356D), Color(0xE604356D)],
                ),
              ),
            ),
            Positioned(
              left: side * 0.13,
              right: side * 0.13,
              bottom: side * 0.09,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  photo.listing.destination,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: side * 0.155,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: Semantics(
                button: true,
                label: 'Open ${photo.listing.title}',
                child: InkWell(
                  onTap: () => openListing(context, photo.listing),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
