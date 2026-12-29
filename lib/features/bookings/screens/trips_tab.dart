import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/bookings/widgets/trip_card.dart';
import 'package:tripquickly/features/categories/widgets/section_tabs.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/shared/models/booking.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';

enum _TripGroup {
  ongoing('Ongoing', Icons.luggage_outlined),
  completed('Completed', Icons.task_alt_rounded),
  cancelled('Cancelled', Icons.event_busy_outlined);

  const _TripGroup(this.label, this.icon);

  final String label;
  final IconData icon;

  bool holds(Booking booking) => switch (booking.status) {
    BookingStatus.confirmed || BookingStatus.onHold => this == ongoing,
    BookingStatus.completed => this == completed,
    BookingStatus.cancelled => this == cancelled,
  };
}

/// The bookings of each section: Group and Personal Package, hotels, and
/// homestays. Searching looks through all of them.
class TripsTab extends StatefulWidget {
  const TripsTab({super.key, required this.onExplore});

  final VoidCallback onExplore;

  @override
  State<TripsTab> createState() => _TripsTabState();
}

class _TripsTabState extends State<TripsTab> {
  final _search = TextEditingController();
  TravelCategory _category = TravelCategory.packages;
  PackageType _type = PackageType.group;
  _TripGroup _group = _TripGroup.ongoing;
  bool _isSearching = false;

  /// The booking made last, to notice a new one.
  String? _newest;

  @override
  void initState() {
    super.initState();
    _newest = session.bookings.firstOrNull?.id;
    final first =
        session.bookings.where(_TripGroup.ongoing.holds).firstOrNull ??
        session.bookings.firstOrNull;
    if (first != null) _show(first);
    session.addListener(_onSession);
  }

  @override
  void dispose() {
    session.removeListener(_onSession);
    _search.dispose();
    super.dispose();
  }

  /// Opens the section of a booking that was just made.
  void _onSession() {
    final newest = session.bookings.firstOrNull;
    if (newest == null || newest.id == _newest) return;
    _newest = newest.id;
    setState(() => _show(newest));
  }

  void _show(Booking booking) {
    _group = _TripGroup.values.firstWhere((group) => group.holds(booking));
    switch (booking.listing) {
      case TourPackage(:final type):
        _category = TravelCategory.packages;
        _type = type;
      case Stay(:final isHomestay):
        _category = isHomestay
            ? TravelCategory.homestays
            : TravelCategory.hotels;
    }
  }

  bool _isInSection(Booking booking) => switch (booking.listing) {
    TourPackage(:final type) =>
      _category == TravelCategory.packages && _type == type,
    Stay(:final isHomestay) =>
      _category ==
          (isHomestay ? TravelCategory.homestays : TravelCategory.hotels),
  };

  String get _sectionName => switch (_category) {
    TravelCategory.packages => _type.label.toLowerCase(),
    TravelCategory.hotels => 'hotel',
    _ => 'homestay',
  };

  void _toggleSearch() => setState(() {
    _isSearching = !_isSearching;
    _search.clear();
  });

  @override
  Widget build(BuildContext context) => SessionBuilder(
    builder: (context, session) {
      final query = _search.text.trim();
      final trips = [
        for (final trip in session.bookings)
          if (query.isEmpty
              ? _isInSection(trip) && _group.holds(trip)
              : trip.listing.matches(query) ||
                    trip.id.toLowerCase().contains(query.toLowerCase()))
            trip,
      ];
      return Scaffold(
        appBar: GradientAppBar(
          title: 'My Trips',
          actions: [
            IconButton(
              tooltip: _isSearching ? 'Close search' : 'Search trips',
              onPressed: _toggleSearch,
              icon: Icon(
                _isSearching ? Icons.close_rounded : Icons.search_rounded,
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            SafeArea(
              top: false,
              bottom: false,
              child: SectionTabs(
                category: _category,
                type: _type,
                onCategory: (category) => setState(() => _category = category),
                onType: (type) => setState(() => _type = type),
              ),
            ),
            Expanded(
              child: PageBody(
                // Starts each list at its top.
                key: ValueKey((_category, _type)),
                children: [
                  if (_isSearching) ...[
                    TextField(
                      controller: _search,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Trip, place or booking ID',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  // Searching looks in all of them.
                  if (query.isEmpty) ...[
                    _GroupTabs(
                      selected: _group,
                      onSelected: (group) => setState(() => _group = group),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (trips.isNotEmpty)
                    for (final trip in trips)
                      Padding(
                        key: ValueKey(trip.id),
                        padding: const EdgeInsets.only(bottom: 16),
                        child: TripCard(trip),
                      )
                  else if (query.isNotEmpty)
                    EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No trips found',
                      message:
                          'None of your bookings match "$query". Try another '
                          'word.',
                    )
                  else
                    EmptyState(
                      icon: _group.icon,
                      title: 'Nothing ${_group.label.toLowerCase()}',
                      message:
                          'Your ${_group.label.toLowerCase()} $_sectionName '
                          'bookings show here.',
                      action: 'Explore Trips',
                      onAction: widget.onExplore,
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Three pills across the page, with the chosen one filled in.
class _GroupTabs extends StatelessWidget {
  const _GroupTabs({required this.selected, required this.onSelected});

  final _TripGroup selected;
  final ValueChanged<_TripGroup> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      spacing: 8,
      children: [
        for (final group in _TripGroup.values)
          Expanded(
            child: Semantics(
              button: true,
              selected: group == selected,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                clipBehavior: Clip.antiAlias,
                decoration: ShapeDecoration(
                  color: group == selected
                      ? AppColors.blue
                      : AppColors.blue.withValues(alpha: 0),
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: group == selected
                          ? AppColors.blue
                          : colors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: () => onSelected(group),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          group.label,
                          style: TextStyle(
                            color: group == selected
                                ? Colors.white
                                : colors.primary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
