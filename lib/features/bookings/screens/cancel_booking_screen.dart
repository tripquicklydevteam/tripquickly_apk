import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/bookings/data/booking_rules.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/booking.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';

/// Shows the charge and refund before anything is cancelled.
class CancelBookingScreen extends StatelessWidget {
  const CancelBookingScreen({super.key, required this.booking});

  final Booking booking;

  Future<void> _cancel(BuildContext context) async {
    final isSure = await confirm(
      context,
      title: 'Cancel this booking?',
      message: "This can't be undone.",
      action: 'Yes, cancel',
    );
    if (!isSure || !context.mounted) return;
    session.cancel(booking);
    context.showMessage('Booking ${booking.id} was cancelled.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final result = BookingRules.cancellation(booking, DateTime.now());
    final spent = booking.paid + booking.price.coins;
    final colors = Theme.of(context).colorScheme;
    return AppPage(
      title: 'Cancel Booking',
      bottom: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: colors.error,
          foregroundColor: colors.onError,
          minimumSize: const Size.fromHeight(52),
        ),
        onPressed: () => _cancel(context),
        child: const Text('Cancel Booking'),
      ),
      children: [
        Panel(
          child: Column(
            children: [
              InfoRow('Paid so far', spent.rupees),
              InfoRow(
                'Cancellation charge (${result.percent}%)',
                result.charge.rupees,
              ),
              const Divider(height: 20),
              InfoRow(
                'Refund in TQ Coins',
                result.refund.grouped,
                isStrong: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Notice(
          'Refunds go to your TripQuickly wallet. 1 TQ Coin = ₹1, for any '
          'package or stay.',
        ),
        const SectionTitle('Cancellation policy'),
        BulletList(
          booking.isPackage
              ? BookingRules.packageCancellationPolicy
              : BookingRules.stayCancellationOf(booking.room),
          icon: Icons.event_busy_outlined,
        ),
      ],
    );
  }
}
