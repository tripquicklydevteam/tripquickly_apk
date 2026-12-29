import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/destinations/screens/destination_listing_screen.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';
import 'package:tripquickly/shared/widgets/section_tint.dart';

/// Destinations two in a row, or four on tablets.
class PlaceGrid extends StatelessWidget {
  const PlaceGrid({
    super.key,
    required this.category,
    required this.places,
    this.isTinted = false,
  });

  static const _gap = 12.0;

  final TravelCategory category;
  final List<Destination> places;

  /// For the plain page, where the cards take turns in three shades.
  final bool isTinted;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= 600 ? 4 : 2;
      final width = (constraints.maxWidth - _gap * (columns - 1)) / columns;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _gap,
        children: [
          for (var row = 0; row < places.length; row += columns)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _gap,
                children: [
                  for (final (i, place)
                      in places.skip(row).take(columns).indexed)
                    PlaceCard(
                      category: category,
                      place: place,
                      width: width,
                      color: isTinted ? sectionTint(context, row + i) : null,
                    ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

/// A destination in one category: its photo, with the category's icon in a
/// ring on the edge, as on the Home cards. Opens what can be booked there.
class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.category,
    required this.place,
    required this.width,
    this.color,
  });

  static const _ringSize = 44.0;

  final TravelCategory category;
  final Destination place;
  final double width;

  /// The usual card colour when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final line = isDark ? AppColors.nightBorder : AppColors.sky;
    final photoHeight = width * 0.82;
    final (offer, price) = category.offerIn(place);
    final small = TextStyle(color: colors.onSurfaceVariant, fontSize: 13);
    return SizedBox(
      width: width,
      child: Card(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: line, width: 1.5),
        ),
        child: Semantics(
          button: true,
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: photoHeight, child: Photo(place.image)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Padding(
                          // Stays clear of the ring.
                          padding: const EdgeInsets.only(right: _ringSize),
                          child: _line(
                            place.name,
                            TextStyle(
                              color: colors.onPrimaryContainer,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        Text(
                          place.region,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: small,
                        ),
                        const SizedBox(height: 4),
                        _line(offer, small),
                        _line(
                          price,
                          TextStyle(
                            color: colors.primary,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Positioned(
                right: 10,
                top: photoHeight - _ringSize / 2,
                child: Container(
                  width: _ringSize,
                  height: _ringSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.cardTheme.color,
                    border: Border.all(color: line, width: 1.5),
                  ),
                  child: Icon(category.icon, size: 22, color: colors.primary),
                ),
              ),
              Positioned.fill(
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: () => context.open<void>(
                      DestinationListingScreen(
                        category: category,
                        place: place,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Always one whole line, made smaller when there is no room.
  Widget _line(String text, TextStyle style) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, maxLines: 1, softWrap: false, style: style),
  );
}
