import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/hotels/data/stay_filter.dart';
import 'package:tripquickly/features/listings/widgets/listing_results.dart';
import 'package:tripquickly/features/packages/data/package_filter.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/models/trip_plan.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/facility_icons.dart';
import 'package:tripquickly/shared/widgets/filter_bar.dart';

/// Hotels, or homestays and villas, with filters.
class StayList extends StatefulWidget {
  const StayList({
    super.key,
    required this.kind,
    this.place,
    this.test,
    this.trip,
  });

  final ListingKind kind;

  /// Only those in this destination.
  final String? place;

  /// Only those that pass, as for one area of a destination.
  final bool Function(Stay)? test;

  /// The dates and guests searched for.
  final TripPlan? trip;

  @override
  State<StayList> createState() => _StayListState();
}

class _StayListState extends State<StayList> {
  final _filter = StayFilter();
  SortOrder _sort = SortOrder.popular;

  bool get _isHotel => widget.kind == ListingKind.hotel;

  /// Everything this list is about, before the filters.
  List<Stay> get _all => [
    for (final stay in Catalog.staysOf(widget.kind))
      if ((widget.place == null || stay.destination == widget.place) &&
          (widget.test == null || widget.test!(stay)))
        stay,
  ];

  Future<void> _openFilters() {
    final all = _all;
    int count(bool Function(Stay) test) => all.where(test).length;
    return showFilterSheet(
      context,
      result: () => 'Show ${plural(all.where(_filter.accepts).length, 'stay')}',
      onClear: () => setState(_filter.clear),
      build: (context, updateSheet) {
        void update() {
          updateSheet();
          setState(() {});
        }

        return [
          ChoiceWrap(
            title: 'Price per night',
            options: NightPrice.values,
            selected: _filter.prices,
            label: (band) => band.label,
            count: (band) => count((stay) => band.contains(stay.price)),
            onChanged: update,
          ),
          if (_isHotel) ...[
            ChoiceWrap(
              title: 'Star category',
              options: const [2, 3, 4, 5],
              selected: _filter.stars,
              label: (stars) => '$stars star',
              count: (stars) => count((stay) => stay.stars == stars),
              onChanged: update,
            ),
            const Text(
              'Google rating',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final rating in const [null, 3.5, 4.0, 4.5])
                  ChoiceChip(
                    label: Text(rating == null ? 'Any' : '$rating and above'),
                    selected: _filter.minRating == rating,
                    onSelected: (_) {
                      _filter.minRating = rating;
                      update();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 18),
          ],
          ChoiceWrap(
            title: 'Amenities',
            options: Catalog.amenities,
            selected: _filter.amenities,
            label: (amenity) => amenity,
            count: (amenity) =>
                count((stay) => stay.amenities.contains(amenity)),
            onChanged: update,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('On sale only'),
            value: _filter.onSaleOnly,
            onChanged: (isOn) {
              _filter.onSaleOnly = isOn;
              update();
            },
          ),
        ];
      },
    );
  }

  /// Only those that leave some stays out, and some in.
  List<QuickFilter> _quickFilters(List<Stay> all) {
    QuickFilter? quick(
      String label,
      IconData icon,
      bool Function(Stay) test, {
      required bool isOn,
      required VoidCallback onTap,
    }) {
      final count = all.where(test).length;
      if (!isOn && (count == 0 || count == all.length)) return null;
      return (
        label: label,
        icon: icon,
        isOn: isOn,
        onTap: () => setState(onTap),
      );
    }

    // The amenities most of them have come first.
    int having(String amenity) =>
        all.where((stay) => stay.amenities.contains(amenity)).length;
    final amenities = [...Catalog.amenities]
      ..sort((a, b) => having(b).compareTo(having(a)));
    return [
      ?quick(
        'On sale',
        Icons.local_offer_rounded,
        (stay) => stay.discountPercent > 0,
        isOn: _filter.onSaleOnly,
        onTap: () => _filter.onSaleOnly = !_filter.onSaleOnly,
      ),
      ?quick(
        NightPrice.low.label,
        Icons.savings_rounded,
        (stay) => NightPrice.low.contains(stay.price),
        isOn: _filter.prices.contains(NightPrice.low),
        onTap: () => _filter.prices.toggle(NightPrice.low),
      ),
      if (_isHotel) ...[
        ?quick(
          'Rated 4.5+',
          Icons.thumb_up_rounded,
          (stay) => (stay.rating ?? 0) >= 4.5,
          isOn: _filter.minRating == 4.5,
          onTap: () =>
              _filter.minRating = _filter.minRating == 4.5 ? null : 4.5,
        ),
        for (final stars in const [5, 4])
          ?quick(
            '$stars star',
            Icons.star_rounded,
            (stay) => stay.stars == stars,
            isOn: _filter.stars.contains(stars),
            onTap: () => _filter.stars.toggle(stars),
          ),
      ],
      for (final amenity in amenities.take(5))
        ?quick(
          amenity,
          facilityIcon(amenity),
          (stay) => stay.amenities.contains(amenity),
          isOn: _filter.amenities.contains(amenity),
          onTap: () => _filter.amenities.toggle(amenity),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    return ListingResults(
      listings: sorted(all.where(_filter.accepts), _sort),
      noun: 'stay',
      sort: _sort,
      onSort: (order) => setState(() => _sort = order),
      activeFilters: _filter.count,
      quickFilters: _quickFilters(all),
      onFilter: _openFilters,
      onClear: () => setState(_filter.clear),
      trip: widget.trip,
    );
  }
}
