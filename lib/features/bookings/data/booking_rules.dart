import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/booking.dart';
import 'package:tripquickly/shared/models/listing.dart';

class Instalment {
  const Instalment({
    required this.label,
    required this.amount,
    required this.dueOn,
    required this.isPaid,
    this.note = '',
    this.payment,
  });

  final String label;
  final int amount;
  final DateTime dueOn;
  final bool isPaid;

  /// When it is due by the policy, such as "60 days before journey (25%)".
  final String note;

  /// The payment that covered it, when known.
  final Payment? payment;
}

/// The payment and cancellation policy, as published on the website and used
/// by the backend.
abstract final class BookingRules {
  static const stayTaxPercent = 12;
  static const adultsPerRoom = 2;

  static const _parts = [
    (label: '1st Payment', daysBefore: null),
    (label: '2nd Payment', daysBefore: 60),
    (label: '3rd Payment', daysBefore: 30),
    (label: 'Final Payment', daysBefore: 7),
  ];

  static const paymentPolicy = [
    '1st payment: 25% at the time of booking.',
    '2nd payment: 25% by 60 days before travel.',
    '3rd payment: 25% by 30 days before travel.',
    'Final payment: 25% by 7 days before travel.',
    'Dates that have already passed are paid at the time of booking.',
  ];

  static const packageCancellationPolicy = [
    '31 or more days before travel: no charge.',
    '16–30 days before travel: 25% charge.',
    '8–15 days before travel: 50% charge.',
    '4–7 days before travel: 75% charge.',
    '3 days or less before travel: 100% charge.',
    'Train and flight cancellation charges are extra.',
  ];

  static const stayCancellationPolicy = [
    '1 or more days before check-in: no charge.',
    'On the check-in day: 100% charge.',
  ];

  static List<String> stayCancellationOf(RoomType? room) {
    if (room == null ||
        (room.freeCancelDays == 1 && room.lateCancelPercent == 100)) {
      return stayCancellationPolicy;
    }
    final charge = '${room.lateCancelPercent}% charge.';
    return switch (room.freeCancelDays) {
      null => ['Any time after booking: $charge'],
      0 => ['Until check-in: no charge.'],
      final days => [
        '$days or more days before check-in: no charge.',
        'Later than that: $charge',
      ],
    };
  }

  /// A package is paid in four equal parts; the last takes the rounding.
  static List<Instalment> instalments({
    required int payable,
    required int paid,
    required DateTime bookedOn,
    required DateTime travelDate,
    List<Payment> payments = const [],
  }) {
    final share = payable ~/ _parts.length;
    var sum = 0;
    return [
      for (final (index, part) in _parts.indexed)
        () {
          final amount = index == _parts.length - 1 ? payable - sum : share;
          sum += amount;
          final due = part.daysBefore == null
              ? bookedOn.dateOnly
              : travelDate.addDays(-part.daysBefore!);
          return Instalment(
            label: part.label,
            amount: amount,
            dueOn: due.isBefore(bookedOn.dateOnly) ? bookedOn.dateOnly : due,
            isPaid: sum <= paid,
            note: part.daysBefore == null
                ? 'At the time of booking (25%)'
                : '${part.daysBefore} days before journey (25%)',
            payment: sum <= paid ? _paymentAt(sum, payments) : null,
          );
        }(),
    ];
  }

  static List<Instalment> instalmentsOf(Booking booking) => instalments(
    payable: booking.price.payable,
    paid: booking.paid,
    bookedOn: booking.bookedOn,
    travelDate: booking.start,
    payments: booking.payments,
  );

  /// The one of [payments] that brought the money paid up to [sum].
  static Payment? _paymentAt(int sum, List<Payment> payments) {
    var total = 0;
    for (final payment in payments) {
      total += payment.amount;
      if (total >= sum) return payment;
    }
    return null;
  }

  /// Everything due by [today], or the next part when nothing is due yet.
  static int nextPayment(List<Instalment> parts, DateTime today) {
    final open = parts.where((part) => !part.isPaid);
    final due = open
        .where((part) => !part.dueOn.isAfter(today.dateOnly))
        .fold(0, (sum, part) => sum + part.amount);
    return due > 0 ? due : (open.firstOrNull?.amount ?? 0);
  }

  static int cancellationPercent(
    ListingKind kind, {
    required int daysBefore,
    RoomType? room,
  }) {
    if (kind != ListingKind.package) {
      final free = room == null ? 1 : room.freeCancelDays;
      return free != null && daysBefore >= free
          ? 0
          : room?.lateCancelPercent ?? 100;
    }
    return switch (daysBefore) {
      > 30 => 0,
      > 15 => 25,
      > 7 => 50,
      > 3 => 75,
      _ => 100,
    };
  }

  /// The charge is a share of what was paid, TQ Coins included.
  static ({int percent, int charge, int refund}) cancellation(
    Booking booking,
    DateTime today,
  ) {
    final percent = cancellationPercent(
      booking.listing.kind,
      daysBefore: today.daysUntil(booking.start),
      room: booking.room,
    );
    final spent = booking.paid + booking.price.coins;
    final charge = (spent * percent / 100).round();
    return (percent: percent, charge: charge, refund: spent - charge);
  }
}
