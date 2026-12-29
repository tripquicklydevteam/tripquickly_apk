import 'package:tripquickly/shared/models/hotel_details.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/shared/widgets/soft_pill.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/bookings/data/booking_rules.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/booking.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';

/// Shows how far along the booking is.
class BookingSteps extends StatelessWidget {
  const BookingSteps(this.current, {super.key});

  static const _labels = ['Trip', 'Guests', 'Review', 'Pay'];

  final int current;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Step ${current + 1} of ${_labels.length}, ${_labels[current]}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Row(
          spacing: 6,
          children: [
            for (final (index, label) in _labels.indexed)
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 5,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        gradient: index <= current
                            ? AppGradients.highlight
                            : null,
                        color: index <= current ? null : colors.outline,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: index == current
                            ? colors.onPrimaryContainer
                            : colors.onSurfaceVariant,
                        fontWeight: index == current
                            ? FontWeight.w900
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A small photo with the name and dates of what is being booked.
class ListingSummary extends StatelessWidget {
  const ListingSummary({
    super.key,
    required this.listing,
    required this.details,
    this.trailing,
    this.onTap,
  });

  final Listing listing;
  final String details;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Panel(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox.square(dimension: 84, child: Photo(listing.image)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  listing.title,
                  style: TextStyle(
                    color: colors.onPrimaryContainer,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  details,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
                if (trailing != null) ...[const SizedBox(height: 8), trailing!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.booking, {super.key});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final status = booking.status;
    return switch (status) {
      BookingStatus.confirmed when booking.balance > 0 => const SoftPill(
        'Part paid',
        AppColors.due,
      ),
      BookingStatus.confirmed => SoftPill(
        status.label,
        AppColors.success,
        icon: Icons.check_rounded,
      ),
      BookingStatus.onHold => SoftPill(status.label, AppColors.due),
      BookingStatus.completed => SoftPill(
        status.label,
        AppColors.royalBlue,
        icon: Icons.done_all_rounded,
      ),
      BookingStatus.cancelled => SoftPill(status.label, AppColors.error),
    };
  }
}

/// "Breakfast, 2 × Airport pickup".
String extrasLabel(Map<StayExtra, int> extras) => [
  for (final MapEntry(key: extra, value: count) in extras.entries)
    count > 1 ? '$count × ${extra.name}' : extra.name,
].join(', ');

class PricePanel extends StatelessWidget {
  const PricePanel({
    super.key,
    required this.price,
    required this.baseLabel,
    required this.isPackage,
    this.taxPercent,
    this.extraRows = const [],
  });

  final PriceBreakdown price;

  /// How the base was worked out, such as "₹3,400 × 2 nights × 1 room".
  final String baseLabel;
  final bool isPackage;

  /// Null when parts of the price are taxed differently.
  final int? taxPercent;

  /// Each extra with its price. One line for all when left out.
  final List<Widget> extraRows;

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InfoRow(baseLabel, price.base.rupees),
        if (price.discount > 0)
          InfoRow('Coupon discount', '-${price.discount.rupees}'),
        if (extraRows.isNotEmpty)
          ...extraRows
        else if (price.extras > 0)
          InfoRow('Extras', price.extras.rupees),
        isPackage
            ? const InfoRow('Taxes', 'Included')
            : InfoRow(
                taxPercent == null ? 'Taxes' : 'Taxes ($taxPercent%)',
                price.taxes.rupees,
              ),
        if (price.coins > 0) InfoRow('TQ Coins', '-${price.coins.rupees}'),
        const Divider(height: 20),
        InfoRow('Total', price.payable.rupees, isStrong: true),
      ],
    ),
  );
}

class InstalmentPanel extends StatelessWidget {
  const InstalmentPanel(this.parts, {super.key});

  final List<Instalment> parts;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return MenuCard(
      items: [
        for (final part in parts)
          ListTile(
            leading: Icon(
              part.isPaid
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: part.isPaid ? AppColors.success : colors.onSurfaceVariant,
            ),
            title: Text(part.label),
            subtitle: Text(
              part.isPaid ? 'Paid' : 'Due by ${part.dueOn.readable}',
            ),
            trailing: Text(
              part.amount.rupees,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
            ),
          ),
      ],
    );
  }
}
