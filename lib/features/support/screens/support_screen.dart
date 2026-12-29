import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/constants/contacts.dart';
import 'package:tripquickly/core/utils/contact_launcher.dart';
import 'package:tripquickly/features/support/screens/enquiry_screen.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';

/// Contact options, questions and offices.
class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  /// From the website's home page.
  static const _questions = [
    (
      question: 'What types of holiday packages do you offer?',
      answer:
          'Hill stations, beach getaways, offbeat destinations, honeymoon '
          'specials, pilgrimage tours, and national and international tours.',
    ),
    (
      question: 'Can I customise my itinerary?',
      answer:
          'Yes. Send us an enquiry with your interests and dates, and we will '
          'plan a trip to match.',
    ),
    (
      question: 'What is included in a package?',
      answer:
          'Usually your stay, meals, transport and sightseeing. Each package '
          'page lists exactly what is included.',
    ),
    (
      question: 'How do I pay for a package?',
      answer:
          'In four parts of 25%: at booking, then by 60, 30 and 7 days before '
          'travel. You can also pay everything at once.',
    ),
    (
      question: 'What happens if I cancel?',
      answer:
          'Open the trip under My Trips to see the charge first. The refund is '
          'added to your wallet as TQ Coins.',
    ),
  ];

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Help and Support',
    children: [
      MenuCard(
        items: [
          MenuItem(
            icon: Icons.call_outlined,
            title: 'Call us',
            subtitle: '+91 ${Contacts.phone}',
            onTap: () => ContactLauncher.call(context, Contacts.phone),
          ),
          MenuItem(
            icon: Icons.phone_in_talk_outlined,
            title: 'Second number',
            subtitle: '+91 ${Contacts.secondPhone}',
            onTap: () => ContactLauncher.call(context, Contacts.secondPhone),
          ),
          MenuItem(
            icon: Icons.chat_outlined,
            title: 'WhatsApp',
            subtitle: '+91 ${Contacts.phone}',
            onTap: () => ContactLauncher.whatsApp(context, Contacts.phone),
          ),
          MenuItem(
            icon: Icons.mail_outline_rounded,
            title: 'Email',
            subtitle: Contacts.email,
            onTap: () => ContactLauncher.email(context, Contacts.email),
          ),
          MenuItem(
            icon: Icons.edit_note_rounded,
            title: 'Send an enquiry',
            subtitle: 'Our travel expert will call you back',
            onTap: () => context.open<void>(const EnquiryScreen()),
          ),
        ],
      ),
      const SectionTitle('Common questions'),
      MenuCard(
        items: [
          for (final item in _questions)
            ExpansionTile(
              shape: const Border(),
              title: Text(
                item.question,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedAlignment: Alignment.centerLeft,
              children: [
                Text(item.answer, style: const TextStyle(height: 1.45)),
              ],
            ),
        ],
      ),
      const SectionTitle('Our offices'),
      MenuCard(
        items: [
          for (final office in Contacts.offices)
            MenuItem(
              icon: Icons.storefront_outlined,
              title: office.name,
              subtitle: '${office.address}\n+91 ${office.phone}',
              onTap: () => ContactLauncher.call(context, office.phone),
            ),
        ],
      ),
    ],
  );
}
