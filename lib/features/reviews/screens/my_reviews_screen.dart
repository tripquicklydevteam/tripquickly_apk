import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/bookings/widgets/booking_widgets.dart';
import 'package:tripquickly/features/reviews/screens/write_review_screen.dart';
import 'package:tripquickly/features/reviews/widgets/review_card.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/booking.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';

class MyReviewsScreen extends StatelessWidget {
  const MyReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) => SessionBuilder(
    builder: (context, session) {
      final waiting = session.bookings.where(
        (booking) =>
            booking.status == BookingStatus.completed &&
            session.reviewOf(booking) == null,
      );
      return AppPage(
        title: 'My Reviews',
        children: [
          if (waiting.isNotEmpty) ...[
            const SectionTitle('Ready to review'),
            for (final booking in waiting)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ListingSummary(
                  listing: booking.listing,
                  details: 'Tap to write a review',
                  onTap: () =>
                      context.open<void>(WriteReviewScreen(booking: booking)),
                ),
              ),
          ],
          if (session.reviews.isNotEmpty) ...[
            const SectionTitle('Your reviews'),
            for (final review in session.reviews) ReviewCard(review),
          ],
          if (waiting.isEmpty && session.reviews.isEmpty)
            const EmptyState(
              icon: Icons.reviews_outlined,
              title: 'No reviews yet',
              message: 'You can review a trip once it ends.',
            ),
        ],
      );
    },
  );
}
