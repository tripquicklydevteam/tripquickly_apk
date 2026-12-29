import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/destinations/data/place_tree.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';

/// Places as photos, smaller at each level: two, three or four in a row, and
/// twice as many on tablets.
class PlaceTiles extends StatelessWidget {
  const PlaceTiles(
    this.places, {
    super.key,
    required this.onOpen,
    this.showsParents = false,
  });

  final List<PlaceNode> places;
  final ValueChanged<PlaceNode> onOpen;

  /// For places of different levels together.
  final bool showsParents;

  @override
  Widget build(BuildContext context) {
    // Places of different levels together are all as large.
    final level = showsParents || places.isEmpty ? 1 : places.first.level;
    return LevelGrid(
      level: level,
      children: [
        for (final place in places)
          PlaceTile(
            place,
            size: level,
            showsParents: showsParents,
            onTap: () => onOpen(place),
          ),
      ],
    );
  }
}

/// Photo tiles, smaller at each level: two, three or four in a row, and twice
/// as many on tablets.
class LevelGrid extends StatelessWidget {
  const LevelGrid({super.key, required this.level, required this.children});

  static const _gap = 10.0;

  final int level;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final (inRow, shape) = switch (level) {
        1 => (2, 1.1),
        2 => (3, 0.95),
        // Four would be too narrow to read on the smallest phones.
        _ => width < 340 ? (3, 1.0) : (4, 0.95),
      };
      final columns = width >= 600 ? inRow * 2 : inRow;
      final column = (width - _gap * (columns - 1)) / columns;
      return Wrap(
        spacing: _gap,
        runSpacing: _gap,
        children: [
          for (final child in children)
            SizedBox(
              // Level 3 stays narrower than level 2 when it has as many.
              width: level > 2 ? min(column, 84) : column,
              child: AspectRatio(aspectRatio: shape, child: child),
            ),
        ],
      );
    },
  );
}

/// A photo with the name of the place and how much there is over it, as in Top
/// Destinations. The number at the top is of the places inside.
class PlaceTile extends StatelessWidget {
  const PlaceTile(
    this.place, {
    super.key,
    this.onTap,
    this.size = 1,
    this.showsParents = false,
  });

  final PlaceNode place;

  /// The level the text is sized for, 1 being the largest.
  final int size;

  /// Null for the picture of a place that is already open.
  final VoidCallback? onTap;
  final bool showsParents;

  @override
  Widget build(BuildContext context) => PhotoLabelTile(
    image: place.image,
    name: place.name,
    lines: [
      if (showsParents && place.parents.isNotEmpty) 'in ${place.within}',
      ...place.lines,
    ],
    size: size,
    inside: place.children.length,
    onTap: onTap,
  );
}

/// A photo with a name and a few short lines over it.
class PhotoLabelTile extends StatelessWidget {
  const PhotoLabelTile({
    super.key,
    required this.image,
    required this.name,
    this.lines = const [],
    this.size = 1,
    this.inside = 0,
    this.onTap,
  });

  final String image;
  final String name;
  final List<String> lines;

  /// See [PlaceTile.size].
  final int size;

  /// How many places are in this one.
  final int inside;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (title, line, edge, corner) = switch (size) {
      1 => (19.0, 13.0, 12.0, 16.0),
      2 => (15.0, 12.0, 9.0, 14.0),
      _ => (13.0, 11.0, 7.0, 12.0),
    };
    return Material(
      borderRadius: BorderRadius.circular(corner),
      clipBehavior: Clip.antiAlias,
      elevation: 5,
      shadowColor: const Color(0x99021F40),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Photo(
            image,
            cacheHeight: (300 * MediaQuery.devicePixelRatioOf(context)).round(),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                // The text covers more of a small photo.
                begin: Alignment(0, size == 1 ? -0.2 : -0.9),
                end: size == 1
                    ? Alignment.bottomCenter
                    : const Alignment(0, 0.6),
                colors: const [Color(0x0004356D), Color(0xE604356D)],
              ),
            ),
          ),
          Positioned(
            left: edge,
            right: edge,
            bottom: edge - 2,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _line(name, title, FontWeight.w900),
                  for (final text in lines) _line(text, line, FontWeight.w700),
                ],
              ),
            ),
          ),
          if (onTap != null) ...[
            if (inside > 0)
              Positioned(
                top: edge - 3,
                right: edge - 3,
                child: _inside(inside),
              ),
            Material(
              type: MaterialType.transparency,
              child: Semantics(button: true, child: InkWell(onTap: onTap)),
            ),
          ],
        ],
      ),
    );
  }

  /// Made smaller when there is no room.
  Widget _line(String text, double size, FontWeight weight) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      softWrap: false,
      style: TextStyle(
        color: Colors.white,
        fontSize: size,
        height: 1.35,
        fontWeight: weight,
      ),
    ),
  );

  Widget _inside(int count) => Container(
    padding: const EdgeInsets.fromLTRB(5, 2, 7, 2),
    decoration: BoxDecoration(
      color: const Color(0xE6FFFFFF),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        const Icon(Icons.place_rounded, size: 13, color: AppColors.blue),
        Text(
          '$count',
          semanticsLabel: '$count places inside',
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );
}
