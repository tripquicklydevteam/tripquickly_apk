import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/visa/data/visa_catalog.dart';
import 'package:tripquickly/features/visa/widgets/visa_details.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';

/// The visa services of one kind, by country. Each opens an enquiry.
class VisaKindScreen extends StatelessWidget {
  const VisaKindScreen(this.kind, {super.key});

  final VisaKind kind;

  @override
  Widget build(BuildContext context) => AppPage(
    title: kind.label,
    children: [
      for (final (country, services) in kind.services) ...[
        SectionTitle(country.place.name),
        for (final service in services)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: VisaServicePanel(
              service,
              onTap: () => openVisaEnquiry(context, country, service),
            ),
          ),
      ],
      const Notice(
        'These are sample prices and times. Visa rules change often, so please '
        'check them with our travel expert before you book.',
      ),
    ],
  );
}
