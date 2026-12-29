import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/bookings/data/booking_rules.dart';
import 'package:tripquickly/features/categories/widgets/section_tabs.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/explore/screens/search_screen.dart';
import 'package:tripquickly/features/home/widgets/package_type_tabs.dart';
import 'package:tripquickly/features/search/data/search_query.dart';
import 'package:tripquickly/features/search/screens/search_results_screen.dart';
import 'package:tripquickly/features/search/widgets/search_fields.dart';
import 'package:tripquickly/features/search/widgets/search_pickers.dart';
import 'package:tripquickly/features/support/screens/enquiry_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/models/trip_plan.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/gradient_button.dart';

/// Opens the search sheet for [category], then what it was used to look for.
/// Without one, the sheet has tabs to choose it.
Future<void> openSearch(
  BuildContext context, {
  TravelCategory? category,
  PackageType type = PackageType.group,
}) async {
  final query = await showSearchSheet(
    context,
    SearchQuery.start(category ?? TravelCategory.packages, type: type),
    showsSections: category == null,
  );
  if (query != null && context.mounted) showResults(context, query);
}

/// Opens what [query] finds, or the enquiry form for a visa.
void showResults(BuildContext context, SearchQuery query) => context.open<void>(
  query.category == TravelCategory.visa
      ? EnquiryScreen(
          type: EnquiryScreen.visa,
          destination: query.place,
          from: query.from,
          trip: query.trip,
        )
      : SearchResultsScreen(query),
);

/// Lets [query] be changed. Null when closed without searching.
Future<SearchQuery?> showSearchSheet(
  BuildContext context,
  SearchQuery query, {
  bool showsSections = false,
}) => showModalBottomSheet<SearchQuery>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => SearchPanel(query, showsSections: showsSections),
);

/// The search fields of one section, with Group and Personal Package as tabs.
class SearchPanel extends StatefulWidget {
  const SearchPanel(
    this.query, {
    super.key,
    this.showsSections = false,
    this.onSearch,
  });

  final SearchQuery query;

  /// Whether Package, Hotel and Homestay are there to choose from.
  final bool showsSections;

  /// For a page. In a sheet, searching closes it with the query instead.
  final ValueChanged<SearchQuery>? onSearch;

  @override
  State<SearchPanel> createState() => _SearchPanelState();
}

class _SearchPanelState extends State<SearchPanel> {
  late SearchQuery _query = widget.query;

  void _set(SearchQuery query) => setState(() {
    _query = query.trip.start.isBefore(query.earliest)
        ? query.copyWith(trip: query.trip.copyWith(start: query.earliest))
        : query;
  });

  void _setTrip(TripPlan trip) => _set(_query.copyWith(trip: trip));

  Future<void> _pickFrom() async {
    final city = await pickPlace(
      context,
      title: 'Starting city',
      options: [for (final city in Catalog.cities) (city, cityRegion(city))],
      selected: _query.from,
    );
    if (city != null) _set(_query.copyWith(from: city));
  }

  Future<void> _pickPlace() async {
    final place = await pickPlace(
      context,
      title: _query.isStay ? 'City or location' : 'Going to',
      options: [
        (anywhere, 'All destinations'),
        for (final place in _query.places) (place.name, place.region),
      ],
      selected: _query.place ?? anywhere,
    );
    if (place != null) _set(_query.to(place == anywhere ? null : place));
  }

  Future<DateTime?> _pickDate(String title, DateTime first, DateTime date) =>
      showDatePicker(
        context: context,
        firstDate: first,
        lastDate: DateTime.now().dateOnly.addDays(540),
        initialDate: date,
        helpText: title,
      );

  Future<void> _pickStart() async {
    final date = await _pickDate(
      _query.isStay ? 'Check-in date' : 'Travel date',
      _query.earliest,
      _query.trip.start,
    );
    if (date != null) _setTrip(_query.trip.copyWith(start: date));
  }

  Future<void> _pickEnd() async {
    final trip = _query.trip;
    final date = await _pickDate(
      'Check-out date',
      trip.start.addDays(1),
      trip.end,
    );
    if (date != null) {
      _setTrip(trip.copyWith(nights: trip.start.daysUntil(date)));
    }
  }

  Future<void> _pickGuests() async {
    final trip = await pickGuests(
      context,
      _query.trip,
      withRooms: _query.isStay,
    );
    if (trip != null) _setTrip(trip);
  }

  bool get _isPage => widget.onSearch != null;

  void _search() =>
      _isPage ? widget.onSearch!(_query) : Navigator.of(context).pop(_query);

  void _searchByName() {
    if (_isPage) {
      context.open<void>(const SearchScreen());
      return;
    }
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
    );
  }

  /// Places to choose with one tap.
  Widget _popularPlaces() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        const Text(
          'Popular places',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final place in _query.places)
              ChoiceChip(
                label: Text(place.name),
                selected: place.name == _query.place,
                onSelected: (_) => _set(_query.to(place.name)),
              ),
          ],
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final isPackage = _query.category == TravelCategory.packages;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.showsSections)
                    SectionTabs(
                      category: _query.category,
                      type: _query.type,
                      onCategory: (category) =>
                          _set(_query.show(category: category)),
                      onType: (type) => _set(_query.show(type: type)),
                    )
                  else if (isPackage)
                    PackageTypeTabs(
                      selected: _query.type,
                      onSelect: (type) => _set(_query.show(type: type)),
                    ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      isPackage || widget.showsSections ? 16 : 0,
                      16,
                      4,
                    ),
                    child: _fields(),
                  ),
                  Center(
                    child: TextButton.icon(
                      onPressed: _searchByName,
                      icon: const Icon(Icons.manage_search_rounded),
                      label: const Text('Search by name instead'),
                    ),
                  ),
                  if (_isPage) _popularPlaces(),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
            child: GradientButton(
              label: _query.category == TravelCategory.visa
                  ? 'Continue'
                  : 'Search',
              onPressed: _search,
            ),
          ),
        ],
      ),
    );
  }

  Widget _fields() {
    final trip = _query.trip;
    final place = SearchField(
      label: _query.isStay ? 'City or Location' : 'Going City',
      value: _query.place ?? anywhere,
      note: _query.place == null
          ? 'All destinations'
          : _query.places
                .firstWhere((place) => place.name == _query.place)
                .region,
      onTap: _pickPlace,
    );
    final guests = SearchField(
      label: 'Guest',
      value: plural(trip.guests, 'Guest'),
      note:
          '${plural(trip.adults, 'Adult')}, '
          '${plural(trip.children, 'Child', 'Children')}',
      onTap: _pickGuests,
    );
    return SearchCard([
      if (_query.isStay) ...[
        [place],
        [
          SearchField(
            label: 'Check-in Date',
            value: trip.start.short,
            note: trip.start.weekdayName,
            onTap: _pickStart,
          ),
          SearchField(
            label: 'Check-out Date',
            value: trip.end.short,
            note: trip.end.weekdayName,
            onTap: _pickEnd,
          ),
        ],
        [
          SearchField(
            label: 'Room',
            value: plural(trip.rooms, 'Room'),
            note: 'Up to ${BookingRules.adultsPerRoom} adults each',
            onTap: _pickGuests,
          ),
          guests,
        ],
      ] else ...[
        [
          SearchField(
            label: 'Starting City',
            value: _query.from,
            note: cityRegion(_query.from),
            onTap: _pickFrom,
          ),
          place,
        ],
        [
          SearchField(
            label: 'Travel Date',
            value: trip.start.short,
            note: trip.start.weekdayName,
            onTap: _pickStart,
          ),
          guests,
        ],
      ],
    ]);
  }
}
