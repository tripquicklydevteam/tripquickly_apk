import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/destinations/screens/destination_detail_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/notched_photo.dart';

/// A destination in a grid, with what can be booked there on its photo.
class DestinationTile extends StatelessWidget {
  const DestinationTile(this.place, {super.key});

  final Destination place;

  @override
  Widget build(BuildContext context) {
    bool isHere(Listing item) => item.destination == place.name;
    final packages = Catalog.packages.where(isHere);
    final stays = Catalog.stays.where(isHere).length;
    final prices = packages.map((package) => package.price).toList()..sort();
    const small = TextStyle(
      color: Colors.white,
      fontSize: 13,
      height: 1.35,
      fontWeight: FontWeight.w700,
    );
    return AspectRatio(
      aspectRatio: 0.8,
      child: NotchedPhoto(
        image: place.image,
        label: 'Open ${place.name}',
        onTap: () =>
            context.open<void>(DestinationDetailScreen(destination: place)),
        corner: 22,
        elevation: 4,
        buttonSize: 42,
        // Many photos are open at once.
        cacheHeight: (230 * MediaQuery.devicePixelRatioOf(context)).round(),
        background: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(0, -0.45),
                end: Alignment.bottomCenter,
                colors: [Color(0x0004356D), Color(0xF004356D)],
              ),
            ),
          ),
          Positioned(
            left: 12,
            // Ends before the cut-out corner.
            right: 54,
            bottom: 12,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (packages.isNotEmpty)
                      Text(plural(packages.length, 'package'), style: small),
                    if (stays > 0) Text(plural(stays, 'stay'), style: small),
                    Text(
                      prices.isEmpty
                          ? 'Ask for a quote'
                          : 'From ${prices.first.rupees}',
                      style: small,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
