import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/shared/widgets/pill_button.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/bookings/screens/booking_detail_screen.dart';
import 'package:tripquickly/features/bookings/screens/cancel_booking_screen.dart';
import 'package:tripquickly/features/bookings/screens/invoice_screen.dart';
import 'package:tripquickly/features/bookings/widgets/booking_actions.dart';
import 'package:tripquickly/features/bookings/widgets/booking_widgets.dart';
import 'package:tripquickly/features/bookings/widgets/part_payments.dart';
import 'package:tripquickly/features/reviews/screens/write_review_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/booking.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';

/// A booking in My Trips, as on the website: what was booked, the facts, the
/// payments of a package, and what can be done. The top opens the details.
class TripCard extends StatelessWidget {
  const TripCard(this.booking, {super.key});

  final Booking booking;

  static const _wide = 600.0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      // White on every page, so that the pale top shows.
      color: isDark ? AppColors.nightRaised : Colors.white,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= _wide;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Top(booking, isWide: isWide),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Facts(booking, columns: isWide ? 3 : 2),
                    if (booking.hasPlan) ...[
                      const SizedBox(height: 16),
                      const _DashedLine(),
                      const SizedBox(height: 16),
                      PartPayments(booking),
                      const Divider(height: 1),
                    ],
                    const SizedBox(height: 14),
                    _Bottom(booking, isWide: isWide),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Top extends StatelessWidget {
  const _Top(this.booking, {required this.isWide});

  final Booking booking;
  final bool isWide;

  /// Keeps [text] on one line.
  static String _unbroken(String text) => text.replaceAll(' ', '\u00A0');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final pill = StatusPill(booking);
    return Ink(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [AppColors.nightHigh, AppColors.nightRaised]
              : const [AppColors.paleSkyLight, Colors.white],
        ),
      ),
      child: InkWell(
        onTap: () =>
            context.open<void>(BookingDetailScreen(bookingId: booking.id)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox.square(
                  dimension: 72,
                  child: Photo(booking.listing.image),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.listing.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onPrimaryContainer,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      switch (booking.listing) {
                        TourPackage(:final route, :final nights, :final days) =>
                          '${route.map((stop) => stop.place).join(', ')} · '
                              '${_unbroken('${plural(nights, 'Night')} / '
                              '${plural(days, 'Day')}')}',
                        Stay(:final area) => area,
                      },
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                    if (!isWide) ...[const SizedBox(height: 7), pill],
                  ],
                ),
              ),
              if (isWide) ...[const SizedBox(width: 12), pill],
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.primary,
                semanticLabel: 'View details',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The facts of the booking in even columns, each with its label above it.
class _Facts extends StatelessWidget {
  const _Facts(this.booking, {required this.columns});

  final Booking booking;
  final int columns;

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final total = booking.price.payable.rupees;
    final facts = [
      ('Booking ID', booking.id),
      if (booking.isPackage) ...[
        ('Booking Date', booking.bookedOn.readable),
        ('Journey Date', booking.start.readable),
      ] else ...[
        ('Check-in', booking.start.readable),
        ('Check-out', booking.end.readable),
      ],
      (
        'Guests',
        [
          plural(booking.adults, 'Adult'),
          if (booking.children > 0)
            plural(booking.children, 'Child', 'Children'),
        ].join(', '),
      ),
      if (booking.room case final room?)
        ('Room', '${booking.rooms} × ${room.name}'),
    ];
    final nights = booking.start.daysUntil(booking.end);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth - _gap * (columns - 1)) / columns - 0.01;
        Widget fact(String label, String value, {bool isTotal = false}) =>
            SizedBox(
              width: width,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      color: isTotal ? colors.onPrimaryContainer : null,
                      fontSize: isTotal ? 18 : 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            );
        return Wrap(
          spacing: _gap,
          runSpacing: 14,
          children: [
            for (final (label, value) in facts) fact(label, value),
            fact(
              booking.isPackage
                  ? 'Total Amount'
                  : 'Amount (${plural(nights, 'night')})',
              total,
              isTotal: true,
            ),
          ],
        );
      },
    );
  }
}

/// A note or link, and what can be done now.
class _Bottom extends StatelessWidget {
  const _Bottom(this.booking, {required this.isWide});

  final Booking booking;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final note = booking.isCancelled
        ? Text(
            booking.refund > 0
                ? '${booking.refund.grouped} TQ Coins refunded'
                : 'No refund for this booking',
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13.5),
          )
        : booking.hasPlan
        ? Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => showBookingPolicy(context, booking),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                foregroundColor: colors.primary,
                textStyle: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('View payment & cancellation policy'),
            ),
          )
        : Text(
            'Booked on ${booking.bookedOn.readable}',
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13.5),
          );
    final actions = _actions(context);
    if (isWide) {
      return Row(
        spacing: 10,
        children: [
          Expanded(child: note),
          ...actions,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        note,
        if (actions.isNotEmpty) ...[
          SizedBox(height: booking.hasPlan ? 6 : 12),
          Row(
            spacing: 10,
            children: [for (final action in actions) Expanded(child: action)],
          ),
        ],
      ],
    );
  }

  List<Widget> _actions(BuildContext context) {
    final status = booking.status;
    return [
      // A package paid in parts has one with each payment.
      if (!booking.hasPlan && booking.payments.isNotEmpty)
        PillButton(
          icon: Icons.receipt_long_outlined,
          label: 'Invoice',
          onPressed: () => context.open<void>(InvoiceScreen.full(booking)),
        ),
      if (!booking.hasPlan && status == BookingStatus.onHold)
        PillButton(
          icon: Icons.credit_card_rounded,
          label: 'Pay ${booking.balance.rupees}',
          isMain: true,
          onPressed: () => payForBooking(context, booking),
        ),
      if (booking.canCancel)
        PillButton(
          icon: Icons.highlight_off_rounded,
          label: 'Cancel Booking',
          color: colorsOf(context).error,
          onPressed: () =>
              context.open<void>(CancelBookingScreen(booking: booking)),
        ),
      if (status == BookingStatus.completed &&
          session.reviewOf(booking) == null)
        PillButton(
          icon: Icons.rate_review_outlined,
          label: 'Write Review',
          isMain: true,
          onPressed: () =>
              context.open<void>(WriteReviewScreen(booking: booking)),
        ),
      if (status == BookingStatus.cancelled)
        PillButton(
          icon: Icons.replay_rounded,
          label: 'Book Again',
          isMain: true,
          onPressed: () => openListing(context, booking.listing),
        ),
    ];
  }

  static ColorScheme colorsOf(BuildContext context) =>
      Theme.of(context).colorScheme;
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary.withValues(alpha: 0.3);
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < constraints.maxWidth ~/ 8; i++)
            Container(width: 4, height: 1, color: color),
        ],
      ),
    );
  }
}
