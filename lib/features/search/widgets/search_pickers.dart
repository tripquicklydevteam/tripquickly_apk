import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/bookings/data/booking_rules.dart';
import 'package:tripquickly/shared/models/trip_plan.dart';
import 'package:tripquickly/shared/widgets/common.dart';

/// The option for all destinations.
const anywhere = 'Anywhere';

/// Asks for one of [options], each a name and its region.
Future<String?> pickPlace(
  BuildContext context, {
  required String title,
  required List<(String, String)> options,
  required String selected,
}) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) =>
      _PlacePicker(title: title, options: options, selected: selected),
);

class _PlacePicker extends StatefulWidget {
  const _PlacePicker({
    required this.title,
    required this.options,
    required this.selected,
  });

  final String title;
  final List<(String, String)> options;
  final String selected;

  @override
  State<_PlacePicker> createState() => _PlacePickerState();
}

class _PlacePickerState extends State<_PlacePicker> {
  String _text = '';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final found = [
      for (final option in widget.options)
        if ('${option.$1} ${option.$2}'.toLowerCase().contains(
          _text.trim().toLowerCase(),
        ))
          option,
    ];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: 0.8,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: TextField(
                onChanged: (text) => setState(() => _text = text),
                decoration: InputDecoration(
                  labelText: widget.title,
                  hintText: 'Type a name',
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: found.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No place with this name.'),
                    )
                  : ListView(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.paddingOf(context).bottom + 12,
                      ),
                      children: [
                        for (final (name, region) in found)
                          ListTile(
                            leading: Icon(
                              name == anywhere
                                  ? Icons.public_rounded
                                  : Icons.place_outlined,
                              color: colors.primary,
                            ),
                            title: Text(
                              name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(region),
                            selected: name == widget.selected,
                            trailing: name == widget.selected
                                ? const Icon(Icons.check_rounded)
                                : null,
                            onTap: () => Navigator.of(context).pop(name),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks for the guests, and the rooms of a stay.
Future<TripPlan?> pickGuests(
  BuildContext context,
  TripPlan trip, {
  required bool withRooms,
}) => showModalBottomSheet<TripPlan>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _GuestPicker(trip, withRooms: withRooms),
);

class _GuestPicker extends StatefulWidget {
  const _GuestPicker(this.trip, {required this.withRooms});

  final TripPlan trip;
  final bool withRooms;

  @override
  State<_GuestPicker> createState() => _GuestPickerState();
}

class _GuestPickerState extends State<_GuestPicker> {
  late TripPlan _trip = _fit(widget.trip);

  /// Keeps enough rooms for the adults, and an adult in every room.
  static TripPlan _fit(TripPlan trip) => trip.copyWith(
    rooms: trip.rooms.clamp(_minRooms(trip.adults), trip.adults),
  );

  static int _minRooms(int adults) =>
      (adults / BookingRules.adultsPerRoom).ceil();

  void _set(TripPlan trip) => setState(() => _trip = _fit(trip));

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CountStepper(
            label: 'Adults',
            hint: '12 years and above',
            value: _trip.adults,
            min: 1,
            onChanged: (count) => _set(_trip.copyWith(adults: count)),
          ),
          CountStepper(
            label: 'Children',
            hint: '2 to 11 years',
            value: _trip.children,
            max: 10,
            onChanged: (count) => _set(_trip.copyWith(children: count)),
          ),
          if (widget.withRooms)
            CountStepper(
              label: 'Rooms',
              hint: 'Up to ${BookingRules.adultsPerRoom} adults a room',
              value: _trip.rooms,
              min: _minRooms(_trip.adults),
              max: min(_trip.adults, 20),
              onChanged: (count) => _set(_trip.copyWith(rooms: count)),
            ),
          const SizedBox(height: 14),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            onPressed: () => Navigator.of(context).pop(_trip),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
  );
}
