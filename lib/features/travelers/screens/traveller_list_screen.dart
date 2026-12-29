import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/travelers/screens/traveller_form_screen.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/account.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/gradient_button.dart';

class TravellerListScreen extends StatelessWidget {
  const TravellerListScreen({super.key});

  Future<void> _remove(BuildContext context, Traveller traveller) async {
    final isSure = await confirm(
      context,
      title: 'Remove traveller?',
      message: '${traveller.name} will be removed from your saved list.',
      action: 'Remove',
    );
    if (isSure) session.removeTraveller(traveller);
  }

  @override
  Widget build(BuildContext context) => SessionBuilder(
    builder: (context, session) => AppPage(
      title: 'Saved Travellers',
      bottom: GradientButton(
        label: 'Add Traveller',
        onPressed: () => context.open<Traveller>(const TravellerFormScreen()),
      ),
      children: [
        if (session.travellers.isEmpty)
          const EmptyState(
            icon: Icons.groups_outlined,
            title: 'No travellers yet',
            message: 'Save family and friends once to book faster next time.',
          )
        else
          MenuCard(
            items: [
              for (final traveller in session.travellers)
                ListTile(
                  leading: const Icon(Icons.person_outline_rounded),
                  title: Text(traveller.name),
                  subtitle: Text(travellerDetails(traveller)),
                  onTap: () => context.open<Traveller>(
                    TravellerFormScreen(traveller: traveller),
                  ),
                  trailing: IconButton(
                    tooltip: 'Remove ${traveller.name}',
                    onPressed: () => _remove(context, traveller),
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ),
            ],
          ),
      ],
    ),
  );
}
