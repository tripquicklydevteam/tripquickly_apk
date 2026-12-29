import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/widgets/sliding_pages.dart';

/// Choices side by side for the blue panel below the folder tabs. A line glides
/// to the open one, in step with the tabs above.
class PanelTabs extends StatelessWidget {
  const PanelTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelect,
  });

  static const height = 46.0;

  final List<(String, IconData)> tabs;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Stack(
      children: [
        AnimatedAlign(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : SlidingPages.duration,
          curve: SlidingPages.curve,
          alignment: Alignment(-1 + 2 * selected / (tabs.length - 1), 1),
          child: FractionallySizedBox(
            widthFactor: 1 / tabs.length,
            child: Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 14),
              decoration: const BoxDecoration(
                color: AppColors.cyan,
                borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ),
          ),
        ),
        Row(
          children: [
            for (var i = 0; i < tabs.length; i++) Expanded(child: _tab(i)),
          ],
        ),
      ],
    ),
  );

  Widget _tab(int index) {
    final (label, icon) = tabs[index];
    final isOpen = index == selected;
    final color = Colors.white.withValues(alpha: isOpen ? 1 : 0.85);
    return Semantics(
      button: true,
      selected: isOpen,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelect(index),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                spacing: 6,
                children: [
                  Icon(icon, size: 19, color: color),
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 15,
                      fontWeight: isOpen ? FontWeight.w900 : FontWeight.w700,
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
}
