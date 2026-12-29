import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/widgets/facility_icons.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/models/trip_plan.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';
import 'package:tripquickly/shared/widgets/section_tint.dart';

/// A list of packages or stays, in two columns when there is room.
class ListingTickets extends StatelessWidget {
  const ListingTickets(this.listings, {super.key, this.trip});

  static const _gap = 18.0;

  final Iterable<Listing> listings;

  /// The dates and guests searched for, passed on to the booking.
  final TripPlan? trip;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final items = listings.toList();
      Widget ticket(int i) =>
          ListingTicket(items[i], color: sectionTint(context, i), trip: trip);
      final isWide = constraints.maxWidth >= 640;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: [
          if (!isWide)
            for (var i = 0; i < items.length; i++) ticket(i)
          else
            for (var i = 0; i < items.length; i += 2)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _gap,
                  children: [
                    Expanded(child: ticket(i)),
                    Expanded(
                      child: i + 1 < items.length
                          ? ticket(i + 1)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
        ],
      );
    },
  );
}

/// A package or stay as a travel ticket: photos to swipe, what it is, and the
/// price on the part below the tear line.
class ListingTicket extends StatelessWidget {
  const ListingTicket(
    this.listing, {
    super.key,
    required this.color,
    this.trip,
  });

  static const _photoHeight = 190.0;

  /// As many facts as fit in one or two lines.
  static const _maxFacts = 4;

  final Listing listing;
  final Color color;
  final TripPlan? trip;

  @override
  Widget build(BuildContext context) {
    void open() => openListing(context, listing, trip: trip);
    // The tear line is this far from the bottom.
    final stub = MediaQuery.textScalerOf(context).scale(80).clamp(80.0, 120.0);
    return PhysicalShape(
      clipper: _TicketClipper(stub),
      clipBehavior: Clip.antiAlias,
      color: color,
      elevation: 4,
      shadowColor: const Color(0x8004356D),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: open,
          excludeFromSemantics: true,
          child: Column(
            // Keeps the price at the bottom beside a taller ticket.
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: _photoHeight,
                    child: _TicketPhotos(listing, onTap: open),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                    child: _details(context),
                  ),
                ],
              ),
              SizedBox(height: stub, child: _price(context, open)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _details(BuildContext context) {
    final item = listing;
    final colors = Theme.of(context).colorScheme;
    final facts = switch (item) {
      TourPackage() => item.includes,
      Stay() => item.amenities,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Expanded(
              child: Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.onPrimaryContainer,
                  fontSize: 20,
                  height: 1.2,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            if (item case Stay(:final rating?)) _rating(rating),
          ],
        ),
        const SizedBox(height: 6),
        _line(context, Icons.place_outlined, switch (item) {
          TourPackage() => item.destination,
          Stay() => item.area,
        }),
        if (item is TourPackage && item.route.isNotEmpty)
          _line(context, Icons.route_outlined, item.subtitle)
        else if (item is Stay && item.rating != null)
          _line(context, Icons.reviews_outlined, item.reviewsLabel),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final fact in facts.take(_maxFacts)) _fact(context, fact),
          ],
        ),
      ],
    );
  }

  Widget _rating(double rating) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.royalBlue,
      borderRadius: BorderRadius.circular(9),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        Text(
          '$rating',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w900,
          ),
        ),
        const Icon(Icons.star_rounded, size: 15, color: Colors.white),
      ],
    ),
  );

  Widget _line(BuildContext context, IconData icon, String text) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        spacing: 6,
        children: [
          Icon(icon, size: 17, color: colors.primary),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fact(BuildContext context, String label) {
    final colors = Theme.of(context).colorScheme;
    final isDark = colors.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 4, 9, 4),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.nightBorder.withValues(alpha: 0.6)
            : color == AppColors.paleSky
            ? Colors.white
            : AppColors.paleSky,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          Icon(facilityIcon(label), size: 15, color: colors.primary),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.onPrimaryContainer,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _price(BuildContext context, VoidCallback open) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return CustomPaint(
      painter: _TearLine(isDark ? AppColors.nightBorder : AppColors.sky),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 14, 10),
        child: Row(
          spacing: 10,
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: PriceLine(listing, scale: 0.95),
              ),
            ),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: _button(open),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _button(VoidCallback open) => Semantics(
    button: true,
    label: 'Open ${listing.title}',
    excludeSemantics: true,
    child: Material(
      type: MaterialType.transparency,
      child: Ink(
        height: 48,
        decoration: BoxDecoration(
          gradient: AppGradients.button,
          borderRadius: BorderRadius.circular(14),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: open,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Text(
                  listing is Stay ? 'View Rooms' : 'View Trip',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 19,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// The photos, with the discount, the wishlist button, how long or which class
/// it is, and dots for the photo that shows.
class _TicketPhotos extends StatefulWidget {
  const _TicketPhotos(this.listing, {required this.onTap});

  static const _max = 5;

  final Listing listing;
  final VoidCallback onTap;

  @override
  State<_TicketPhotos> createState() => _TicketPhotosState();
}

class _TicketPhotosState extends State<_TicketPhotos> {
  int _shown = 0;

  @override
  void didUpdateWidget(_TicketPhotos old) {
    super.didUpdateWidget(old);
    if (old.listing != widget.listing) _shown = 0;
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.listing;
    final photos = item.images.take(_TicketPhotos._max).toList();
    final (icon, label) = switch (item) {
      TourPackage() => (Icons.schedule_rounded, item.duration),
      Stay(:final stars?) => (Icons.star_rounded, '$stars Star'),
      Stay() => (Icons.cottage_rounded, item.rooms.first.name),
    };
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: widget.onTap,
          excludeFromSemantics: true,
          child: PageView(
            // Starts again when sorting puts another listing here.
            key: ValueKey(item.id),
            onPageChanged: (page) => setState(() => _shown = page),
            children: [
              for (final photo in photos)
                Photo(
                  photo,
                  cacheHeight: (280 * MediaQuery.devicePixelRatioOf(context))
                      .round(),
                ),
            ],
          ),
        ),
        // Keeps the white dots readable.
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 60,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x0004356D), Color(0x9904356D)],
                ),
              ),
            ),
          ),
        ),
        if (item.discountPercent > 0)
          Positioned(
            top: 14,
            left: 14,
            child: IgnorePointer(child: SaleBadge(item.discountPercent)),
          ),
        Positioned(top: 8, right: 8, child: WishButton(item, size: 42)),
        Positioned(
          left: 14,
          right: 14,
          bottom: 12,
          child: IgnorePointer(
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _chip(icon, label),
                  ),
                ),
                if (photos.length > 1) _dots(photos.length),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _chip(IconData icon, String label) => Container(
    padding: const EdgeInsets.fromLTRB(8, 5, 11, 5),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        Icon(icon, size: 16, color: AppColors.blue),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _dots(int count) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [
      for (var i = 0; i < count; i++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: i == _shown ? 16 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: i == _shown ? 1 : 0.6),
            borderRadius: BorderRadius.circular(99),
          ),
        ),
    ],
  );
}

/// Round corners, and a half circle cut from both sides at the tear line,
/// [stub] above the bottom.
class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper(this.stub);

  static const _notch = 10.0;

  final double stub;

  @override
  Path getClip(Size size) {
    final y = size.height - stub;
    return Path.combine(
      PathOperation.difference,
      Path()..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(22)),
      ),
      Path()
        ..addOval(Rect.fromCircle(center: Offset(0, y), radius: _notch))
        ..addOval(
          Rect.fromCircle(center: Offset(size.width, y), radius: _notch),
        ),
    );
  }

  @override
  bool shouldReclip(_TicketClipper old) => old.stub != stub;
}

/// Dashes along the top edge, between the two cuts.
class _TearLine extends CustomPainter {
  const _TearLine(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (var x = 18.0; x < size.width - 18; x += 10) {
      canvas.drawLine(Offset(x, 0), Offset(x + 5, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_TearLine old) => old.color != color;
}
