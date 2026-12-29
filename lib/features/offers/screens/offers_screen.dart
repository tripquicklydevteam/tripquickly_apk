import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/utils/contact_launcher.dart';
import 'package:tripquickly/features/offers/widgets/refer_banner.dart';
import 'package:tripquickly/features/packages/data/package_filter.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/filter_bar.dart';
import 'package:tripquickly/shared/widgets/listing_tickets.dart';

class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final deals = sorted(
      Catalog.all.where((item) => item.discountPercent > 0),
      SortOrder.discount,
    ).take(8);
    return AppPage(
      title: 'Offers',
      children: [
        const ReferBanner(),
        const SectionTitle('Coupons'),
        MenuCard(
          items: [
            for (final coupon in Catalog.coupons)
              ListTile(
                leading: const Icon(Icons.local_offer_outlined),
                title: Text(coupon.code),
                subtitle: Text(coupon.title),
                trailing: IconButton(
                  tooltip: 'Copy ${coupon.code}',
                  onPressed: () => ContactLauncher.copy(context, coupon.code),
                  icon: const Icon(Icons.copy_rounded),
                ),
              ),
          ],
        ),
        const SectionTitle('Biggest discounts'),
        ListingTickets(deals),
      ],
    );
  }
}
