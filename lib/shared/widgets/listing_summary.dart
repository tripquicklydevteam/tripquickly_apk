import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/bookings/data/booking_draft.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/listing.dart';

/// The first part of a hotel, homestay or package page, between the photos and the cards.

Color _solid(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? AppColors.royalBlue
    : AppColors.navy;

/// A box with a thin outline, filled when it is chosen.
BoxDecoration _box(
  BuildContext context, {
  double radius = 16,
  bool isChosen = false,
}) {
  final theme = Theme.of(context);
  return BoxDecoration(
    color: isChosen
        ? _solid(context)
        : theme.brightness == Brightness.dark
        ? AppColors.nightRaised
        : Colors.white,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: isChosen ? _solid(context) : theme.colorScheme.outlineVariant,
    ),
  );
}

/// A solid round-ended button.
class SolidButton extends StatelessWidget {
  const SolidButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;

  /// After the label.
  final IconData? icon;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(
      backgroundColor: _solid(context),
      foregroundColor: Colors.white,
      minimumSize: const Size(0, 56),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      shape: const StadiumBorder(),
    ),
    onPressed: onPressed,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          if (icon case final icon?) ...[
            const SizedBox(width: 14),
            Icon(icon, size: 21),
          ],
        ],
      ),
    ),
  );
}

/// The name and place, with the rating in a box beside them.
class ListingTitle extends StatelessWidget {
  const ListingTitle(
    this.listing, {
    super.key,
    required this.place,
    required this.onReviews,
  });

  final Listing listing;
  final String place;
  final VoidCallback onReviews;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  listing.title,
                  style: TextStyle(
                    color: colors.onPrimaryContainer,
                    fontSize: 23,
                    height: 1.2,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 20,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      place,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _RatingBox(listing, onTap: onReviews),
      ],
    );
  }
}

class _RatingBox extends StatelessWidget {
  const _RatingBox(this.listing, {required this.onTap});

  final Listing listing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Packages have no rating yet.
    final (rating, count, label) = switch (listing) {
      Stay(:final rating, :final ratingCount, :final reviewsLabel) => (
        rating,
        ratingCount,
        reviewsLabel,
      ),
      TourPackage() => (null, 0, ''),
    };
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Semantics(
        button: true,
        label: rating == null ? 'Reviews' : 'Rated $rating out of 5, $label',
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minWidth: 78, minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: _box(context),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    if (rating != null)
                      Text(
                        '$rating',
                        style: TextStyle(
                          color: colors.onPrimaryContainer,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    Icon(Icons.star_rounded, size: 21, color: colors.primary),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  rating == null || count == 0
                      ? 'Reviews'
                      : '(${plural(count, 'review')})',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Up to four facts, side by side.
class FactRow extends StatelessWidget {
  const FactRow(this.facts, {super.key});

  final List<(IconData, String)> facts;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: _box(context, radius: 18),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, (icon, label)) in facts.take(4).indexed) ...[
                if (i > 0) const VerticalDivider(width: 1),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      children: [
                        Icon(icon, size: 28, color: colors.primary),
                        const SizedBox(height: 6),
                        Text(
                          label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// What it costs, and the way to the part of the page that explains it.
class PriceRow extends StatelessWidget {
  const PriceRow({
    super.key,
    required this.label,
    required this.price,
    this.name,
    required this.note,
    required this.action,
    required this.onAction,
  });

  final String label;
  final Widget price;

  /// What the price is for.
  final String? name;
  final String note;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final faint = TextStyle(color: colors.onSurfaceVariant, fontSize: 13.5);
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: faint),
              price,
              if (name case final name?)
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              Text(note, style: faint),
            ],
          ),
        ),
        Flexible(
          child: Align(
            alignment: Alignment.centerRight,
            heightFactor: 1,
            child: SolidButton(label: action, onPressed: onAction),
          ),
        ),
      ],
    );
  }
}

/// A title on the page itself, not in a card.
class SummaryTitle extends StatelessWidget {
  const SummaryTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: TextStyle(
        color: Theme.of(context).colorScheme.onPrimaryContainer,
        fontSize: 18,
        fontWeight: FontWeight.w900,
      ),
    ),
  );
}

/// The first day, and for stays the number of nights, each picked from a row.
class TripDates extends StatelessWidget {
  const TripDates({
    super.key,
    required this.draft,
    required this.onChanged,
    required this.onMore,
  });

  final BookingDraft draft;
  final VoidCallback onChanged;

  /// Opens the calendar and the guests.
  final VoidCallback onMore;

  static const _days = 14;

  @override
  Widget build(BuildContext context) {
    final first = draft.earliest;
    final start = draft.start;
    final dates = [
      // A day from the calendar can be later than the row goes.
      if (start != null && first.daysUntil(start) >= _days) start,
      for (var i = 0; i < _days; i++) first.addDays(i),
    ];
    final nights = {1, 2, 3, 4, 5, 7, draft.stayNights}.toList()..sort();
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: SummaryTitle(
                  draft.isPackage
                      ? 'Choose your start date'
                      : 'Choose your dates',
                ),
              ),
              TextButton(onPressed: onMore, child: const Text('Calendar')),
            ],
          ),
          _ChipRow([
            for (final date in dates)
              _DateChip(
                top: RoomType.weekdays[date.weekday - 1],
                label: date.dayMonth,
                isChosen: date == start,
                onTap: () {
                  draft.start = date;
                  onChanged();
                },
              ),
          ]),
          if (!draft.isPackage) ...[
            const SizedBox(height: 10),
            _ChipRow([
              for (final count in nights)
                _DateChip(
                  label: plural(count, 'night'),
                  isChosen: count == draft.stayNights,
                  onTap: () {
                    draft.stayNights = count;
                    onChanged();
                  },
                ),
            ]),
          ],
        ],
      ),
    );
  }
}

class _ChipRow extends StatelessWidget {
  const _ChipRow(this.chips);

  final List<Widget> chips;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    // Chips run off the sides of the page, not of the column.
    clipBehavior: Clip.none,
    child: Row(spacing: 8, children: chips),
  );
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    this.top,
    required this.label,
    required this.isChosen,
    required this.onTap,
  });

  final String? top;
  final String label;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      selected: isChosen,
      label: [?top, label].join(' '),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Duration(milliseconds: still ? 0 : 200),
          constraints: BoxConstraints(
            minWidth: 72,
            minHeight: top == null ? 48 : 62,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: _box(context, isChosen: isChosen),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 3,
            children: [
              if (top case final top?)
                Text(
                  top,
                  style: TextStyle(
                    color: isChosen ? Colors.white : colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              Text(
                label,
                style: TextStyle(
                  color: isChosen ? Colors.white : colors.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
