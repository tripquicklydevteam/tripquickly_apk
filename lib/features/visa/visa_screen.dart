import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/destinations/screens/category_destinations_screen.dart';
import 'package:tripquickly/features/support/screens/enquiry_screen.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/gradient_button.dart';

/// Help with a visa, by enquiry. Each country has a page with its services.
class VisaScreen extends StatelessWidget {
  const VisaScreen({super.key});

  /// What to know before asking.
  static const help = <Widget>[
    Notice(
      'Tell us where you are going, and our travel expert will call you '
      'about the visa.',
    ),
    SectionTitle('Papers most countries ask for'),
    BulletList([
      'Passport, usually valid for 6 months after your trip',
      'Recent passport-size photos',
      'Return tickets and hotel bookings',
      'Bank statements',
    ], icon: Icons.description_outlined),
    SizedBox(height: 14),
    Notice(
      'The exact papers, fee and time depend on the country. Please check '
      'them with our travel expert before you book.',
    ),
  ];

  @override
  Widget build(BuildContext context) => CategoryDestinationsScreen(
    category: TravelCategory.visa,
    bottom: GradientButton(
      label: 'Enquire Now',
      onPressed: () =>
          context.open<void>(const EnquiryScreen(type: EnquiryScreen.visa)),
    ),
    footer: const [SizedBox(height: 16), ...help],
  );
}
