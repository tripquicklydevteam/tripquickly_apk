import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/listing_tickets.dart';

/// A few hotels or homestays that have something in common.
class StayCollectionScreen extends StatelessWidget {
  const StayCollectionScreen({
    super.key,
    required this.title,
    required this.stays,
  });

  final String title;
  final List<Stay> stays;

  @override
  Widget build(BuildContext context) =>
      AppPage(title: title, children: [ListingTickets(stays)]);
}
