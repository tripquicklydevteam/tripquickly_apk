import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/support/screens/enquiry_screen.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/detail_page.dart';
import 'package:tripquickly/shared/widgets/listing_tickets.dart';

/// A place, with the packages and stays that can be booked there.
class DestinationDetailScreen extends StatelessWidget {
  const DestinationDetailScreen({
    super.key,
    required this.destination,
    this.type,
  });

  final Destination destination;

  /// Shows only the packages of this type.
  final PackageType? type;

  @override
  Widget build(BuildContext context) {
    bool isHere(Listing item) => item.destination == destination.name;
    final packages = Catalog.packages
        .where(isHere)
        .where((package) => type == null || package.type == type);
    final stays = Catalog.stays.where(isHere);

    return DetailPage(
      title: destination.name,
      images: [destination.image],
      children: [
        Text(
          destination.about,
          style: const TextStyle(fontSize: 16, height: 1.5),
        ),
        if (packages.isNotEmpty) ...[
          SectionTitle(type == null ? 'Holiday packages' : '${type!.label}s'),
          ListingTickets(packages),
        ],
        if (stays.isNotEmpty) ...[
          const SectionTitle('Places to stay'),
          ListingTickets(stays),
        ],
        if (packages.isEmpty)
          EmptyState(
            icon: Icons.travel_explore_rounded,
            title: 'Plan a ${destination.name} trip',
            message:
                'Tell us your dates and budget, and our travel expert will '
                'send you a plan and price.',
            action: 'Ask for a Quote',
            onAction: () => context.open<void>(
              EnquiryScreen(destination: destination.name),
            ),
          ),
      ],
    );
  }
}
