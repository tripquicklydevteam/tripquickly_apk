import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/destinations/screens/destination_detail_screen.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/listing_tickets.dart';

/// Searches destinations, packages and stays together.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const _popular = [
    'Goa',
    'Kashmir',
    'Darjeeling',
    'Andaman',
    'Himachal',
  ];

  final _query = TextEditingController();
  ListingKind? _kind;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _search(String text) {
    _query.text = text;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.text.trim();
    final places = query.isEmpty
        ? const <Destination>[]
        : Catalog.destinations.where(
            (place) => '${place.name} ${place.region}'.toLowerCase().contains(
              query.toLowerCase(),
            ),
          );
    final found = query.isEmpty
        ? const <Listing>[]
        : Catalog.all.where(
            (item) =>
                item.matches(query) && (_kind == null || item.kind == _kind),
          );

    return AppPage(
      title: 'Search',
      children: [
        TextField(
          controller: _query,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search places, packages or hotels',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear',
                    onPressed: () => _search(''),
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        const SizedBox(height: 14),
        if (query.isEmpty) ...[
          const Text('Popular searches'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final name in _popular)
                ActionChip(
                  avatar: const Icon(Icons.trending_up_rounded),
                  label: Text(name),
                  onPressed: () => _search(name),
                ),
            ],
          ),
        ] else ...[
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final kind in [null, ...ListingKind.values])
                ChoiceChip(
                  label: Text(kind?.label ?? 'All'),
                  selected: _kind == kind,
                  onSelected: (_) => setState(() => _kind = kind),
                ),
            ],
          ),
          const SizedBox(height: 14),
          for (final place in places)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(place.name),
                  subtitle: Text(place.region),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.open<void>(
                    DestinationDetailScreen(destination: place),
                  ),
                ),
              ),
            ),
          if (found.isEmpty && places.isEmpty)
            EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Nothing found',
              message: 'No places, packages or stays match "$query".',
            )
          else
            ListingTickets(found),
        ],
      ],
    );
  }
}
