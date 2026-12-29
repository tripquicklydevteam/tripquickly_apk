import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/shared/widgets/soft_pill.dart';
import 'package:tripquickly/features/bookings/widgets/booking_widgets.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/booking.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';

/// What was paid for a booking: one part of it, or all.
///
/// TODO(backend): offer the PDF, with its invoice number and tax details, from
/// the packageInvoice and hotelInvoice endpoints.
class InvoiceScreen extends StatelessWidget {
  const InvoiceScreen({
    super.key,
    required this.booking,
    required this.payment,
    required this.amount,
    required this.label,
  });

  /// For everything paid so far.
  InvoiceScreen.full(this.booking, {super.key})
    : payment = booking.payments.last,
      amount = booking.paid,
      label = booking.balance > 0 ? 'Paid so far' : 'Full payment';

  final Booking booking;
  final Payment payment;
  final int amount;

  /// Which part this is, such as "1st Payment".
  final String label;

  @override
  Widget build(BuildContext context) {
    final profile = session.profile;
    final name = '${profile.firstName} ${profile.lastName}'.trim();
    return AppPage(
      title: 'Invoice',
      children: [
        ListingSummary(
          listing: booking.listing,
          details:
              'Booking ID ${booking.id}\n'
              '${booking.start.readable} to ${booking.end.readable}',
          trailing: const SoftPill.paid(),
        ),
        const SectionTitle('Payment'),
        Panel(
          child: Column(
            children: [
              if (name.isNotEmpty) InfoRow('Billed to', name),
              InfoRow('Payment', label),
              InfoRow('Paid on', payment.on.withTime),
              InfoRow('Paid via', payment.method),
              const Divider(height: 20),
              InfoRow('Amount paid', amount.rupees, isStrong: true),
            ],
          ),
        ),
        const SectionTitle('Booking amount'),
        PricePanel(
          price: booking.price,
          isPackage: booking.isPackage,
          baseLabel: booking.isPackage ? 'Package price' : 'Room price',
        ),
      ],
    );
  }
}
