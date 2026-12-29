import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/hotels/widgets/stay_list.dart';
import 'package:tripquickly/features/packages/widgets/package_list.dart';
import 'package:tripquickly/features/search/data/search_query.dart';
import 'package:tripquickly/features/search/widgets/search_panel.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';

/// What the search sheet found. The dates and guests go on to the booking.
class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen(this.query, {super.key});

  final SearchQuery query;

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late SearchQuery _query = widget.query;

  Future<void> _change() async {
    final query = await showSearchSheet(context, _query);
    if (query != null && mounted) setState(() => _query = query);
  }

  String get _title {
    final what = _query.isStay
        ? _query.category.title
        : '${_query.type.label}s';
    return _query.place == null ? what : '$what in ${_query.place}';
  }

  @override
  Widget build(BuildContext context) {
    final trip = _query.trip;
    final kind = _query.stayKind;
    return AppPage(
      title: _title,
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.search_rounded),
            title: Text(
              kind == null
                  ? '${_query.from} to ${_query.place ?? 'anywhere'}'
                  : _query.place ?? 'All destinations',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            subtitle: Text(
              [
                if (kind == null)
                  trip.start.readable
                else
                  dateRange(trip.start, trip.end),
                plural(trip.guests, 'guest'),
                if (kind != null) plural(trip.rooms, 'room'),
              ].join(' • '),
            ),
            trailing: TextButton(
              onPressed: _change,
              child: const Text('Change'),
            ),
            onTap: _change,
          ),
        ),
        const SizedBox(height: 14),
        // A new search starts without the old filters.
        KeyedSubtree(
          key: ObjectKey(_query),
          child: kind == null
              ? PackageList(type: _query.type, place: _query.place, trip: trip)
              : StayList(kind: kind, place: _query.place, trip: trip),
        ),
      ],
    );
  }
}
