import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';

/// Something to open: a sub-category, a destination, or a package or stay.
typedef BrowseEntry = ({
  String name,
  String? photo,
  IconData? icon,
  VoidCallback onTap,
});

int _cacheHeight(BuildContext context, double height) =>
    (height * MediaQuery.devicePixelRatioOf(context)).round();

/// The photo of a category on the lists page, smaller at each level.
double categoryPhotoSize(int level) => switch (level) {
  1 => 50,
  2 => 44,
  _ => 36,
};

/// A small photo or icon with its name below, three in a row or more, with
/// thin lines between them.
class BrowseGrid extends StatelessWidget {
  const BrowseGrid(this.entries, {super.key, this.photoSize = 62});

  final List<BrowseEntry> entries;
  final double photoSize;

  /// Light blue rising from the bottom of a photo, like the navy on the
  /// package tiles.
  static const _shade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x1A76C4F2), Color(0x4D3FA3DF), Color(0xB30071BA)],
    stops: [0, 0.5, 1],
  );

  @override
  Widget build(BuildContext context) {
    final line = BorderSide(color: Theme.of(context).dividerTheme.color!);
    return LayoutBuilder(
      builder: (context, constraints) {
        // The smallest leave room for one more in a row, unless the text is
        // large.
        final perTile = photoSize < 40
            ? MediaQuery.textScalerOf(context).scale(88)
            : 125.0;
        final columns = (constraints.maxWidth / perTile).floor().clamp(3, 8);
        return Column(
          children: [
            for (var row = 0; row < entries.length; row += columns)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = row; i < row + columns; i++)
                      Expanded(
                        child: i >= entries.length
                            ? const SizedBox.shrink()
                            : DecoratedBox(
                                decoration: BoxDecoration(
                                  border: Border(
                                    right:
                                        i == row + columns - 1 ||
                                            i == entries.length - 1
                                        ? BorderSide.none
                                        : line,
                                    bottom: row + columns < entries.length
                                        ? line
                                        : BorderSide.none,
                                  ),
                                ),
                                child: _tile(context, entries[i]),
                              ),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _tile(BuildContext context, BrowseEntry entry) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: entry.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 12),
            child: Column(
              spacing: 7,
              children: [
                Container(
                  width: photoSize,
                  height: photoSize,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(photoSize * 0.26),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x5976C4F2),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  foregroundDecoration: entry.photo == null
                      ? null
                      : BoxDecoration(
                          borderRadius: BorderRadius.circular(photoSize * 0.26),
                          gradient: _shade,
                        ),
                  child: switch (entry.photo) {
                    final photo? => Photo(
                      photo,
                      cacheHeight: _cacheHeight(context, 80),
                    ),
                    null => Icon(
                      entry.icon,
                      size: photoSize * 0.47,
                      color: colors.primary,
                    ),
                  },
                ),
                Text(
                  entry.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 12.5,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Large coloured cards, two in a row or more.
class BrowseCards extends StatelessWidget {
  const BrowseCards(this.entries, {super.key});

  final List<BrowseEntry> entries;

  static const _gap = 8.0;

  /// All dark enough at the bottom for a white name.
  static const _gradients = [
    [AppColors.lagoon, AppColors.navy],
    [AppColors.blue, AppColors.royalBlue],
    [AppColors.teal, AppColors.royalBlue],
    [AppColors.royalBlue, AppColors.navy],
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = (constraints.maxWidth / 170).floor().clamp(2, 4);
      final width = (constraints.maxWidth - _gap * (columns - 1)) / columns;
      return Wrap(
        spacing: _gap,
        runSpacing: _gap,
        children: [
          for (final (i, entry) in entries.indexed)
            SizedBox(
              width: width,
              child: _card(context, entry, _gradients[i % _gradients.length]),
            ),
        ],
      );
    },
  );

  Widget _card(BuildContext context, BrowseEntry entry, List<Color> shades) =>
      Semantics(
        button: true,
        child: Material(
          clipBehavior: Clip.antiAlias,
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: shades,
              ),
            ),
            child: InkWell(
              onTap: entry.onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 10, 6, 10),
                child: Column(
                  spacing: 7,
                  children: [
                    _RingedPhoto(entry.photo!, size: 60, badge: entry.icon),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        entry.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

/// A category or destination on a blue banner. Opens everything in it, or shows
/// and hides what is below when [isOpen] is given.
class BrowseBanner extends StatelessWidget {
  const BrowseBanner({
    super.key,
    required this.name,
    required this.count,
    required this.photo,
    this.onTap,
    this.icon,
    this.isOpen,
    this.photoSize = 56,
  });

  final String name;
  final String count;
  final String photo;
  final IconData? icon;

  /// Null on the page of the category itself.
  final VoidCallback? onTap;
  final bool? isOpen;
  final double photoSize;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    expanded: isOpen,
    child: Material(
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        decoration: const BoxDecoration(gradient: AppGradients.hero),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                _RingedPhoto(photo, size: photoSize, badge: icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          height: 1.2,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        count,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                if (onTap != null)
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: AnimatedRotation(
                      // Points down while open.
                      turns: isOpen ?? false ? 0.25 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// A round photo in a white ring, with a small icon on its edge.
class _RingedPhoto extends StatelessWidget {
  const _RingedPhoto(this.photo, {required this.size, this.badge});

  final String photo;
  final double size;
  final IconData? badge;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size + 6,
    height: size,
    child: Stack(
      children: [
        Container(
          width: size,
          height: size,
          padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: ClipOval(
            child: Photo(photo, cacheHeight: _cacheHeight(context, 90)),
          ),
        ),
        if (badge != null)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * 0.42,
              height: size * 0.42,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(badge, size: size * 0.26, color: AppColors.blue),
            ),
          ),
      ],
    ),
  );
}
