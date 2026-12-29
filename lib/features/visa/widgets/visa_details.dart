import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/support/screens/enquiry_screen.dart';
import 'package:tripquickly/features/visa/data/visa_catalog.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/widgets/common.dart';

void openVisaEnquiry(
  BuildContext context,
  VisaCountry country, [
  VisaService? service,
]) => context.open<void>(
  EnquiryScreen(
    type: EnquiryScreen.visa,
    destination: country.place.name,
    about: service?.name,
  ),
);

/// The visa services for one country, and what to prepare.
class VisaDetails extends StatelessWidget {
  const VisaDetails(this.country, {super.key});

  final VisaCountry country;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Panel(
        child: Column(
          children: [
            InfoRow('Country', country.place.region),
            InfoRow('Usual type', country.visaType),
            InfoRow('Longest stay', country.maxStay),
          ],
        ),
      ),
      const SectionTitle('Visa services'),
      for (final service in country.services)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: VisaServicePanel(
            service,
            onTap: () => openVisaEnquiry(context, country, service),
          ),
        ),
      const SectionTitle('Papers to keep ready'),
      BulletList(country.documents, icon: Icons.description_outlined),
      const SizedBox(height: 14),
      const Notice(
        'These are sample prices and times. Visa rules change often, so please '
        'check them with our travel expert before you book.',
      ),
    ],
  );
}

/// One visa service with its times and price.
class VisaServicePanel extends StatelessWidget {
  const VisaServicePanel(this.service, {super.key, required this.onTap});

  final VisaService service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Panel(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  service.name,
                  style: TextStyle(
                    color: colors.onPrimaryContainer,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Icon(Icons.adaptive.arrow_forward_rounded, color: colors.primary),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Tag(service.stay, icon: Icons.event_available_outlined),
              Tag(service.processing, icon: Icons.schedule_rounded),
            ],
          ),
          Text(
            '${service.price.rupees} per person',
            style: TextStyle(
              color: colors.onPrimaryContainer,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
