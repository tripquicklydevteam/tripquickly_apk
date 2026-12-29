import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';

/// A glowing blue tile that slides behind the open tab, with a small pointer
/// towards what is inside it.
class TileHighlight extends Decoration {
  const TileHighlight({
    this.insets = const EdgeInsets.fromLTRB(6, 4, 6, 20),
    this.corner = 22,
  });

  /// Around the tile, for its glow and pointer.
  final EdgeInsets insets;
  final double corner;

  /// Of a whole category tab, with the usual [insets].
  static const height = 116.0;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _TileHighlightPainter(this);
}

class _TileHighlightPainter extends BoxPainter {
  const _TileHighlightPainter(this.highlight);

  final TileHighlight highlight;

  static const _pointer = 8.0;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final tile = highlight.insets.deflateRect(offset & configuration.size!);
    final corner = highlight.corner;
    final middle = tile.center.dx;
    final pointer = Path()
      ..moveTo(middle - 11, tile.bottom - 2)
      ..quadraticBezierTo(
        middle - 4,
        tile.bottom,
        middle - 2,
        tile.bottom + _pointer - 2,
      )
      ..quadraticBezierTo(
        middle,
        tile.bottom + _pointer,
        middle + 2,
        tile.bottom + _pointer - 2,
      )
      ..quadraticBezierTo(middle + 4, tile.bottom, middle + 11, tile.bottom - 2)
      ..close();
    final path = Path.combine(
      PathOperation.union,
      Path()..addRRect(RRect.fromRectAndRadius(tile, Radius.circular(corner))),
      pointer,
    );
    canvas
      ..drawPath(
        path.shift(const Offset(0, 5)),
        Paint()
          ..color = AppColors.blue.withValues(alpha: 0.38)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      )
      ..drawPath(
        path,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.lagoon, AppColors.blue, AppColors.navy],
          ).createShader(tile),
      )
      // A soft shine along the edge.
      ..drawRRect(
        RRect.fromRectAndRadius(
          tile.deflate(0.75),
          Radius.circular(corner - 0.75),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x99FFFFFF), Color(0x00FFFFFF)],
          ).createShader(tile),
      );
  }
}
