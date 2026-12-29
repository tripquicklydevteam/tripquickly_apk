import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/packages/data/package_filter.dart';
import 'package:tripquickly/features/visa/data/visa_catalog.dart';
import 'package:tripquickly/features/visa/widgets/visa_details.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/detail_page.dart';
import 'package:tripquickly/shared/widgets/filter_bar.dart';
import 'package:tripquickly/shared/widgets/gradient_button.dart';
import 'package:tripquickly/shared/widgets/listing_tickets.dart';

/// What one [category] offers in one [place], and nothing from the others.
class DestinationListingScreen extends StatefulWidget {
  const DestinationListingScreen({
    super.key,
    required this.category,
    required this.place,
  });

  final TravelCategory category;
  final Destination place;

  @override
  State<DestinationListingScreen> createState() =>
      _DestinationListingScreenState();
}

class _DestinationListingScreenState extends State<DestinationListingScreen> {
  SortOrder _sort = SortOrder.popular;

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final place = widget.place;
    final isVisa = category == TravelCategory.visa;
    return DetailPage(
      title: switch (category) {
        TravelCategory.visa => '${place.name} Visa',
        _ => '${category.title} in ${place.name}',
      },
      images: [place.image],
      bottom: isVisa
          ? GradientButton(
              label: 'Enquire Now',
              onPressed: () => openVisaEnquiry(context, visaCountry(place)),
            )
          : null,
      children: [
        Text(place.about, style: const TextStyle(fontSize: 16, height: 1.5)),
        const SizedBox(height: 16),
        if (isVisa) VisaDetails(visaCountry(place)) else ..._listings(),
      ],
    );
  }

  List<Widget> _listings() {
    final items = widget.category.listingsIn(widget.place);
    final word = switch (widget.category) {
      TravelCategory.packages => 'package',
      TravelCategory.hotels => 'hotel',
      _ => 'stay',
    };
    return [
      Row(
        children: [
          Expanded(
            child: Text(
              '${plural(items.length, word)} found',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: SortButton(
                sort: _sort,
                onSort: (order) => setState(() => _sort = order),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      if (items.isEmpty)
        EmptyState(
          icon: widget.category.icon,
          title: 'Nothing here yet',
          message: 'Please try another destination.',
        )
      else
        ListingTickets(sorted(items, _sort)),
    ];
  }
}
