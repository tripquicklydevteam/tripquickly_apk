import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/account.dart';
import 'package:tripquickly/shared/widgets/common.dart';

class ReviewCard extends StatelessWidget {
  const ReviewCard(this.review, {super.key});

  final Review review;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            review.listingTitle,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Semantics(
            label: '${review.stars} out of 5 stars',
            child: Row(
              children: [
                for (var star = 1; star <= 5; star++)
                  Icon(
                    star <= review.stars
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
              ],
            ),
          ),
          if (review.text.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(review.text, style: const TextStyle(height: 1.45)),
          ],
          const SizedBox(height: 8),
          Text(
            '${review.date.readable}  •  Waiting for approval',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 13,
            ),
          ),
        ],
      ),
    ),
  );
}
