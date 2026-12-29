import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/shared/widgets/app_lottie.dart';
import 'package:tripquickly/shared/widgets/sliding_pages.dart';
import 'package:tripquickly/shared/widgets/travel_backdrop.dart';

/// The four things to book as folder tabs, each with its picture and name. The
/// open one is part of the blue panel below, which holds [child]. Changing tab
/// makes its shape glide over to the other.
class ServiceTabs extends StatefulWidget {
  const ServiceTabs({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.child,
    this.categories = TravelCategory.values,
    this.maxPicture = 52,
  });

  /// The width of the tabs, and of what is on the page, on tablets.
  static const maxWidth = 752.0;

  final List<TravelCategory> categories;

  /// The largest size of the pictures.
  final double maxPicture;
  final TravelCategory selected;
  final ValueChanged<TravelCategory> onSelect;
  final Widget child;

  @override
  State<ServiceTabs> createState() => _ServiceTabsState();
}

class _ServiceTabsState extends State<ServiceTabs>
    with SingleTickerProviderStateMixin {
  int get _open => widget.categories.indexOf(widget.selected);

  /// Where the blue shape is: the index of a category, or between two
  /// while changing.
  late final _position = AnimationController(
    vsync: this,
    upperBound: widget.categories.length - 1,
    value: _open.toDouble(),
  );

  @override
  void didUpdateWidget(ServiceTabs old) {
    super.didUpdateWidget(old);
    if (old.selected == widget.selected) return;
    final goal = _open.toDouble();
    if (MediaQuery.disableAnimationsOf(context)) {
      _position.value = goal;
    } else {
      _position.animateTo(
        goal,
        duration: SlidingPages.duration,
        curve: SlidingPages.curve,
      );
    }
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width =
          math.min(constraints.maxWidth, ServiceTabs.maxWidth) /
          widget.categories.length;
      final picture = math.min(width * 0.42, widget.maxPicture).roundToDouble();
      // Room for the picture and the name.
      final height = picture + (picture >= 50 ? 38 : 31);
      return CustomPaint(
        painter: _PanelPainter(
          _position,
          count: widget.categories.length,
          tab: Size(width, height),
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: TravelScenery(hasPlane: false)),
            Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: ServiceTabs.maxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: height,
                      child: Row(
                        children: [
                          for (final (i, category) in widget.categories.indexed)
                            Expanded(
                              child: ServiceTab(
                                category: category,
                                index: i,
                                isOpen: category == widget.selected,
                                position: _position,
                                pictureSize: picture,
                                onTap: () => widget.onSelect(category),
                              ),
                            ),
                        ],
                      ),
                    ),
                    widget.child,
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// The picture and name on one tab.
class ServiceTab extends StatelessWidget {
  const ServiceTab({
    super.key,
    required this.category,
    required this.index,
    required this.isOpen,
    required this.position,
    required this.pictureSize,
    required this.onTap,
  });

  final TravelCategory category;

  /// Its place in the row.
  final int index;
  final bool isOpen;

  /// Which tab the blue shape is at.
  final Animation<double> position;
  final double pictureSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: isOpen,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedBuilder(
        animation: position,
        builder: (context, _) {
          final away = (index - position.value).abs().clamp(0.0, 1.0);
          return Column(
            children: [
              const SizedBox(height: 6),
              Transform.scale(
                scale: 1 - 0.12 * away,
                child: _PopIn(order: index, child: _picture(context)),
              ),
              Expanded(
                child: Padding(
                  // Stays inside the slanted sides.
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        category.shortName,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          color: Colors.white.withValues(
                            alpha: 1 - 0.15 * away,
                          ),
                          fontSize: pictureSize >= 50 ? 18 : 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );

  /// On a pale circle in dark mode, as the pictures have navy lines.
  Widget _picture(BuildContext context) => Container(
    width: pictureSize,
    height: pictureSize,
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Theme.of(context).brightness == Brightness.dark
          ? AppColors.paleSky
          : Colors.white,
      border: Border.all(color: AppColors.sky, width: 1.5),
      boxShadow: const [
        BoxShadow(
          color: Color(0x40021F40),
          blurRadius: 10,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: AppLottie(
      category.illustration,
      animate: !MediaQuery.disableAnimationsOf(context),
      stillAt: 0.6,
    ),
  );
}

/// The blue panel with the open tab on it, and the glass of the closed ones.
class _PanelPainter extends CustomPainter {
  _PanelPainter(this.position, {required this.count, required this.tab})
    : super(repaint: position);

  final Animation<double> position;
  final int count;
  final Size tab;

  /// The outline of a tab, open at the bottom, from its left foot to its right.
  Path _outline(double left) {
    final right = left + tab.width;
    final bottom = tab.height;
    // How far the sides lean in.
    final slant = tab.width >= 120 ? 22.0 : 13.0;
    const foot = 7.0;
    const round = 16.0;
    return Path()
      ..moveTo(left - foot, bottom)
      ..quadraticBezierTo(left + 3, bottom, left + 5, bottom - 13)
      ..lineTo(left + slant - 4, round)
      ..quadraticBezierTo(left + slant - 1, 0, left + slant + round, 0)
      ..lineTo(right - slant - round, 0)
      ..quadraticBezierTo(right - slant + 1, 0, right - slant + 4, round)
      ..lineTo(right - 5, bottom - 13)
      ..quadraticBezierTo(right - 3, bottom, right + foot, bottom);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final start = (size.width - tab.width * count) / 2;
    final top = Offset.zero & Size(size.width, tab.height);

    // A soft light and a thin edge, both fading out towards the bottom.
    for (var i = 0; i < count; i++) {
      final away = (i - position.value).abs().clamp(0.0, 1.0);
      if (away == 0) continue;
      final outline = _outline(start + i * tab.width);
      Shader fade(double strength) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: strength * away),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(top);
      canvas
        ..drawPath(outline, Paint()..shader = fade(0.2))
        ..drawPath(
          outline,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.3
            ..shader = fade(0.75),
        );
    }

    final panel = _outline(start + position.value * tab.width)
      ..lineTo(size.width, tab.height)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..lineTo(0, tab.height)
      ..close();
    canvas.drawPath(
      panel,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.blue, AppColors.royalBlue],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_PanelPainter old) =>
      old.position != position || old.count != count || old.tab != tab;
}

/// Grows a picture into place, one after another.
class _PopIn extends StatelessWidget {
  const _PopIn({required this.order, required this.child});

  final int order;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final start = order * 0.15;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 800),
      curve: Interval(start, start + 0.55, curve: Curves.easeOutBack),
      builder: (context, value, child) => Opacity(
        opacity: value.clamp(0, 1),
        child: Transform.scale(scale: 0.8 + 0.2 * value, child: child),
      ),
      child: child,
    );
  }
}
