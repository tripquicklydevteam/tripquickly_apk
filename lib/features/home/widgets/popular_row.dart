import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';

/// A package on one line: photo, name and place, and its price.
class PopularRow extends StatelessWidget {
  const PopularRow(this.package, {super.key});

  final TourPackage package;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final small = TextStyle(color: colors.onSurfaceVariant, fontSize: 13);
    return Card(
      child: InkWell(
        onTap: () => openListing(context, package),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 92,
                  height: 84,
                  child: Stack(
                    children: [
                      Photo(package.image),
                      if (package.discountPercent > 0)
                        Positioned(
                          left: 5,
                          top: 5,
                          right: 5,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: HighlightBadge(
                              '${package.discountPercent}% OFF',
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      package.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onPrimaryContainer,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          size: 15,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            package.destination,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: small,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(package.duration, style: small),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 84),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      Text('From', style: small),
                      Text(
                        package.price.rupees,
                        style: TextStyle(
                          color: colors.primary,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(package.priceUnit, style: small),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
