import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/destinations/screens/destination_listing_screen.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';

/// One category on the Home page, with a row of its own destinations.
class CategorySection extends StatelessWidget {
  const CategorySection(this.category, {super.key, this.isTinted = false});

  final TravelCategory category;

  /// Gives every other section a soft background, to keep them apart.
  final bool isTinted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: isTinted
          ? colors.primaryContainer.withValues(alpha: 0.5)
          : Colors.transparent,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 752),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 16, right: 8),
                  child: _title(context, colors),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      for (final place in category.places)
                        DestinationCard(category: category, place: place),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _title(BuildContext context, ColorScheme colors) => Row(
    children: [
      Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          gradient: AppGradients.hero,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(category.icon, size: 23, color: Colors.white),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                category.title,
                style: TextStyle(
                  color: colors.onPrimaryContainer,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Text(
              category.tagline,
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
          ],
        ),
      ),
      TextButton(
        onPressed: () => context.open<void>(category.allScreen),
        child: Text('View all', semanticsLabel: 'View all, ${category.title}'),
      ),
    ],
  );
}

/// A destination in one category. Opens what that category has there.
class DestinationCard extends StatelessWidget {
  const DestinationCard({
    super.key,
    required this.category,
    required this.place,
  });

  final TravelCategory category;
  final Destination place;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final (offer, price) = category.offerIn(place);
    return SizedBox(
      width: 168,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: isDark ? AppColors.nightBorder : AppColors.sky,
          ),
        ),
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: () => context.open<void>(
              DestinationListingScreen(category: category, place: place),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 124, child: _photo()),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 3,
                    children: [
                      Text(
                        offer,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        price,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.onPrimaryContainer,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _photo() => Stack(
    fit: StackFit.expand,
    children: [
      Ink.image(image: AssetImage(place.image), fit: BoxFit.cover),
      // A shadow falling from the top edge.
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment(0, 0.3),
            colors: [Color(0xD9021F40), Color(0x00021F40)],
          ),
        ),
      ),
      Align(
        alignment: Alignment.topRight,
        child: Container(
          margin: const EdgeInsets.only(top: 12, left: 12),
          padding: const EdgeInsets.fromLTRB(12, 5, 10, 5),
          decoration: const BoxDecoration(
            color: AppColors.blue,
            borderRadius: BorderRadius.horizontal(left: Radius.circular(10)),
          ),
          child: Text(
            place.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    ],
  );
}
