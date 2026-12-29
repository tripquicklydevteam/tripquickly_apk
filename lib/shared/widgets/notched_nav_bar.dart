import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class NavTab {
  const NavTab({required this.icon, required this.fill, required this.label});

  /// The outline, drawn over a tinted [fill] when the tab is open.
  final IconData icon;
  final IconData fill;
  final String label;
}

/// A floating bar with the open tab's icon in a round button above a cut-out.
/// Both travel to the next tab together. All colours come from the theme.
class NotchedNavBar extends StatefulWidget {
  const NotchedNavBar({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelect,
    required this.duration,
    required this.curve,
  });

  final List<NavTab> tabs;
  final int selected;
  final ValueChanged<int> onSelect;
  final Duration duration;
  final Curve curve;

  @override
  State<NotchedNavBar> createState() => _NotchedNavBarState();
}

class _NotchedNavBarState extends State<NotchedNavBar>
    with SingleTickerProviderStateMixin {
  static const _barTop = 30.0;
  static const _barHeight = 66.0;

  /// Space at each end, so the cut-out clears the corners.
  static const _inset = 18.0;

  late final AnimationController _move = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  );

  /// The tab being left, and where the round button set off from. That is
  /// between two tabs when another one is tapped on the way.
  late int _fromTab = widget.selected;
  late double _start = widget.selected.toDouble();

  double get _progress => widget.curve.transform(_move.value);

  double _positionTo(int tab) => _start + (tab - _start) * _progress;

  @override
  void didUpdateWidget(NotchedNavBar old) {
    super.didUpdateWidget(old);
    if (old.selected == widget.selected) return;
    _start = _positionTo(old.selected);
    _fromTab = old.selected;
    if (MediaQuery.disableAnimationsOf(context)) {
      _move.value = 1;
    } else {
      _move.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.fromLTRB(12, 0, 12, 12),
    child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SizedBox(
          height: _barTop + _barHeight,
          // Only the bar repaints while the button moves.
          child: RepaintBoundary(
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: LayoutBuilder(
                builder: (context, constraints) => AnimatedBuilder(
                  animation: _move,
                  builder: (context, _) => _bar(context, constraints.maxWidth),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _bar(BuildContext context, double width) {
    final theme = Theme.of(context);
    final color = theme.cardTheme.color ?? theme.colorScheme.surface;
    final position = _positionTo(widget.selected);
    final slot = (width - 2 * _inset) / widget.tabs.length;
    final radius = slot < 58 ? 23.0 : 27.0;
    // Dips a little on the way over.
    final center = Offset(
      _inset + slot * (position + 0.5),
      _barTop + 4 * math.sin(math.pi * _progress),
    );
    return CustomPaint(
      painter: _BarPainter(
        center: center,
        notch: radius + 6,
        top: _barTop,
        color: color,
        shadow: theme.colorScheme.shadow,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            left: _inset,
            right: _inset,
            child: Row(
              children: [
                for (final (index, tab) in widget.tabs.indexed)
                  Expanded(child: _button(index, tab, position)),
              ],
            ),
          ),
          Positioned.fromRect(
            rect: Rect.fromCircle(center: center, radius: radius),
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.shadow.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: _openIcons(theme.colorScheme),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _button(int index, NavTab tab, double position) {
    final isSelected = index == widget.selected;
    return _TabButton(
      tab: tab,
      isSelected: isSelected,
      // Hidden while the round button is over it.
      iconOpacity: ((position - index).abs() * 1.6 - 0.6).clamp(0, 1),
      highlight: isSelected
          ? _progress
          : index == _fromTab
          ? 1 - _progress
          : 0,
      top: _barTop,
      onTap: () => widget.onSelect(index),
    );
  }

  /// The old icon melts into the new one, which springs a little past its full
  /// size and settles.
  Widget _openIcons(ColorScheme colors) {
    Widget icon(int index, double opacity, double scale) {
      final tab = widget.tabs[index];
      return Opacity(
        opacity: opacity,
        child: Transform.scale(
          scale: scale,
          child: Stack(
            children: [
              Icon(
                tab.fill,
                size: 30,
                color: colors.primary.withValues(alpha: 0.4),
              ),
              Icon(tab.icon, size: 30, color: colors.primary),
            ],
          ),
        ),
      );
    }

    final t = _progress;
    final arrival = const Interval(
      0.35,
      1,
      curve: Curves.easeOutBack,
    ).transform(_move.value);
    return Stack(
      alignment: Alignment.center,
      children: [
        if (_move.value < 1) icon(_fromTab, 1 - t, 1 - 0.4 * t),
        icon(widget.selected, t, 0.5 + 0.5 * arrival),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.isSelected,
    required this.iconOpacity,
    required this.highlight,
    required this.top,
    required this.onTap,
  });

  final NavTab tab;
  final bool isSelected;
  final double iconOpacity;

  /// From 0 to 1 as this tab opens.
  final double highlight;
  final double top;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          // The round button already answers the tap.
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Padding(
            padding: EdgeInsets.only(top: top + 11),
            child: Column(
              children: [
                Opacity(
                  opacity: iconOpacity,
                  child: Icon(
                    tab.icon,
                    size: 23,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 5),
                _label(colors),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Fades and rises back into place as it changes between plain and bold.
  Widget _label(ColorScheme colors) {
    final change = math.sin(math.pi * highlight);
    return Opacity(
      opacity: 1 - 0.75 * change,
      child: Transform.translate(
        offset: Offset(0, 5 * change),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            tab.label,
            maxLines: 1,
            style: TextStyle(
              color: Color.lerp(
                colors.onSurfaceVariant,
                colors.onPrimaryContainer,
                highlight,
              ),
              fontSize: 12,
              fontWeight: highlight > 0.5 ? FontWeight.w900 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

/// A rounded bar with a smooth cut-out around the round button.
class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.center,
    required this.notch,
    required this.top,
    required this.color,
    required this.shadow,
  });

  /// The middle of the round button.
  final Offset center;

  /// The radius of the cut-out.
  final double notch;
  final double top;
  final Color color;
  final Color shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final bar = Rect.fromLTRB(0, top, size.width, size.height);
    final shape = Path.combine(
      PathOperation.intersect,
      const CircularNotchedRectangle().getOuterPath(
        bar,
        Rect.fromCircle(center: center, radius: notch),
      ),
      Path()..addRRect(RRect.fromRectAndRadius(bar, const Radius.circular(16))),
    );
    canvas
      ..drawPath(
        shape.shift(const Offset(0, 4)),
        Paint()
          ..color = shadow.withValues(alpha: 0.18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      )
      ..drawPath(shape, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.center != center ||
      old.notch != notch ||
      old.color != color ||
      old.shadow != shadow;
}
