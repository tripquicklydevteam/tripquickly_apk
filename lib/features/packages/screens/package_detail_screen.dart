import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/bookings/data/booking_draft.dart';
import 'package:tripquickly/features/bookings/data/booking_rules.dart';
import 'package:tripquickly/shared/widgets/facility_icons.dart';
import 'package:tripquickly/features/hotels/widgets/hotel_sections.dart';
import 'package:tripquickly/features/reviews/screens/listing_reviews_screen.dart';
import 'package:tripquickly/features/support/widgets/expert_sheet.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/models/trip_plan.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';
import 'package:tripquickly/shared/widgets/listing_page.dart';
import 'package:tripquickly/shared/widgets/listing_summary.dart';

/// A holiday package, laid out like the page of a hotel.
class PackageDetailScreen extends StatefulWidget {
  const PackageDetailScreen({super.key, required this.package, this.trip});

  final TourPackage package;

  /// The date and guests searched for.
  final TripPlan? trip;

  @override
  State<PackageDetailScreen> createState() => _PackageDetailScreenState();
}

class _PackageDetailScreenState extends State<PackageDetailScreen> {
  late final _draft = BookingDraft(widget.package, trip: widget.trip);

  final _page = GlobalKey<ListingPageState>();
  final _included = PageTab('Included');
  final _highlights = PageTab('Highlights');
  final _itinerary = PageTab('Itinerary');
  final _policies = PageTab('Policies');
  final _similar = PageTab('Similar tours');

  late final _similarTours = Catalog.packages
      .where(
        (other) =>
            other.id != widget.package.id &&
            other.themes.any(widget.package.themes.contains),
      )
      .take(4)
      .toList();

  /// The published day-by-day plan, or an outline made from the route.
  List<DayPlan> get _days {
    if (widget.package.itinerary.isNotEmpty) return widget.package.itinerary;
    return [
      for (final (index, stop) in widget.package.route.indexed)
        for (var night = 0; night < stop.nights; night++)
          night == 0
              ? DayPlan(
                  index == 0
                      ? 'Arrive in ${stop.place}'
                      : 'Travel to ${stop.place}',
                  'Check in and overnight in ${stop.place}.',
                )
              : DayPlan(
                  '${stop.place} sightseeing',
                  'A day to explore ${stop.place}. Overnight in '
                      '${stop.place}.',
                ),
      const DayPlan('Departure', 'Check out and travel home. The tour ends.'),
    ];
  }

  void _showReviews() =>
      context.open<void>(ListingReviewsScreen(listing: widget.package));

  @override
  Widget build(BuildContext context) {
    final package = widget.package;
    return ListingPage(
      key: _page,
      listing: package,
      draft: _draft,
      onChanged: () => setState(() {}),
      shareText:
          '${package.title}, ${package.duration}\n'
          '${package.price.rupees} per person on TripQuickly',
      tabs: [
        _included,
        _highlights,
        _itinerary,
        _policies,
        if (_similarTours.isNotEmpty) _similar,
      ],
      children: _sections(context),
    );
  }

  List<Widget> _sections(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final package = widget.package;
    return [
      ListingTitle(
        package,
        place: package.destination,
        onReviews: _showReviews,
      ),
      const SizedBox(height: 2),
      FactRow([
        (Icons.calendar_month_outlined, package.duration),
        for (final item in package.includes) (facilityIcon(item), item),
      ]),
      const SizedBox(height: 2),
      PriceRow(
        label: 'Price per person',
        price: PriceLine(package, showsDiscount: true),
        note: 'taxes included',
        action: 'View Itinerary',
        onAction: () => _page.currentState!.goTo(_itinerary),
      ),
      const Divider(height: 14),
      const SummaryTitle('Tour route'),
      Text(
        [
          for (final stop in package.route)
            '${stop.place} (${plural(stop.nights, 'night')})',
        ].join('  →  '),
        style: TextStyle(
          color: colors.onSurfaceVariant,
          fontSize: 15,
          height: 1.5,
        ),
      ),
      TripDates(
        draft: _draft,
        onChanged: () => setState(() {}),
        onMore: () => _page.currentState!.changeTrip(),
      ),
      const SizedBox(height: 6),
      DetailSection(
        key: _included.key,
        title: 'Included',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AmenityGrid([
              ...package.includes,
              if (package.isPremium) 'Premium',
            ]),
            const Divider(height: 28),
            for (final item in Catalog.packageIncludes)
              BulletList([item], icon: facilityIcon(item)),
          ],
        ),
      ),
      DetailSection(
        title: 'Not included',
        child: BulletList(
          Catalog.packageExcludes,
          icon: Icons.cancel_outlined,
          color: colors.error,
        ),
      ),
      DetailSection(
        key: _highlights.key,
        title: 'Tour highlights',
        child: BulletList(package.highlights, icon: Icons.star_rounded),
      ),
      DetailSection(
        key: _itinerary.key,
        title: 'Itinerary',
        isFlush: true,
        child: Column(
          children: [
            for (final (index, day) in _days.indexed) ...[
              if (index > 0) const Divider(),
              ExpansionTile(
                shape: const Border(),
                initiallyExpanded: index == 0,
                leading: CircleAvatar(
                  radius: 18,
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  child: Text('${index + 1}'),
                ),
                title: Text(
                  day.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                expandedAlignment: Alignment.centerLeft,
                childrenPadding: const EdgeInsets.fromLTRB(68, 0, 16, 16),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(day.details, style: const TextStyle(height: 1.45)),
                  if (day.sights.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final sight in day.sights)
                          Tag(sight, icon: Icons.photo_camera_outlined),
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
      DetailSection(
        key: _policies.key,
        title: 'Package policy',
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PolicyTitle('Payment'),
            BulletList(
              BookingRules.paymentPolicy,
              icon: Icons.payments_outlined,
            ),
            Divider(height: 28),
            _PolicyTitle('Cancellation'),
            BulletList(
              BookingRules.packageCancellationPolicy,
              icon: Icons.event_busy_outlined,
            ),
          ],
        ),
      ),
      MenuCard(
        items: [
          MenuItem(
            icon: Icons.reviews_outlined,
            title: 'Reviews',
            onTap: _showReviews,
          ),
          MenuItem(
            icon: Icons.support_agent_rounded,
            title: 'Talk to an expert',
            subtitle: 'Ask a question or change this plan',
            onTap: () => showExpertSheet(context, about: package.title),
          ),
        ],
      ),
      if (_similarTours.isNotEmpty)
        Column(
          key: _similar.key,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle('Similar tours'),
            CardCarousel(
              children: [
                for (final other in _similarTours)
                  ListingCard(other, width: 270),
              ],
            ),
          ],
        ),
    ];
  }
}

class _PolicyTitle extends StatelessWidget {
  const _PolicyTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      text,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
    ),
  );
}
