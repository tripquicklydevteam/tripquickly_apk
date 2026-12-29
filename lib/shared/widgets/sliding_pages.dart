import 'package:material_ui/material_ui.dart';

/// Pages of any height inside one scrolling page. The one at [open] slides in
/// from its side while the old one leaves. Each page is built the first time it
/// is opened, and keeps its place after that.
class SlidingPages extends StatefulWidget {
  const SlidingPages({super.key, required this.open, required this.pages});

  static const duration = Duration(milliseconds: 480);
  static const curve = Curves.easeInOutCubic;

  final int open;
  final List<WidgetBuilder> pages;

  @override
  State<SlidingPages> createState() => _SlidingPagesState();
}

class _SlidingPagesState extends State<SlidingPages>
    with SingleTickerProviderStateMixin {
  late final _change = AnimationController(
    vsync: this,
    duration: SlidingPages.duration,
    value: 1,
  );

  /// The page that is leaving, while they move.
  late int _old = widget.open;

  /// Where the leaving page set off from, in page widths. Not zero when
  /// another is opened while they are still moving.
  double _start = 0;

  late final Set<int> _opened = {widget.open};

  double get _side => widget.open > _old ? 1 : -1;

  /// Where the open page is now, in page widths.
  double get _openOffset =>
      (_start + _side) * (1 - SlidingPages.curve.transform(_change.value));

  @override
  void didUpdateWidget(SlidingPages old) {
    super.didUpdateWidget(old);
    if (old.open == widget.open) return;
    final oldSide = old.open > _old ? 1 : -1;
    _start = _change.isAnimating
        ? (_start + oldSide) * (1 - SlidingPages.curve.transform(_change.value))
        : 0;
    _old = old.open;
    _opened.add(widget.open);
    if (MediaQuery.disableAnimationsOf(context)) {
      _change.value = 1;
    } else {
      _change.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _change.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      for (final (index, page) in widget.pages.indexed)
        RepaintBoundary(
          child: _opened.contains(index)
              ? page(context)
              : const SizedBox.shrink(),
        ),
    ];
    return SizedBox(
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _change,
        builder: (context, _) => Stack(
          fit: StackFit.passthrough,
          children: [
            for (final (index, page) in pages.indexed) _placed(index, page),
          ],
        ),
      ),
    );
  }

  Widget _placed(int index, Widget page) {
    final isOpen = index == widget.open;
    final isLeaving = index == _old && !isOpen && _change.isAnimating;
    // Only the open page counts for the height.
    final edge = isOpen ? null : 0.0;
    return Positioned(
      key: ValueKey(index),
      left: edge,
      right: edge,
      top: edge,
      child: Offstage(
        offstage: !isOpen && !isLeaving,
        child: TickerMode(
          enabled: isOpen,
          child: IgnorePointer(
            ignoring: !isOpen,
            child: ExcludeSemantics(
              excluding: !isOpen,
              child: FractionalTranslation(
                translation: Offset(
                  isOpen ? _openOffset : _openOffset - _side,
                  0,
                ),
                child: page,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
