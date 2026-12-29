import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/shared/widgets/panel_tabs.dart';

/// The ways to look through packages, hotels or homestays.
enum ListingsView {
  all('Listing', Icons.view_agenda_outlined),
  destinations('Destinations', Icons.place_outlined),
  categories('Categories', Icons.grid_view_rounded);

  const ListingsView(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// The views side by side, for the blue panel.
class ViewSwitch extends PanelTabs {
  ViewSwitch({
    super.key,
    required ListingsView selected,
    required ValueChanged<ListingsView> onSelect,
  }) : super(
         tabs: [
           for (final view in ListingsView.values) (view.label, view.icon),
         ],
         selected: selected.index,
         onSelect: (index) => onSelect(ListingsView.values[index]),
       );
}
