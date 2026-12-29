import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/bookings/data/booking_rules.dart';
import 'package:tripquickly/features/payments/screens/payment_screen.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/booking.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/common.dart';

/// What to pay next: the parts that are due of a package, or all of a stay.
int nextPaymentOf(Booking booking) => booking.isPackage
    ? BookingRules.nextPayment(
        BookingRules.instalmentsOf(booking),
        DateTime.now(),
      )
    : booking.balance;

/// Opens the payment page for what is left to pay.
void payForBooking(BuildContext context, Booking booking) {
  final next = nextPaymentOf(booking);
  context.open<void>(
    PaymentScreen(
      options: [
        if (next < booking.balance)
          PaymentOption(
            label: 'Pay the next part',
            note: 'Keeps your payment plan on track.',
            amount: next,
          ),
        PaymentOption(
          label: 'Pay everything left',
          note: 'Nothing more to pay before you travel.',
          amount: booking.balance,
        ),
      ],
      onPaid: (context, amount) {
        session.addPayment(booking, amount);
        Navigator.of(context).pop();
      },
    ),
  );
}

/// When a package is paid, and what cancelling costs.
Future<void> showBookingPolicy(BuildContext context, Booking booking) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (booking.isPackage) ...const [
                SectionTitle('Payment policy'),
                BulletList(
                  BookingRules.paymentPolicy,
                  icon: Icons.payments_outlined,
                ),
              ],
              const SectionTitle('Cancellation policy'),
              BulletList(
                booking.isPackage
                    ? BookingRules.packageCancellationPolicy
                    : BookingRules.stayCancellationOf(booking.room),
                icon: Icons.event_busy_outlined,
              ),
            ],
          ),
        ),
      ),
    );
