import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/bookings/data/booking_rules.dart';
import 'package:tripquickly/features/bookings/screens/cancel_booking_screen.dart';
import 'package:tripquickly/features/bookings/screens/invoice_screen.dart';
import 'package:tripquickly/features/bookings/widgets/booking_actions.dart';
import 'package:tripquickly/features/bookings/widgets/booking_widgets.dart';
import 'package:tripquickly/features/bookings/widgets/part_payments.dart';
import 'package:tripquickly/features/reviews/screens/write_review_screen.dart';
import 'package:tripquickly/features/support/widgets/expert_sheet.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/booking.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/gradient_button.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';

class BookingDetailScreen extends StatelessWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context) => SessionBuilder(
    builder: (context, session) {
      final booking = session.bookingById(bookingId);
      final status = booking.status;
      final isActive =
          status == BookingStatus.confirmed || status == BookingStatus.onHold;
      final canPay = isActive && booking.balance > 0;

      return AppPage(
        title: 'Trip Details',
        bottom: canPay
            ? PriceBar(
                price: nextPaymentOf(booking).rupees,
                note: booking.isPackage ? 'next payment' : 'left to pay',
                action: GradientButton(
                  label: 'Pay Now',
                  onPressed: () => payForBooking(context, booking),
                ),
              )
            : null,
        children: [
          ListingSummary(
            listing: booking.listing,
            details: booking.listing.subtitle,
            trailing: StatusPill(booking),
            onTap: () => openListing(context, booking.listing),
          ),
          if (booking.isCancelled) ...[
            const SizedBox(height: 12),
            Notice(
              booking.refund > 0
                  ? '${booking.refund.grouped} TQ Coins were added to your '
                        'wallet.'
                  : 'There was no refund for this booking.',
            ),
          ],
          const SectionTitle('Booking'),
          Panel(
            child: Column(
              children: [
                InfoRow('Booking ID', booking.id),
                InfoRow('Booked on', booking.bookedOn.readable),
                InfoRow(
                  booking.isPackage ? 'Journey starts' : 'Check-in',
                  booking.start.readable,
                ),
                InfoRow(
                  booking.isPackage ? 'Journey ends' : 'Check-out',
                  booking.end.readable,
                ),
                InfoRow('Guests', guestLabel(booking.adults, booking.children)),
                if (booking.room?.name case final room?)
                  InfoRow('Room', '${booking.rooms} × $room'),
                if (booking.extras.isNotEmpty)
                  InfoRow('Extras', extrasLabel(booking.extras)),
                if (booking.travellers.isNotEmpty)
                  InfoRow(
                    'Travellers',
                    booking.travellers.map((t) => t.name).join(', '),
                  ),
              ],
            ),
          ),
          const SectionTitle('Payment'),
          PricePanel(
            price: booking.price,
            isPackage: booking.isPackage,
            taxPercent: switch (booking.listing) {
              Stay(:final taxPercent) when booking.extras.isEmpty =>
                taxPercent ?? BookingRules.stayTaxPercent,
              _ => null,
            },
            baseLabel: booking.isPackage ? 'Package price' : 'Room price',
          ),
          const SizedBox(height: 12),
          Panel(
            child: Column(
              children: [
                InfoRow('Paid so far', booking.paid.rupees),
                if (isActive) InfoRow('Left to pay', booking.balance.rupees),
              ],
            ),
          ),
          if (booking.hasPlan) ...[
            const SizedBox(height: 12),
            Panel(child: PartPayments(booking)),
          ],
          const SizedBox(height: 20),
          MenuCard(
            items: [
              if (status == BookingStatus.completed)
                MenuItem(
                  icon: Icons.rate_review_outlined,
                  title: session.reviewOf(booking) == null
                      ? 'Write a review'
                      : 'You have reviewed this trip',
                  onTap: () => session.reviewOf(booking) == null
                      ? context.open<void>(WriteReviewScreen(booking: booking))
                      : context.showMessage('Thank you for your review.'),
                ),
              if (!booking.hasPlan && booking.payments.isNotEmpty)
                MenuItem(
                  icon: Icons.receipt_long_outlined,
                  title: 'View invoice',
                  onTap: () => context.open<void>(InvoiceScreen.full(booking)),
                ),
              MenuItem(
                icon: Icons.policy_outlined,
                title: booking.isPackage
                    ? 'Payment & cancellation policy'
                    : 'Cancellation policy',
                onTap: () => showBookingPolicy(context, booking),
              ),
              MenuItem(
                icon: Icons.support_agent_rounded,
                title: 'Help with this booking',
                onTap: () =>
                    showExpertSheet(context, about: 'booking ${booking.id}'),
              ),
              if (booking.canCancel)
                MenuItem(
                  icon: Icons.event_busy_outlined,
                  title: 'Cancel booking',
                  isDanger: true,
                  onTap: () =>
                      context.open<void>(CancelBookingScreen(booking: booking)),
                ),
            ],
          ),
        ],
      );
    },
  );
}
