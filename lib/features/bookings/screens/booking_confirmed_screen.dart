import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/constants/lottie_assets.dart';
import 'package:tripquickly/features/bookings/screens/booking_detail_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/booking.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_lottie.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/gradient_button.dart';

class BookingConfirmedScreen extends StatelessWidget {
  const BookingConfirmedScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final booking = session.bookingById(bookingId);
    final isOnHold = booking.status == BookingStatus.onHold;
    final payLater = booking.isPackage
        ? 'Visit any of our offices to make the first payment.'
        : 'Pay at the hotel when you check in.';
    return AppPage(
      title: isOnHold ? 'Booking Received' : 'Booking Confirmed',
      showBack: false,
      bottom: Row(
        spacing: 12,
        children: [
          Expanded(
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Back to Home'),
            ),
          ),
          Expanded(
            child: GradientButton(
              label: 'View Trip',
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => BookingDetailScreen(bookingId: bookingId),
                ),
              ),
            ),
          ),
        ],
      ),
      children: [
        const Center(child: AppLottie(LottieAssets.globeFlight, size: 190)),
        const SizedBox(height: 12),
        Text(
          isOnHold ? 'We have your booking!' : 'Pack your bags!',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isOnHold ? payLater : 'Your booking is confirmed.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, height: 1.5),
        ),
        const SizedBox(height: 24),
        Panel(
          child: Column(
            children: [
              InfoRow('Booking ID', booking.id),
              InfoRow(
                booking.isPackage ? 'Package' : 'Stay',
                booking.listing.title,
              ),
              InfoRow(
                'Dates',
                '${booking.start.readable} to ${booking.end.readable}',
              ),
              InfoRow('Paid', booking.paid.rupees),
              if (booking.balance > 0)
                InfoRow('Left to pay', booking.balance.rupees),
            ],
          ),
        ),
      ],
    );
  }
}
