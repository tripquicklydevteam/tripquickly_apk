import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/utils/platform_style.dart';
import 'package:tripquickly/shared/widgets/notched_nav_bar.dart';

/// The app's five tabs, with Apple's own icons on Apple devices.
class HomeNavBar extends StatelessWidget {
  const HomeNavBar({super.key, required this.selected, required this.onSelect});

  final int selected;
  final ValueChanged<int> onSelect;

  /// Shared with the pages, so they move together with the bar.
  static const duration = Duration(milliseconds: 480);
  static const Curve curve = Curves.easeInOutCubic;

  static const _material = [
    (Icons.home_outlined, Icons.home_rounded),
    (Icons.explore_outlined, Icons.explore_rounded),
    (Icons.grid_view_outlined, Icons.grid_view_rounded),
    (Icons.luggage_outlined, Icons.luggage_rounded),
    (Icons.person_outline_rounded, Icons.person_rounded),
  ];
  static const _cupertino = [
    (CupertinoIcons.house, CupertinoIcons.house_fill),
    (CupertinoIcons.compass, CupertinoIcons.compass_fill),
    (CupertinoIcons.square_grid_2x2, CupertinoIcons.square_grid_2x2_fill),
    (CupertinoIcons.briefcase, CupertinoIcons.briefcase_fill),
    (CupertinoIcons.person, CupertinoIcons.person_fill),
  ];
  static const _labels = ['Home', 'Explore', 'Category', 'Trips', 'Account'];

  @override
  Widget build(BuildContext context) {
    final icons = isCupertino(context) ? _cupertino : _material;
    return NotchedNavBar(
      selected: selected,
      onSelect: onSelect,
      duration: duration,
      curve: curve,
      tabs: [
        for (final (index, (icon, fill)) in icons.indexed)
          NavTab(icon: icon, fill: fill, label: _labels[index]),
      ],
    );
  }
}
