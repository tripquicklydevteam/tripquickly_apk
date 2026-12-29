import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/widgets/facility_icons.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/hotel_details.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';

/// A room with its photo, its facts, and the plans to book. Needs a
/// [RadioGroup] above it.
class RoomCard extends StatelessWidget {
  const RoomCard(
    this.room, {
    super.key,
    required this.selected,
    required this.onSelect,
    required this.onBook,
  });

  final HotelRoom room;
  final RoomType selected;
  final ValueChanged<RoomType> onSelect;
  final ValueChanged<RoomType> onBook;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isSelected = room.plans.contains(selected);
    final left = room.roomsLeft;
    final extras = [
      if (room.extraAdultPrice case final price?) 'extra adult ${price.rupees}',
      if (room.extraChildPrice case final price?) 'extra child ${price.rupees}',
    ].join(', ');
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isSelected ? colors.primary : colors.outlineVariant,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: isSelected ? null : () => onSelect(room.plans.first),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (room.images.firstOrNull case final image?)
                  AspectRatio(aspectRatio: 2, child: Photo(image)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        room.name,
                        style: TextStyle(
                          color: colors.onPrimaryContainer,
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (room.description case final text?) ...[
                        const SizedBox(height: 3),
                        Text(
                          text,
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      ],
                      const SizedBox(height: 12),
                      _SpecGrid([
                        if (room.category case final category?)
                          _Spec(
                            Icons.meeting_room_outlined,
                            'Room type',
                            category,
                          ),
                        if (room.bed case final bed?)
                          _Spec(Icons.king_bed_outlined, 'Bed type', bed),
                        if (room.view case final view?)
                          _Spec(Icons.landscape_outlined, 'View', view),
                        if (room.sizeSqft case final size?)
                          _Spec(
                            Icons.square_foot_rounded,
                            'Room size',
                            '$size sq ft',
                          ),
                        _Spec(
                          Icons.group_outlined,
                          'Sleeps up to',
                          guestLabel(room.maxAdults, room.maxChildren),
                        ),
                        if (left != null)
                          _Spec(
                            Icons.key_rounded,
                            'Availability',
                            left == 0
                                ? 'Sold out'
                                : left <= 5
                                ? 'Only $left left'
                                : '$left rooms left',
                            isUrgent: left <= 5,
                          )
                        else if (room.totalRooms case final total?)
                          _Spec(
                            Icons.key_rounded,
                            'Inventory',
                            plural(total, 'room'),
                          ),
                        if (room.isSmoking)
                          const _Spec(
                            Icons.smoking_rooms_rounded,
                            'Smoking',
                            'Allowed',
                          ),
                      ]),
                      if (room.amenities.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 14,
                          runSpacing: 8,
                          children: [
                            for (final amenity in room.amenities)
                              _Fact(facilityIcon(amenity), amenity),
                          ],
                        ),
                      ],
                      if (extras.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Per night: $extras',
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          for (final plan in room.plans) ...[
            const Divider(height: 1),
            _PlanRow(
              plan,
              isSelected: plan == selected,
              onSelect: () => onSelect(plan),
              onBook: left == 0 ? null : () => onBook(plan),
            ),
          ],
        ],
      ),
    );
  }
}

/// Two columns of facts, each as high as it needs to be.
class _SpecGrid extends StatelessWidget {
  const _SpecGrid(this.specs);

  final List<_Spec> specs;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 12,
    children: [
      for (var i = 0; i < specs.length; i += 2)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(child: specs[i]),
            Expanded(
              child: i + 1 < specs.length ? specs[i + 1] : const SizedBox(),
            ),
          ],
        ),
    ],
  );
}

class _Spec extends StatelessWidget {
  const _Spec(this.icon, this.label, this.value, {this.isUrgent = false});

  final IconData icon;
  final String label;
  final String value;
  final bool isUrgent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: isUrgent ? colors.error : colors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
              ),
              Text(
                value,
                style: TextStyle(
                  color: isUrgent ? colors.error : null,
                  fontSize: 14,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.label, {this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(
        icon,
        size: 17,
        color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          label,
          style: TextStyle(color: color, fontSize: 13, height: 1.3),
        ),
      ),
    ],
  );
}

/// Meals, AC, cancellation and payment on the left. Price and Book on the
/// right.
class _PlanRow extends StatelessWidget {
  const _PlanRow(
    this.plan, {
    required this.isSelected,
    required this.onSelect,
    required this.onBook,
  });

  final RoomType plan;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback? onBook;

  static IconData _mealIcon(String meals) {
    final name = meals.toLowerCase();
    if (name.contains('breakfast')) return Icons.free_breakfast_rounded;
    if (name.contains('room only')) return Icons.no_meals_rounded;
    if (name.contains('standard')) return Icons.sell_outlined;
    return Icons.restaurant_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final days = plan.weekendDays.map((day) => RoomType.weekdays[day - 1]);
    final ac = plan.acLabel;
    return Material(
      color: !isSelected
          ? Colors.transparent
          : isDark
          ? AppColors.nightBorder.withValues(alpha: 0.35)
          : AppColors.mist,
      child: InkWell(
        onTap: onSelect,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 14, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Radio<RoomType>(value: plan),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _mealIcon(plan.meals),
                            size: 20,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              plan.meals,
                              style: const TextStyle(
                                fontSize: 16,
                                height: 1.2,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (ac != null)
                        _Fact(
                          ac == 'AC'
                              ? Icons.ac_unit_rounded
                              : Icons.air_rounded,
                          '$ac room',
                        ),
                      switch (plan.freeCancelDays) {
                        null => _Fact(
                          Icons.event_busy_outlined,
                          'No refund after booking',
                          color: colors.error,
                        ),
                        0 => const _Fact(
                          Icons.event_available_rounded,
                          'Cancel free until check-in',
                        ),
                        final count => _Fact(
                          Icons.event_available_rounded,
                          'Cancel free up to '
                          '${plural(count, 'day')} before',
                        ),
                      },
                      _Fact(
                        plan.payment == StayPayment.online
                            ? Icons.credit_card_rounded
                            : Icons.storefront_outlined,
                        switch (plan.payment) {
                          StayPayment.atHotel => 'Pay at the hotel',
                          StayPayment.online => 'Pay in full when booking',
                          StayPayment.either => 'Pay now or at the hotel',
                        },
                      ),
                      if (plan.weekendPrice case final price?)
                        _Fact(
                          Icons.weekend_outlined,
                          '${price.rupees} on ${days.join(' and ')} nights',
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 92,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const SizedBox(height: 8),
                    if (plan.oldPrice > plan.price)
                      Text(
                        plan.oldPrice.rupees,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: AppColors.sale,
                          decorationThickness: 1.6,
                        ),
                      ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        plan.price.rupees,
                        style: TextStyle(
                          color: colors.onPrimaryContainer,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Text(
                      'per night',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(92, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onPressed: onBook,
                      child: FittedBox(
                        child: Text(
                          'Book',
                          semanticsLabel: 'Book ${plan.name}',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
