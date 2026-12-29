import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/listings/widgets/listing_results.dart';
import 'package:tripquickly/features/packages/data/package_categories.dart';
import 'package:tripquickly/features/packages/data/package_filter.dart';
import 'package:tripquickly/features/support/screens/enquiry_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/models/trip_plan.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/filter_bar.dart';

/// Holiday packages with filters: all of one [type], or only those of one
/// [theme] or [category].
class PackageList extends StatefulWidget {
  const PackageList({
    super.key,
    this.theme,
    this.category,
    this.type,
    this.place,
    this.trip,
  });

  final PackageTheme? theme;
  final PackageCategory? category;
  final PackageType? type;

  /// Only those to this destination.
  final String? place;

  /// The date and guests searched for.
  final TripPlan? trip;

  @override
  State<PackageList> createState() => _PackageListState();
}

class _PackageListState extends State<PackageList> {
  final _filter = PackageFilter();
  SortOrder _sort = SortOrder.popular;

  /// Everything this list is about, before the filters.
  List<TourPackage> get _all => [
    for (final package in widget.category?.packages ?? Catalog.packages)
      if ((widget.theme == null || package.themes.contains(widget.theme)) &&
          (widget.type == null || package.type == widget.type) &&
          (widget.place == null || package.destination == widget.place))
        package,
  ];

  Future<void> _openFilters() {
    final all = _all;
    int count(bool Function(TourPackage) test) => all.where(test).length;
    return showFilterSheet(
      context,
      result: () =>
          'Show ${plural(all.where(_filter.accepts).length, 'package')}',
      onClear: () => setState(_filter.clear),
      build: (context, updateSheet) {
        void update() {
          updateSheet();
          setState(() {});
        }

        return [
          ChoiceWrap(
            title: 'Budget per person',
            options: PriceBand.values,
            selected: _filter.prices,
            label: (band) => band.label,
            count: (band) => count((item) => band.contains(item.price)),
            onChanged: update,
          ),
          ChoiceWrap(
            title: 'Tour duration',
            options: TripLength.values,
            selected: _filter.lengths,
            label: (length) => length.label,
            count: (length) => count((item) => length.contains(item.nights)),
            onChanged: update,
          ),
          if (widget.theme == null)
            ChoiceWrap(
              title: 'Trip type',
              options: PackageTheme.values.where(
                (theme) => theme != PackageTheme.group || widget.type == null,
              ),
              selected: _filter.themes,
              label: (theme) => theme.label,
              count: (theme) => count((item) => item.themes.contains(theme)),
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
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Premium packages only'),
            value: _filter.premiumOnly,
            onChanged: (isOn) {
              _filter.premiumOnly = isOn;
              update();
            },
          ),
        ];
      },
    );
  }

  /// Only those that leave some packages out, and some in.
  List<QuickFilter> _quickFilters(List<TourPackage> all) {
    QuickFilter? quick(
      String label,
      IconData icon,
      bool Function(TourPackage) test, {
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

    return [
      ?quick(
        'On sale',
        Icons.local_offer_rounded,
        (item) => item.discountPercent > 0,
        isOn: _filter.onSaleOnly,
        onTap: () => _filter.onSaleOnly = !_filter.onSaleOnly,
      ),
      ?quick(
        PriceBand.low.label,
        Icons.savings_rounded,
        (item) => PriceBand.low.contains(item.price),
        isOn: _filter.prices.contains(PriceBand.low),
        onTap: () => _filter.prices.toggle(PriceBand.low),
      ),
      ?quick(
        TripLength.short.label,
        Icons.schedule_rounded,
        (item) => TripLength.short.contains(item.nights),
        isOn: _filter.lengths.contains(TripLength.short),
        onTap: () => _filter.lengths.toggle(TripLength.short),
      ),
      for (final (theme, icon) in const [
        (PackageTheme.beach, Icons.beach_access_rounded),
        (PackageTheme.hill, Icons.landscape_rounded),
        (PackageTheme.honeymoon, Icons.favorite_rounded),
        (PackageTheme.international, Icons.public_rounded),
      ])
        ?quick(
          theme.label,
          icon,
          (item) => item.themes.contains(theme),
          isOn: _filter.themes.contains(theme),
          onTap: () => _filter.themes.toggle(theme),
        ),
      ?quick(
        'Premium',
        Icons.workspace_premium_rounded,
        (item) => item.isPremium,
        isOn: _filter.premiumOnly,
        onTap: () => _filter.premiumOnly = !_filter.premiumOnly,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    if (all.isEmpty) {
      final what = widget.theme?.label ?? widget.category?.name ?? 'such';
      return EmptyState(
        icon: Icons.luggage_outlined,
        title: 'Tell us what you have in mind',
        message:
            'No $what packages are listed here yet. Send an enquiry and our '
            'travel expert will plan one for you.',
        action: 'Send Enquiry',
        onAction: () => context.open<void>(const EnquiryScreen()),
      );
    }
    return ListingResults(
      listings: sorted(all.where(_filter.accepts), _sort),
      noun: 'package',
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
