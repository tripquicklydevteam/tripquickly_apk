import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/bookings/data/booking_draft.dart';
import 'package:tripquickly/features/bookings/screens/guests_screen.dart';
import 'package:tripquickly/features/bookings/widgets/booking_widgets.dart';
import 'package:tripquickly/features/bookings/widgets/trip_fields.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/gradient_button.dart';

/// Step 1: dates, guests and rooms.
class TripDetailsScreen extends StatefulWidget {
  const TripDetailsScreen({super.key, required this.draft});

  final BookingDraft draft;

  @override
  State<TripDetailsScreen> createState() => _TripDetailsScreenState();
}

class _TripDetailsScreenState extends State<TripDetailsScreen> {
  BookingDraft get _draft => widget.draft;

  void _continue() {
    if (_draft.start == null) {
      context.showMessage('Please select your dates.');
      return;
    }
    context.open<void>(GuestsScreen(draft: _draft));
  }

  @override
  Widget build(BuildContext context) {
    final isPackage = _draft.isPackage;
    return AppPage(
      title: isPackage ? 'Plan Your Trip' : 'Plan Your Stay',
      bottom: PriceBar(
        price: (_draft.base + _draft.extrasTotal).rupees,
        note: isPackage
            ? 'for ${guestLabel(_draft.adults, _draft.children)}'
            : 'for ${plural(_draft.nights, 'night')} + taxes',
        action: GradientButton(label: 'Continue', onPressed: _continue),
      ),
      children: [
        const BookingSteps(0),
        ListingSummary(
          listing: _draft.listing,
          details: _draft.room?.name ?? _draft.listing.subtitle,
        ),
        TripFields(draft: _draft, onChanged: () => setState(() {})),
      ],
    );
  }
}
