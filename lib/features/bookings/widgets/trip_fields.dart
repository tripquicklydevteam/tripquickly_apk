import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/bookings/data/booking_draft.dart';
import 'package:tripquickly/features/bookings/data/booking_rules.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/widgets/common.dart';

/// The dates, guests and rooms of a booking.
class TripFields extends StatefulWidget {
  const TripFields({super.key, required this.draft, required this.onChanged});

  final BookingDraft draft;
  final VoidCallback onChanged;

  @override
  State<TripFields> createState() => _TripFieldsState();
}

class _TripFieldsState extends State<TripFields> {
  BookingDraft get _draft => widget.draft;

  void _change(VoidCallback change) {
    setState(change);
    widget.onChanged();
  }

  Future<void> _pickDates() async {
    final today = DateTime.now().dateOnly;
    final last = today.addDays(540);
    if (_draft.isPackage) {
      final first = _draft.earliest;
      final date = await showDatePicker(
        context: context,
        firstDate: first,
        lastDate: last,
        initialDate: _draft.start ?? first,
        helpText: 'Travel start date',
      );
      if (date != null) _change(() => _draft.start = date);
      return;
    }
    final range = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: last,
      initialDateRange: _draft.start == null
          ? null
          : DateTimeRange(start: _draft.start!, end: _draft.end),
      helpText: 'Check-in and check-out',
    );
    if (range == null || !mounted) return;
    final nights = range.start.daysUntil(range.end);
    if (nights < 1) {
      context.showMessage('Check-out must be after check-in.');
      return;
    }
    _change(() {
      _draft.start = range.start;
      _draft.stayNights = nights;
    });
  }

  void _setAdults(int adults) => _change(() {
    _draft.adults = adults;
    if (_draft.rooms < _draft.minRooms) _draft.rooms = _draft.minRooms;
    if (_draft.rooms > adults) _draft.rooms = adults;
  });

  @override
  Widget build(BuildContext context) {
    final start = _draft.start;
    final isPackage = _draft.isPackage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('When'),
        PickerField(
          label: isPackage ? 'Travel start date' : 'Check-in and check-out',
          hint: 'Select date',
          icon: Icons.calendar_month_rounded,
          value: start == null
              ? null
              : '${start.readable} to ${_draft.end.readable}',
          onTap: _pickDates,
        ),
        if (start != null)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 4),
            child: Text(plural(_draft.nights, 'night')),
          ),
        const SectionTitle('Who'),
        Panel(
          child: Column(
            children: [
              CountStepper(
                label: 'Adults',
                hint: '12 years and above',
                value: _draft.adults,
                min: 1,
                max: isPackage ? 20 : _draft.maxAdults,
                onChanged: _setAdults,
              ),
              CountStepper(
                label: 'Children',
                hint: '2 to 11 years',
                value: _draft.children,
                max: 10,
                onChanged: (count) => _change(() => _draft.children = count),
              ),
              if (!isPackage)
                CountStepper(
                  label: 'Rooms',
                  hint: 'Up to ${BookingRules.adultsPerRoom} adults a room',
                  value: _draft.rooms,
                  min: _draft.minRooms,
                  max: min(_draft.adults, _draft.maxRooms),
                  onChanged: (count) => _change(() => _draft.rooms = count),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
