import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/bookings/data/booking_draft.dart';
import 'package:tripquickly/features/bookings/screens/review_booking_screen.dart';
import 'package:tripquickly/features/bookings/widgets/booking_widgets.dart';
import 'package:tripquickly/features/travelers/screens/traveller_form_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/account.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/gradient_button.dart';

/// Step 2: who is travelling. A package needs everyone's name; a stay needs
/// only the main guest.
class GuestsScreen extends StatefulWidget {
  const GuestsScreen({super.key, required this.draft});

  final BookingDraft draft;

  @override
  State<GuestsScreen> createState() => _GuestsScreenState();
}

class _GuestsScreenState extends State<GuestsScreen> {
  late final Set<String> _selected = {
    for (final traveller in widget.draft.travellers) traveller.id,
  };

  List<Traveller> get _chosen => [
    for (final traveller in session.travellers)
      if (_selected.contains(traveller.id)) traveller,
  ];

  Future<void> _add() async {
    final added = await context.open<Traveller>(const TravellerFormScreen());
    if (added != null && mounted) setState(() => _selected.add(added.id));
  }

  String? get _problem {
    final draft = widget.draft;
    final chosen = _chosen;
    if (!draft.isPackage) {
      return chosen.any((traveller) => !traveller.isChild)
          ? null
          : 'Please select an adult as the main guest.';
    }
    final children = chosen.where((traveller) => traveller.isChild).length;
    final adults = chosen.length - children;
    return adults == draft.adults && children == draft.children
        ? null
        : 'Please select ${guestLabel(draft.adults, draft.children)}. You '
              'have selected ${guestLabel(adults, children)}.';
  }

  void _continue() {
    if (_problem case final problem?) {
      context.showMessage(problem);
      return;
    }
    widget.draft.travellers = _chosen;
    context.open<void>(ReviewBookingScreen(draft: widget.draft));
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    return SessionBuilder(
      builder: (context, session) => AppPage(
        title: 'Guest Details',
        bottom: GradientButton(label: 'Continue', onPressed: _continue),
        children: [
          const BookingSteps(1),
          Notice(
            draft.isPackage
                ? 'Select ${guestLabel(draft.adults, draft.children)}. Use '
                      'names as on their government ID.'
                : 'Select the main guest, with their name as on their '
                      'government ID.',
          ),
          const SizedBox(height: 16),
          if (session.travellers.isNotEmpty) ...[
            MenuCard(
              items: [
                for (final traveller in session.travellers)
                  CheckboxListTile(
                    value: _selected.contains(traveller.id),
                    title: Text(traveller.name),
                    subtitle: Text(travellerDetails(traveller)),
                    onChanged: (isOn) => setState(
                      () => isOn!
                          ? _selected.add(traveller.id)
                          : _selected.remove(traveller.id),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          OutlinedButton.icon(
            onPressed: _add,
            icon: const Icon(Icons.person_add_alt_rounded),
            label: const Text('Add Traveller'),
          ),
        ],
      ),
    );
  }
}
