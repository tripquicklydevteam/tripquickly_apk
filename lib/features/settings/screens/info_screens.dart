import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/constants/app_images.dart';
import 'package:tripquickly/features/bookings/data/booking_rules.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'About Us',
    children: [
      Center(
        child: CircleAvatar(
          radius: 56,
          backgroundColor: Colors.white,
          child: Image.asset(
            AppImages.logo,
            width: 104,
            semanticLabel: 'TripQuickly',
          ),
        ),
      ),
      const SectionTitle('Our mission'),
      const Text(
        'To give our clients a better experience through excellent, personal '
        'service, using our local knowledge and trips that are socially and '
        'environmentally friendly. Every traveller is unique, so we shape '
        'each trip around you: a family vacation, a romantic getaway, an '
        'adventure or a relaxing retreat.',
        style: TextStyle(fontSize: 15, height: 1.55),
      ),
      const SectionTitle('Our vision'),
      const Text(
        'To provide travel experiences that create lifelong memories, and to '
        'be recognised nationally and internationally for excellent, '
        'responsible customer service.',
        style: TextStyle(fontSize: 15, height: 1.55),
      ),
      const SectionTitle('TripQuickly in numbers'),
      const Panel(
        child: Column(
          children: [
            InfoRow('Tours completed', '300+'),
            InfoRow('Happy customers', '5,000+'),
            InfoRow('Awesome places', '100+'),
            InfoRow('Team members', '50+'),
          ],
        ),
      ),
    ],
  );
}

class PolicyScreen extends StatelessWidget {
  const PolicyScreen({super.key});

  @override
  Widget build(BuildContext context) => const AppPage(
    title: 'Policies',
    children: [
      SectionTitle('Paying for a package'),
      BulletList(BookingRules.paymentPolicy, icon: Icons.payments_outlined),
      SectionTitle('Cancelling a package'),
      BulletList(
        BookingRules.packageCancellationPolicy,
        icon: Icons.event_busy_outlined,
      ),
      SectionTitle('Cancelling a hotel or homestay'),
      BulletList(
        BookingRules.stayCancellationPolicy,
        icon: Icons.event_busy_outlined,
      ),
      SizedBox(height: 16),
      Notice('Refunds are added to your wallet as TQ Coins. 1 coin = ₹1.'),
    ],
  );
}
