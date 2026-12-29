import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';

/// A photo with a round arrow button set into its cut-out lower right corner.
/// Fills the space it is given.
class NotchedPhoto extends StatelessWidget {
  const NotchedPhoto({
    super.key,
    required this.image,
    required this.label,
    required this.onTap,
    this.corner = 28,
    this.elevation = 0,
    this.buttonSize = 54,
    this.cacheHeight,
    this.background = const [],
    this.foreground = const [],
  });

  final String image;

  /// What the arrow button says to screen readers.
  final String label;
  final VoidCallback onTap;
  final double corner;
  final double elevation;
  final double buttonSize;

  /// See [Photo.cacheHeight].
  final int? cacheHeight;

  /// Drawn on the photo, under the tap effect.
  final List<Widget> background;

  /// Drawn on top, and can have buttons of its own.
  final List<Widget> foreground;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      PhysicalShape(
        clipper: _NotchClipper(notch: buttonSize + 8, corner: corner),
        clipBehavior: Clip.antiAlias,
        color: AppColors.navy,
        elevation: elevation,
        shadowColor: const Color(0x8004356D),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Photo(image, cacheHeight: cacheHeight),
            ...background,
            Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: onTap, excludeFromSemantics: true),
            ),
            ...foreground,
          ],
        ),
      ),
      _ArrowButton(label: label, onTap: onTap, size: buttonSize),
    ],
  );
}

/// The arrow button in the cut-out corner of a [Stack].
class _ArrowButton extends StatelessWidget {
  const _ArrowButton({
    required this.label,
    required this.onTap,
    required this.size,
  });

  final String label;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) => Positioned(
    right: 0,
    bottom: 0,
    width: size,
    height: size,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppGradients.raised,
      ),
      child: IconButton(
        tooltip: label,
        onPressed: onTap,
        color: Colors.white,
        padding: EdgeInsets.zero,
        icon: Icon(Icons.arrow_outward_rounded, size: size * 0.48),
      ),
    ),
  );
}

/// What the price covers, as overlapping round icons.
class IncludesIcons extends StatelessWidget {
  const IncludesIcons(this.labels, {super.key, this.size = 30});

  final List<String> labels;
  final double size;

  double get _step => size * 0.77;

  static IconData _icon(String label) => switch (label) {
    'Food' => Icons.restaurant_rounded,
    'Car' => Icons.directions_car_rounded,
    'Train Tickets' => Icons.train_rounded,
    'Flight' => Icons.flight_rounded,
    'Houseboat' => Icons.houseboat_rounded,
    _ => Icons.hotel_rounded,
  };

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Includes ${labels.join(', ')}',
    child: SizedBox(
      width: size + (labels.length - 1) * _step,
      height: size,
      child: Stack(
        children: [
          for (final (index, label) in labels.indexed)
            Positioned(
              left: index * _step,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: index.isEven ? AppColors.paleSky : AppColors.sky,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Icon(
                  _icon(label),
                  size: size * 0.53,
                  color: AppColors.navy,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// A rounded card with a rounded bite of [notch] pixels out of the lower right
/// corner.
class _NotchClipper extends CustomClipper<Path> {
  const _NotchClipper({required this.notch, required this.corner});

  final double notch;
  final double corner;

  @override
  Path getClip(Size size) {
    final corner = Radius.circular(this.corner);
    const edge = Radius.circular(18);
    final inner = Radius.circular(notch / 2);
    final right = size.width;
    final bottom = size.height;
    final x = right - notch;
    final y = bottom - notch;
    return Path()
      ..moveTo(corner.x, 0)
      ..lineTo(right - corner.x, 0)
      ..arcToPoint(Offset(right, corner.y), radius: corner)
      ..lineTo(right, y - edge.y)
      ..arcToPoint(Offset(right - edge.x, y), radius: edge)
      ..lineTo(x + inner.x, y)
      ..arcToPoint(Offset(x, y + inner.y), radius: inner, clockwise: false)
      ..lineTo(x, bottom - edge.y)
      ..arcToPoint(Offset(x - edge.x, bottom), radius: edge)
      ..lineTo(corner.x, bottom)
      ..arcToPoint(Offset(0, bottom - corner.y), radius: corner)
      ..lineTo(0, corner.y)
      ..arcToPoint(Offset(corner.x, 0), radius: corner)
      ..close();
  }

  @override
  bool shouldReclip(_NotchClipper old) =>
      old.notch != notch || old.corner != corner;
}
