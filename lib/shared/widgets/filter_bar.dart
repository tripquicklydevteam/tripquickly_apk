import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoActionSheet,
        CupertinoActionSheetAction,
        showCupertinoModalPopup;
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/core/utils/platform_style.dart';

/// Orders a list of packages or stays.
enum SortOrder {
  popular('Popularity'),
  lowPrice('Price: low to high'),
  highPrice('Price: high to low'),
  discount('Biggest discount');

  const SortOrder(this.label);

  final String label;
}

/// A pill in the bar above a list. Blue when [isOn].
class BarChip extends StatelessWidget {
  const BarChip({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isOn = false,
    this.isToggle = false,
    this.count = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isOn;

  /// Turns on and off, instead of opening something.
  final bool isToggle;

  /// Shown after the label when not 0.
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final color = isOn ? colors.onPrimary : colors.onPrimaryContainer;
    return Semantics(
      button: true,
      selected: isToggle ? isOn : null,
      child: Material(
        color: isOn ? colors.primary : theme.cardTheme.color,
        shape: StadiumBorder(
          side: BorderSide(
            color: isOn
                ? colors.primary
                : isDark
                ? AppColors.nightBorder
                : AppColors.sky,
            width: 1.2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(11, 10, 14, 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Icon(icon, size: 18, color: color),
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.6,
                  child: Text(
                    count > 0 ? '$label ($count)' : label,
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      height: 1.2,
                      fontWeight: isOn ? FontWeight.w900 : FontWeight.w700,
                    ),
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

/// Opens a menu of [SortOrder]s, or an action sheet on Apple devices.
class SortButton extends StatelessWidget {
  const SortButton({
    super.key,
    required this.sort,
    required this.onSort,
    this.isChip = false,
  });

  final SortOrder sort;
  final ValueChanged<SortOrder> onSort;

  /// For the bar above a list.
  final bool isChip;

  Future<void> _openSheet(BuildContext context) async {
    final order = await showCupertinoModalPopup<SortOrder>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Sort by'),
        actions: [
          for (final order in SortOrder.values)
            CupertinoActionSheetAction(
              isDefaultAction: order == sort,
              onPressed: () => Navigator.of(context).pop(order),
              child: Text(order.label),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
    if (order != null) onSort(order);
  }

  @override
  Widget build(BuildContext context) {
    final label = sort == SortOrder.popular ? 'Sort' : sort.label;
    Widget button(VoidCallback onPressed) => isChip
        ? BarChip(
            icon: Icons.swap_vert_rounded,
            label: label,
            isOn: sort != SortOrder.popular,
            onTap: onPressed,
          )
        : OutlinedButton.icon(
            onPressed: onPressed,
            icon: const Icon(Icons.swap_vert_rounded),
            label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          );

    if (isCupertino(context)) return button(() => _openSheet(context));
    return PopupMenuButton<SortOrder>(
      tooltip: 'Sort by',
      initialValue: sort,
      onSelected: onSort,
      itemBuilder: (_) => [
        for (final order in SortOrder.values)
          PopupMenuItem(value: order, child: Text(order.label)),
      ],
      child: IgnorePointer(child: button(() {})),
    );
  }
}

/// A scrollable sheet of filters, which work at once. [build] draws the
/// controls and [result] the button that closes the sheet, such as "Show 5
/// stays". [onClear] turns every filter off.
Future<void> showFilterSheet(
  BuildContext context, {
  required List<Widget> Function(BuildContext, VoidCallback update) build,
  required String Function() result,
  required VoidCallback onClear,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => StatefulBuilder(
    builder: (context, setSheetState) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 8, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Filters',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    onClear();
                    setSheetState(() {});
                  },
                  child: const Text('Clear all'),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: build(context, () => setSheetState(() {})),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(result()),
            ),
          ),
        ],
      ),
    ),
  ),
);

extension ToggleInSet<T> on Set<T> {
  /// Adds [value], or takes it out.
  void toggle(T value) {
    if (!remove(value)) add(value);
  }
}

/// Chips where any number can be picked.
class ChoiceWrap<T> extends StatelessWidget {
  const ChoiceWrap({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
    required this.label,
    required this.count,
    required this.onChanged,
  });

  final String title;
  final Iterable<T> options;
  final Set<T> selected;
  final String Function(T) label;

  /// How many there are of an option. Those with none are left out.
  final int Function(T) count;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final option in options)
              if (count(option) case final found
                  when found > 0 || selected.contains(option))
                FilterChip(
                  label: Text('${label(option)} ($found)'),
                  selected: selected.contains(option),
                  onSelected: (_) {
                    selected.toggle(option);
                    onChanged();
                  },
                ),
          ],
        ),
      ],
    ),
  );
}
