import 'package:material_ui/material_ui.dart';

/// A round button that shows after scrolling far down, and goes back up.
class BackToTop extends StatefulWidget {
  const BackToTop({super.key, required this.builder});

  static const _from = 900.0;

  /// Give the controller to the page that scrolls.
  final Widget Function(ScrollController) builder;

  @override
  State<BackToTop> createState() => _BackToTopState();
}

class _BackToTopState extends State<BackToTop> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _goUp() => MediaQuery.disableAnimationsOf(context)
      ? _scroll.jumpTo(0)
      : _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
        );

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      widget.builder(_scroll),
      Positioned(
        right: 16,
        bottom: 16 + MediaQuery.paddingOf(context).bottom,
        child: ListenableBuilder(
          listenable: _scroll,
          builder: (context, _) {
            final isShown =
                _scroll.hasClients && _scroll.offset > BackToTop._from;
            return IgnorePointer(
              ignoring: !isShown,
              child: ExcludeSemantics(
                excluding: !isShown,
                child: AnimatedScale(
                  scale: isShown ? 1 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: FloatingActionButton.small(
                    heroTag: null,
                    tooltip: 'Back to top',
                    onPressed: _goUp,
                    child: const Icon(Icons.arrow_upward_rounded),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ],
  );
}
