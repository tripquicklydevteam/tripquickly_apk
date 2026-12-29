import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/destinations/screens/destination_detail_screen.dart';
import 'package:tripquickly/features/destinations/widgets/destination_tile.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';

class DestinationListScreen extends StatelessWidget {
  const DestinationListScreen({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Destinations',
    bands: [
      for (final (title, isInternational) in const [
        ('In India', false),
        ('International', true),
      ])
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(title),
            _cards(isInternational: isInternational),
          ],
        ),
    ],
    children: const [],
  );

  Widget _cards({required bool isInternational}) => TileGrid(
    children: [
      for (final place in Catalog.destinations)
        if (place.isInternational == isInternational) DestinationTile(place),
    ],
  );
}

class DestinationGrid extends StatelessWidget {
  const DestinationGrid({super.key, required this.isInternational});

  final bool isInternational;

  @override
  Widget build(BuildContext context) => TileGrid(
    children: [
      for (final place in Catalog.destinations)
        if (place.isInternational == isInternational)
          PhotoTile(
            image: place.image,
            title: place.name,
            subtitle: place.region,
            onTap: () =>
                context.open<void>(DestinationDetailScreen(destination: place)),
          ),
    ],
  );
}
