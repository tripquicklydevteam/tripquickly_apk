import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';
import 'package:tripquickly/shared/widgets/notched_photo.dart';

/// Large photo cards, each with an arrow button set into a cut-out corner.
class ExploreCards extends StatelessWidget {
  const ExploreCards(this.packages, {super.key});

  final List<TourPackage> packages;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    clipBehavior: Clip.none,
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
    child: Row(
      spacing: 16,
      children: [for (final package in packages) ExploreCard(package)],
    ),
  );
}

class ExploreCard extends StatelessWidget {
  const ExploreCard(this.package, {super.key});

  final TourPackage package;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 256,
    height: 270,
    child: NotchedPhoto(
      image: package.image,
      label: 'Open ${package.title}',
      onTap: () => openListing(context, package),
      elevation: 5,
      background: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(0, -0.35),
              end: Alignment.bottomCenter,
              colors: [Color(0x0004356D), Color(0xF004356D)],
            ),
          ),
        ),
        Positioned(left: 18, right: 18, bottom: 16, child: _details()),
        if (package.discountPercent > 0)
          Positioned(
            top: 14,
            right: 14,
            child: HighlightBadge('${package.discountPercent}% OFF'),
          ),
      ],
    ),
  );

  Widget _details() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Explore\n${package.destination}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 25,
          fontWeight: FontWeight.w900,
          height: 1.12,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        '${plural(package.days, 'day')} • ${package.price.rupees}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        semanticsLabel:
            '${plural(package.days, 'day')}, ${package.price.rupees} '
            '${package.priceUnit}',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 10),
      IncludesIcons(package.includes),
    ],
  );
}
