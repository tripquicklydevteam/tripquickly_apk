import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/shared/widgets/facility_icons.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/hotel_details.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/listing_page.dart';
import 'package:tripquickly/shared/widgets/section_tint.dart';

/// The parts of the hotel page that need [HotelDetails].

/// A facility as a round icon with its name below.
class FacilityCircle extends StatelessWidget {
  const FacilityCircle(this.icon, this.label, {super.key, this.width = 74});

  final IconData icon;
  final String label;
  final double width;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: width,
      child: Column(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: onCardTint(context),
            foregroundColor: colors.onPrimaryContainer,
            child: Icon(icon, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12.5,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

/// Stars, the kind of property and its categories.
class HotelCategories extends StatelessWidget {
  const HotelCategories(this.stay, {super.key});

  final Stay stay;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final details = stay.details;
    final kind = [
      if (stay.stars case final stars?) '$stars-star',
      details?.typeLabel ?? stay.kind.label,
    ].join(' ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: kind,
          excludeSemantics: true,
          child: Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (stay.stars case final stars?)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < stars; i++)
                      Icon(Icons.star_rounded, size: 20, color: colors.primary),
                  ],
                ),
              Text(
                kind,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        if (details != null && details.categories.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in details.categories) _Chip(category),
            ],
          ),
        ],
      ],
    );
  }
}

/// Round icons in rows of four, or more on wide screens. Two rows until all are
/// asked for.
class AmenityGrid extends StatefulWidget {
  const AmenityGrid(this.amenities, {super.key});

  final List<String> amenities;

  @override
  State<AmenityGrid> createState() => _AmenityGridState();
}

class _AmenityGridState extends State<AmenityGrid> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final all = widget.amenities;
      final columns = (box.maxWidth / 82).floor().clamp(3, 7);
      final shown = _isOpen ? all.length : columns * 2;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            runSpacing: 14,
            children: [
              for (final amenity in all.take(shown))
                FacilityCircle(
                  facilityIcon(amenity),
                  amenity,
                  width: box.maxWidth / columns,
                ),
            ],
          ),
          if (all.length > columns * 2)
            TextButton(
              onPressed: () => setState(() => _isOpen = !_isOpen),
              child: Text(
                _isOpen ? 'Show less' : 'View all ${all.length} amenities',
              ),
            ),
        ],
      );
    },
  );
}

/// The first paragraph, and the rest once Read more is tapped.
class HotelDescription extends StatefulWidget {
  const HotelDescription(this.paragraphs, {super.key});

  final List<String> paragraphs;

  @override
  State<HotelDescription> createState() => _HotelDescriptionState();
}

class _HotelDescriptionState extends State<HotelDescription> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    final all = widget.paragraphs;
    final isLong = all.length > 1 || all.first.length > 160;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _isOpen ? all.join('\n\n') : all.first,
          maxLines: isLong && !_isOpen ? 4 : null,
          overflow: isLong && !_isOpen ? TextOverflow.ellipsis : null,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 15,
            height: 1.5,
          ),
        ),
        if (isLong)
          Center(
            child: TextButton.icon(
              iconAlignment: IconAlignment.end,
              onPressed: () => setState(() => _isOpen = !_isOpen),
              icon: Icon(
                _isOpen
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
              ),
              label: Text(_isOpen ? 'Read less' : 'Read more'),
            ),
          ),
      ],
    );
  }
}

/// The rating, what guests said in short, and the newest review.
class ReviewsPreview extends StatelessWidget {
  const ReviewsPreview(this.stay, {super.key, required this.onOpen});

  final Stay stay;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final reviews = stay.details?.reviews ?? const <GuestReview>[];
    return DetailSection(
      title: stay.details == null ? 'Google reviews' : 'Reviews',
      count: stay.ratingCount,
      action: 'See all',
      onAction: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Tag('${stay.rating}', icon: Icons.star_rounded),
              for (final review in reviews.take(3))
                if (review.title case final title?) Tag(title),
            ],
          ),
          if (reviews.firstOrNull case final review?) ...[
            const SizedBox(height: 14),
            _Reviewer(review),
            if (review.text case final text?) ...[
              const SizedBox(height: 8),
              Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(height: 1.45),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// When to arrive and leave.
class StayTimes extends StatelessWidget {
  const StayTimes(this.details, {super.key});

  final HotelDetails details;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _Time(Icons.login_rounded, 'Check-in from', details.checkIn),
      ),
      Expanded(
        child: _Time(Icons.logout_rounded, 'Check-out by', details.checkOut),
      ),
    ],
  );
}

class _Chip extends StatelessWidget {
  const _Chip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(
        border: Border.all(color: colors.primary),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: colors.onPrimaryContainer,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Time extends StatelessWidget {
  const _Time(this.icon, this.label, this.time);

  final IconData icon;
  final String label;
  final String? time;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Icon(icon, color: colors.primary),
        const SizedBox(height: 6),
        Text(
          time ?? 'Ask the hotel',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.onPrimaryContainer,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
        ),
      ],
    );
  }
}

/// Extras to add to the stay, each with an Add button or a count.
class StayExtras extends StatelessWidget {
  const StayExtras({
    super.key,
    required this.extras,
    required this.chosen,
    required this.onChanged,
  });

  final List<StayExtra> extras;
  final Map<StayExtra, int> chosen;
  final void Function(StayExtra extra, int count) onChanged;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (index, extra) in extras.indexed) ...[
        if (index > 0) const Divider(indent: 16, endIndent: 16),
        _ExtraRow(
          extra,
          count: chosen[extra] ?? 0,
          onChanged: (count) => onChanged(extra, count),
        ),
      ],
    ],
  );
}

class _ExtraRow extends StatelessWidget {
  const _ExtraRow(this.extra, {required this.count, required this.onChanged});

  final StayExtra extra;
  final int count;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: onCardTint(context),
            foregroundColor: colors.onPrimaryContainer,
            child: Icon(facilityIcon(extra.name), size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  extra.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (extra.description case final text?)
                  Text(
                    text,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          text: extra.price.rupees,
                          style: TextStyle(
                            color: colors.onPrimaryContainer,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                          children: [
                            TextSpan(
                              text: ' ${extra.charge.label}',
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (count == 0)
                      OutlinedButton(
                        style: _compact,
                        onPressed: () => onChanged(1),
                        child: Text('Add', semanticsLabel: 'Add ${extra.name}'),
                      )
                    else if (extra.maxQuantity == 1)
                      FilledButton.icon(
                        style: _compact,
                        onPressed: () => onChanged(0),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: Text(
                          'Added',
                          semanticsLabel: '${extra.name} added. Tap to remove',
                        ),
                      )
                    else
                      _count(),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static final _compact = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16)),
  );

  Widget _count() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton.outlined(
        tooltip: 'Fewer: ${extra.name}',
        onPressed: () => onChanged(count - 1),
        icon: const Icon(Icons.remove_rounded, size: 20),
      ),
      SizedBox(
        width: 26,
        child: Text(
          '$count',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
        ),
      ),
      IconButton.outlined(
        tooltip: 'More: ${extra.name}',
        onPressed: count < extra.maxQuantity
            ? () => onChanged(count + 1)
            : null,
        icon: const Icon(Icons.add_rounded, size: 20),
      ),
    ],
  );
}

class HouseRules extends StatelessWidget {
  const HouseRules(this.rules, {super.key});

  final List<HouseRule> rules;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final rule in rules)
        BulletList(
          [rule.text],
          icon: switch (rule.kind) {
            RuleKind.couples => Icons.favorite_outline_rounded,
            RuleKind.localId => Icons.home_work_outlined,
            RuleKind.idProof => Icons.badge_outlined,
            RuleKind.children => Icons.child_care_rounded,
            RuleKind.smoking => Icons.smoke_free_rounded,
            RuleKind.pets => Icons.pets_rounded,
            RuleKind.other => Icons.info_outline_rounded,
          },
        ),
    ],
  );
}

/// The average, how the stars are spread, and every review.
class GuestReviews extends StatelessWidget {
  const GuestReviews(this.stay, this.details, {super.key});

  final Stay stay;
  final HotelDetails details;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 12,
    children: tintCards(context, [
      if (stay.rating != null && details.starCounts.isNotEmpty)
        _summary(context),
      for (final review in details.reviews) _ReviewPanel(review),
    ]),
  );

  Widget _summary(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final total = details.starCounts.values.fold(0, (sum, n) => sum + n);
    return Panel(
      child: Row(
        children: [
          Column(
            children: [
              Text(
                '${stay.rating}',
                style: TextStyle(
                  color: colors.onPrimaryContainer,
                  fontSize: 40,
                  height: 1.1,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                stay.reviewsLabel,
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              children: [
                for (var stars = 5; stars >= 1; stars--)
                  _bar(context, stars, details.starCounts[stars] ?? 0, total),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar(BuildContext context, int stars, int count, int total) =>
      Semantics(
        label: '$stars stars: ${plural(count, 'review')}',
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            spacing: 6,
            children: [
              Text('$stars', style: const TextStyle(fontSize: 13)),
              Icon(
                Icons.star_rounded,
                size: 14,
                color: Theme.of(context).colorScheme.primary,
              ),
              Expanded(
                child: LinearProgressIndicator(
                  value: total == 0 ? 0 : count / total,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(99),
                  backgroundColor: onCardTint(context),
                ),
              ),
              SizedBox(
                width: 20,
                child: Text(
                  '$count',
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      );
}

class _ReviewPanel extends StatelessWidget {
  const _ReviewPanel(this.review);

  final GuestReview review;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final faint = TextStyle(color: colors.onSurfaceVariant, fontSize: 13);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Reviewer(review),
          const SizedBox(height: 10),
          if (review.title case final title?)
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
          if (review.text case final text?)
            Text(text, style: const TextStyle(height: 1.45)),
          if (review.reply case final reply?) ...[
            const SizedBox(height: 8),
            Text('Reply from the hotel: $reply', style: faint),
          ],
        ],
      ),
    );
  }
}

class _Reviewer extends StatelessWidget {
  const _Reviewer(this.review);

  final GuestReview review;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final faint = TextStyle(color: colors.onSurfaceVariant, fontSize: 13);
    // "Nov 2026", without the day.
    final month = review.travelled?.readable.split(' ').skip(1).join(' ');
    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: onCardTint(context),
          foregroundColor: colors.onPrimaryContainer,
          child: Text(
            review.name.substring(0, 1),
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                review.name,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              Text(
                [if (review.isVerified) 'Verified stay', ?month].join(' • '),
                style: faint,
              ),
            ],
          ),
        ),
        Semantics(
          label: '${review.stars} out of 5 stars',
          excludeSemantics: true,
          child: Tag('${review.stars}', icon: Icons.star_rounded),
        ),
      ],
    );
  }
}
