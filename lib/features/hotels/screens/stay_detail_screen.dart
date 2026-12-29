import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/bookings/data/booking_draft.dart';
import 'package:tripquickly/features/bookings/data/booking_rules.dart';
import 'package:tripquickly/shared/widgets/facility_icons.dart';
import 'package:tripquickly/features/hotels/screens/hotel_reviews_screen.dart';
import 'package:tripquickly/features/hotels/widgets/hotel_sections.dart';
import 'package:tripquickly/features/hotels/widgets/location_sections.dart';
import 'package:tripquickly/features/hotels/widgets/room_card.dart';
import 'package:tripquickly/features/reviews/screens/listing_reviews_screen.dart';
import 'package:tripquickly/features/support/widgets/expert_sheet.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/hotel_details.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/models/trip_plan.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';
import 'package:tripquickly/shared/widgets/listing_page.dart';
import 'package:tripquickly/shared/widgets/listing_summary.dart';

/// A hotel, homestay or villa, with a room to choose before booking.
class StayDetailScreen extends StatefulWidget {
  const StayDetailScreen({super.key, required this.stay, this.trip});

  final Stay stay;

  /// The dates and guests searched for.
  final TripPlan? trip;

  @override
  State<StayDetailScreen> createState() => _StayDetailScreenState();
}

class _StayDetailScreenState extends State<StayDetailScreen> {
  /// Dates, guests, room and extras, filled in here and on the next steps.
  late final _draft = BookingDraft(
    widget.stay,
    room: widget.stay.rooms.first,
    trip: widget.trip,
  );

  RoomType get _room => _draft.room!;
  HotelDetails? get _more => widget.stay.details;

  final _page = GlobalKey<ListingPageState>();
  final _amenities = PageTab('Amenities');
  final _rooms = PageTab('Rooms');
  final _address = PageTab('Address');
  final _highlights = PageTab('Highlights');
  final _nearby = PageTab('Nearby');
  final _policies = PageTab('Policies');
  final _reviews = PageTab('Reviews');

  late final _tabs = [
    if (widget.stay.amenities.isNotEmpty) _amenities,
    _rooms,
    _address,
    if (_more?.highlights.isNotEmpty ?? false) _highlights,
    if (widget.stay.nearby.isNotEmpty) _nearby,
    _policies,
    if (widget.stay.rating != null) _reviews,
  ];

  late final List<HotelRoom> _roomCards =
      _more?.rooms ?? widget.stay.rooms.map(HotelRoom.simple).toList();

  void _showReviews() => context.open<void>(
    _more == null
        ? ListingReviewsScreen(listing: widget.stay)
        : HotelReviewsScreen(stay: widget.stay, details: _more!),
  );

  void _select(RoomType? room) {
    if (room != null) setState(() => _draft.choose(room));
  }

  void _book(RoomType room) {
    _select(room);
    _page.currentState!.book();
  }

  @override
  Widget build(BuildContext context) => ListingPage(
    key: _page,
    listing: widget.stay,
    draft: _draft,
    onChanged: () => setState(() {}),
    shareText:
        '${widget.stay.title}, ${widget.stay.area}\n'
        '${_room.name} from ${_room.price.rupees} a night on TripQuickly',
    tabs: _tabs,
    children: _sections(context),
  );

  /// The white cards from top to bottom.
  List<Widget> _sections(BuildContext context) {
    final stay = widget.stay;
    final more = _more;
    // Homestays and villas share one label, too long for a title.
    final kind =
        more?.typeLabel ??
        (stay.kind == ListingKind.hotel ? 'Hotel' : 'Property');
    final about = [?more?.shortDescription, ...?more?.description];
    final card = _roomCards.firstWhere((room) => room.plans.contains(_room));
    return [
      ListingTitle(stay, place: stay.area, onReviews: _showReviews),
      const SizedBox(height: 2),
      FactRow([
        if (card.bed case final bed?) (Icons.king_bed_outlined, bed),
        (Icons.group_outlined, plural(card.maxAdults, 'adult')),
        if (card.sizeSqft case final size?)
          (Icons.square_foot_rounded, '${size.grouped} sqft'),
        if (card.view case final view?) (Icons.landscape_outlined, view),
        if (_room.acLabel case final ac?) (Icons.ac_unit_rounded, ac),
        if (stay.stars case final stars?)
          (Icons.star_outline_rounded, '$stars star'),
      ]),
      const SizedBox(height: 2),
      PriceRow(
        label: 'Room price',
        price: SalePrice(
          price: _room.price,
          oldPrice: _room.oldPrice,
          isPerNight: true,
          showsDiscount: true,
        ),
        name: _room.name,
        note: '+ ${_draft.taxPercent}% taxes',
        action: 'Select Room',
        onAction: () => _page.currentState!.goTo(_rooms),
      ),
      const Divider(height: 14),
      if (about.isNotEmpty) ...[
        SummaryTitle('About ${kind.toLowerCase()}'),
        HotelDescription(about),
      ],
      TripDates(
        draft: _draft,
        onChanged: () => setState(() {}),
        onMore: () => _page.currentState!.changeTrip(),
      ),
      const SizedBox(height: 6),
      if (_tabs.contains(_amenities))
        DetailSection(
          key: _amenities.key,
          title: 'Amenities',
          child: AmenityGrid(stay.amenities),
        ),
      if (stay.stars != null || (more?.categories.isNotEmpty ?? false))
        DetailSection(title: '$kind categories', child: HotelCategories(stay)),
      Column(
        key: _rooms.key,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle('Choose your room'),
          RadioGroup<RoomType>(
            groupValue: _room,
            onChanged: _select,
            child: Column(
              spacing: 12,
              children: [
                for (final room in _roomCards)
                  RoomCard(
                    room,
                    selected: _room,
                    onSelect: _select,
                    onBook: _book,
                  ),
              ],
            ),
          ),
        ],
      ),
      if (more != null && more.extras.isNotEmpty)
        DetailSection(
          title: 'Add to your stay',
          isFlush: true,
          child: StayExtras(
            extras: more.extras,
            chosen: _draft.extras,
            onChanged: (extra, count) => setState(
              () => count == 0
                  ? _draft.extras.remove(extra)
                  : _draft.extras[extra] = count,
            ),
          ),
        ),
      DetailSection(
        key: _address.key,
        title: '$kind address',
        isFlush: true,
        child: HotelAddress(stay),
      ),
      if (HotelContact.isKnown(more))
        DetailSection(
          title: 'Contact details',
          isFlush: true,
          child: HotelContact(more!),
        ),
      DetailSection(title: '$kind location map', child: HotelMap(stay)),
      if (_tabs.contains(_highlights))
        DetailSection(
          key: _highlights.key,
          title: '$kind highlights',
          child: Column(
            children: [
              for (final highlight in more!.highlights)
                BulletList([highlight], icon: facilityIcon(highlight)),
            ],
          ),
        ),
      if (_tabs.contains(_nearby))
        DetailSection(
          key: _nearby.key,
          title: 'Nearby places',
          isFlush: true,
          child: NearbyPlaces(stay),
        ),
      DetailSection(
        key: _policies.key,
        title: '$kind policy',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (more?.checkIn != null || more?.checkOut != null) ...[
              const SizedBox(height: 6),
              StayTimes(more!),
              const Divider(height: 28),
            ],
            if (more != null && more.rules.isNotEmpty) ...[
              HouseRules(more.rules),
              const Divider(height: 28),
            ],
            const Text(
              'Cancellation',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 4),
            BulletList(
              // The plans differ, so this follows the chosen one.
              BookingRules.stayCancellationOf(_room),
              icon: Icons.event_busy_outlined,
            ),
          ],
        ),
      ),
      if (_tabs.contains(_reviews))
        KeyedSubtree(
          key: _reviews.key,
          child: ReviewsPreview(stay, onOpen: _showReviews),
        ),
      MenuCard(
        items: [
          MenuItem(
            icon: Icons.support_agent_rounded,
            title: 'Talk to an expert',
            onTap: () => showExpertSheet(context, about: stay.title),
          ),
        ],
      ),
    ];
  }
}
