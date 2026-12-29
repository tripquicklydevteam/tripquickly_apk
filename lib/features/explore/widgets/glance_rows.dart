import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/explore/widgets/glance.dart';
import 'package:tripquickly/features/home/widgets/holiday_packages.dart';
import 'package:tripquickly/features/home/widgets/stay_sections.dart';
import 'package:tripquickly/features/visa/data/visa_catalog.dart';
import 'package:tripquickly/features/visa/widgets/visa_details.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/filter_bar.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';
import 'package:tripquickly/shared/widgets/notched_photo.dart';

/// Photo cards with a cut-out corner that scroll sideways. Only those near the
/// screen are built.
class _CardRow extends StatelessWidget {
  const _CardRow({required this.count, required this.builder});

  static const cardWidth = 164.0;

  /// As in [PackageTile] and [StayTile].
  static const photoRatio = 0.8;
  static const maxTextScale = 1.3;

  final int count;
  final IndexedWidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final text = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: maxTextScale)
        .scale(1);
    return SizedBox(
      // The photo, then the old and the new price.
      height: cardWidth / photoRatio + 18 + 48 * text,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: EdgeInsets.zero,
        itemCount: count,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) => Align(
          alignment: Alignment.topCenter,
          child: SizedBox(width: cardWidth, child: builder(context, index)),
        ),
      ),
    );
  }
}

/// Packages or stays side by side, as the tiles of the grid view.
class ListingRow extends StatelessWidget {
  const ListingRow(this.listings, {super.key});

  final List<Listing> listings;

  @override
  Widget build(BuildContext context) => _CardRow(
    count: listings.length,
    builder: (context, index) => switch (listings[index]) {
      final TourPackage package => PackageTile(package),
      final Stay stay => StayTile(stay),
    },
  );
}

/// A visa service that looks like a [PackageTile].
class _VisaTile extends StatelessWidget {
  const _VisaTile(this.country, this.service);

  final VisaCountry country;
  final VisaService service;

  @override
  Widget build(BuildContext context) {
    void open() => openVisaEnquiry(context, country, service);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _CardRow.maxTextScale,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: _CardRow.photoRatio,
            child: NotchedPhoto(
              image: country.place.image,
              label: 'Enquire about ${service.name}, ${country.place.name}',
              onTap: open,
              corner: 22,
              elevation: 4,
              buttonSize: 42,
              cacheHeight: (230 * MediaQuery.devicePixelRatioOf(context))
                  .round(),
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
                Positioned(left: 12, right: 12, bottom: 12, child: _details()),
              ],
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            // The arrow button does the same for screen readers.
            excludeFromSemantics: true,
            onTap: open,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 8, 0, 8),
              child: SalePrice(
                price: service.price,
                oldPrice: service.price,
                scale: 0.9,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _details() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        service.name,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          height: 1.15,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 4),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(service.processing, style: _small),
      ),
      // Keeps the lines above the cut-out corner.
      const SizedBox(height: 16),
      Padding(
        // Ends before the cut-out corner.
        padding: const EdgeInsets.only(right: 46),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              const Icon(Icons.place_rounded, size: 17, color: AppColors.cyan),
              const SizedBox(width: 3),
              Text(country.place.name, style: _small),
            ],
          ),
        ),
      ),
    ],
  );

  static const _small = TextStyle(
    color: Colors.white,
    fontSize: 13,
    fontWeight: FontWeight.w700,
  );
}

/// Every visa service side by side. Each opens an enquiry.
class VisaServiceRow extends StatelessWidget {
  const VisaServiceRow({super.key});

  @override
  Widget build(BuildContext context) {
    final services = [
      for (final country in visaCountries)
        for (final service in country.services) (country, service),
    ];
    return _CardRow(
      count: services.length,
      builder: (context, index) {
        final (country, service) = services[index];
        return _VisaTile(country, service);
      },
    );
  }
}

/// A one-tap filter for [EveryListing].
typedef GlanceFilter = ({
  String label,
  IconData icon,
  bool Function(Listing) test,
});

/// Everything of one part side by side, with filters above.
class EveryListing extends StatefulWidget {
  const EveryListing({
    super.key,
    required this.title,
    required this.listings,
    required this.filters,
    required this.onViewAll,
  });

  final String title;
  final List<Listing> listings;
  final List<GlanceFilter> filters;
  final VoidCallback onViewAll;

  @override
  State<EveryListing> createState() => _EveryListingState();
}

class _EveryListingState extends State<EveryListing> {
  /// Null shows everything.
  String? _open;

  @override
  Widget build(BuildContext context) {
    // Without those that would show nothing.
    final filters = [
      for (final filter in widget.filters)
        if (widget.listings.any(filter.test)) filter,
    ];
    final open = filters.where((filter) => filter.label == _open).firstOrNull;
    final shown = [
      for (final item in widget.listings)
        if (open == null || open.test(item)) item,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlanceHeading(widget.title, shown.length, onTap: widget.onViewAll),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            spacing: 8,
            children: [
              BarChip(
                icon: Icons.apps_rounded,
                label: 'All',
                isOn: open == null,
                isToggle: true,
                onTap: () => setState(() => _open = null),
              ),
              for (final filter in filters)
                BarChip(
                  icon: filter.icon,
                  label: filter.label,
                  isOn: filter == open,
                  isToggle: true,
                  onTap: () => setState(() => _open = filter.label),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Starts at the first card again for each filter.
        KeyedSubtree(key: ValueKey(open?.label), child: ListingRow(shown)),
      ],
    );
  }
}
