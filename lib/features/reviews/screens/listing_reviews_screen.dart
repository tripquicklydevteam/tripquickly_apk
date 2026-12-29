import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/reviews/widgets/review_card.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';

/// Reviews of one package or stay.
///
/// TODO(backend): show approved reviews from /reviews/list here.
class ListingReviewsScreen extends StatelessWidget {
  const ListingReviewsScreen({super.key, required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) => SessionBuilder(
    builder: (context, session) {
      final mine = session.reviews.where((r) => r.listingId == listing.id);
      final item = listing;
      return AppPage(
        title: 'Reviews',
        children: [
          Text(
            listing.title,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onPrimaryContainer,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (item is Stay && item.rating != null) ...[
            const SizedBox(height: 8),
            RatingLine(item),
          ],
          const SizedBox(height: 16),
          for (final review in mine) ReviewCard(review),
          if (mine.isEmpty)
            const EmptyState(
              icon: Icons.reviews_outlined,
              title: 'No reviews yet',
              message: 'Guests can review after their trip ends.',
            ),
        ],
      );
    },
  );
}
