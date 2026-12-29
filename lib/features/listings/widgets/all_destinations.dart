import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/categories/data/browse_section.dart';
import 'package:tripquickly/features/destinations/data/place_tree.dart';
import 'package:tripquickly/features/destinations/screens/place_screen.dart';
import 'package:tripquickly/features/destinations/widgets/place_tiles.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/filter_bar.dart';

/// Every destination of one section, by India and abroad. A search by name
/// also finds the areas and places inside them.
class AllDestinations extends StatefulWidget {
  const AllDestinations(this.section, {super.key});

  final BrowseSection section;

  @override
  State<AllDestinations> createState() => _AllDestinationsState();
}

class _AllDestinationsState extends State<AllDestinations> {
  final _query = TextEditingController();

  /// Null shows both India and abroad.
  bool? _isInternational;

  static const _filters = [
    (null, 'All', Icons.explore_rounded),
    (false, 'India', Icons.flag_rounded),
    (true, 'International', Icons.public_rounded),
  ];

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.text.trim().toLowerCase();
    final all = [
      for (final place in PlaceNode.of(widget.section))
        if (query.isEmpty)
          place
        else
          for (final inside in place.all)
            if (inside.name.toLowerCase().contains(query) ||
                inside.level == 1 &&
                    place.destination.region.toLowerCase().contains(query))
              inside,
    ];
    List<PlaceNode> where(bool? isInternational) => [
      for (final place in all)
        if (isInternational == null ||
            place.destination.isInternational == isInternational)
          place,
    ];
    final found = where(_isInternational);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _query,
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Find a destination or place',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _query.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear',
                    onPressed: () => setState(_query.clear),
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            spacing: 8,
            children: [
              for (final (value, label, icon) in _filters)
                BarChip(
                  icon: icon,
                  label: '$label (${where(value).length})',
                  isOn: _isInternational == value,
                  isToggle: true,
                  onTap: () => setState(() => _isInternational = value),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (found.isEmpty)
          EmptyState(
            icon: Icons.travel_explore_rounded,
            title: 'No places here yet',
            message: query.isEmpty
                ? 'Please choose All to see every destination.'
                : 'Please try another name.',
          )
        else ...[
          Text(
            plural(found.length, query.isEmpty ? 'destination' : 'place'),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          PlaceTiles(
            found,
            showsParents: query.isNotEmpty,
            onOpen: (place) => context.open<void>(PlaceScreen(place)),
          ),
        ],
      ],
    );
  }
}
