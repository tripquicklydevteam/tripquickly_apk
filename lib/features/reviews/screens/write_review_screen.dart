import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/bookings/widgets/booking_widgets.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/booking.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/slide_button.dart';

class WriteReviewScreen extends StatefulWidget {
  const WriteReviewScreen({super.key, required this.booking});

  final Booking booking;

  @override
  State<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends State<WriteReviewScreen> {
  final _text = TextEditingController();
  int _stars = 0;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    if (_stars == 0) {
      context.showMessage('Please choose a star rating.');
      return;
    }
    session.addReview(widget.booking, stars: _stars, text: _text.text.trim());
    context.showMessage('Thank you! Your review is waiting for approval.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Write a Review',
    bottom: SlideButton(label: 'Submit Review', onSubmitted: _submit),
    children: [
      ListingSummary(
        listing: widget.booking.listing,
        details:
            '${widget.booking.start.readable} to '
            '${widget.booking.end.readable}',
      ),
      const SectionTitle('How was your trip?'),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var star = 1; star <= 5; star++)
            IconButton(
              tooltip: plural(star, 'star'),
              isSelected: star <= _stars,
              iconSize: 40,
              padding: const EdgeInsets.all(6),
              color: Theme.of(context).colorScheme.primary,
              onPressed: () => setState(() => _stars = star),
              icon: Icon(
                star <= _stars ? Icons.star_rounded : Icons.star_border_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
        ],
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _text,
        minLines: 4,
        maxLines: 8,
        maxLength: 1000,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'What did you enjoy? What could be better?',
        ),
      ),
    ],
  );
}
