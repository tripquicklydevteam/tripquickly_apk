import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/shared/widgets/soft_pill.dart';
import 'package:tripquickly/shared/widgets/pill_button.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/bookings/data/booking_rules.dart';
import 'package:tripquickly/features/bookings/screens/invoice_screen.dart';
import 'package:tripquickly/features/bookings/widgets/booking_actions.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/booking.dart';

/// How much of a package is paid, and its four payments: paid with an invoice,
/// due with a pay button, or upcoming. A table on tablets.
class PartPayments extends StatelessWidget {
  const PartPayments(this.booking, {super.key});

  final Booking booking;

  static const _tableWidth = 620.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final isTable = constraints.maxWidth >= _tableWidth;
      final colors = Theme.of(context).colorScheme;
      final today = DateTime.now().dateOnly;
      final parts = BookingRules.instalmentsOf(booking);
      // Paid one after the other, so only the first open one has a button.
      final next = parts.indexWhere((part) => !part.isPaid);
      final title = Text(
        'Part Payments',
        style: TextStyle(
          color: colors.onPrimaryContainer,
          fontSize: 16,
          fontWeight: FontWeight.w900,
        ),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isTable)
            Row(
              children: [
                Expanded(child: title),
                Expanded(child: _Progress(booking)),
              ],
            )
          else ...[
            title,
            const SizedBox(height: 8),
            _Progress(booking),
          ],
          SizedBox(height: isTable ? 12 : 4),
          if (isTable) const _TableHead(),
          for (final (index, part) in parts.indexed) ...[
            if (index > 0) const Divider(height: 1),
            _Part(
              booking: booking,
              part: part,
              isNext: index == next,
              isDue: index == next || !part.dueOn.isAfter(today),
              isTable: isTable,
            ),
          ],
        ],
      );
    },
  );
}

class _Progress extends StatelessWidget {
  const _Progress(this.booking);

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final green = SoftPill.textOn(context, AppColors.success);
    final share = booking.paid / booking.price.payable;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: 'Paid ',
                  children: [
                    TextSpan(
                      text: booking.paid.rupees,
                      style: TextStyle(
                        color: green,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    TextSpan(text: ' of ${booking.price.payable.rupees}'),
                  ],
                ),
                style: const TextStyle(fontSize: 13),
              ),
            ),
            Text(
              '${(share * 100).round()}%',
              style: const TextStyle(fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: share,
            minHeight: 8,
            color: green,
            backgroundColor: colors.outline.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(99),
          ),
        ),
      ],
    );
  }
}

/// The widths of the table columns, next to each other.
const _columns = (payment: 30, amount: 15, status: 26, via: 14, action: 25);

class _TableHead extends StatelessWidget {
  const _TableHead();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Widget cell(String label, int flex, {bool isLast = false}) => Expanded(
      flex: flex,
      child: Text(
        label,
        textAlign: isLast ? TextAlign.end : null,
        style: TextStyle(
          color: colors.onSurfaceVariant,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          cell('Payment', _columns.payment),
          cell('Amount', _columns.amount),
          cell('Status', _columns.status),
          cell('Paid via', _columns.via),
          cell('Invoice / Pay', _columns.action, isLast: true),
        ],
      ),
    );
  }
}

class _Part extends StatelessWidget {
  const _Part({
    required this.booking,
    required this.part,
    required this.isNext,
    required this.isDue,
    required this.isTable,
  });

  final Booking booking;
  final Instalment part;
  final bool isNext;
  final bool isDue;
  final bool isTable;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final small = TextStyle(
      color: colors.onSurfaceVariant,
      fontSize: 12.5,
      height: 1.35,
    );
    final payment = part.payment;
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          part.label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
        ),
        Text(part.note, style: small),
      ],
    );
    final amount = Text(
      part.amount.rupees,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
    );
    final when = switch (payment) {
      final payment? when isTable => payment.on.withTime,
      final payment? =>
        '${payment.on.withTime} '
            '•\u00A0${payment.method.replaceAll(' ', '\u00A0')}',
      null => 'Pay by ${part.dueOn.readable}',
    };
    final status = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (part.isPaid)
          const SoftPill.paid()
        else
          SoftPill(
            isDue ? 'Due' : 'Upcoming',
            isDue ? AppColors.due : colors.onSurfaceVariant,
          ),
        const SizedBox(height: 4),
        Text(when, style: small),
      ],
    );
    final action = _action(context);

    if (isTable) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Expanded(flex: _columns.payment, child: title),
            Expanded(flex: _columns.amount, child: amount),
            Expanded(flex: _columns.status, child: status),
            Expanded(
              flex: _columns.via,
              child: Text(payment?.method ?? '', style: small),
            ),
            Expanded(
              flex: _columns.action,
              child: Align(alignment: Alignment.centerRight, child: action),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: title),
              const SizedBox(width: 10),
              amount,
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(flex: 5, child: status),
              const SizedBox(width: 10),
              Expanded(
                flex: 4,
                child: Align(alignment: Alignment.centerRight, child: action),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _action(BuildContext context) {
    if (part.payment case final payment?) {
      return PillButton(
        icon: Icons.receipt_long_outlined,
        label: 'Invoice',
        onPressed: () => context.open<void>(
          InvoiceScreen(
            booking: booking,
            payment: payment,
            amount: part.amount,
            label: part.label,
          ),
        ),
      );
    }
    if (isNext) {
      return PillButton(
        icon: Icons.credit_card_rounded,
        label: 'Pay ${nextPaymentOf(booking).rupees}',
        isMain: true,
        onPressed: () => payForBooking(context, booking),
      );
    }
    // Part of the button above when it is due already.
    if (isDue) return const SizedBox.shrink();
    return PillButton(
      icon: Icons.lock_outline_rounded,
      label: 'Pay ${part.amount.rupees}',
    );
  }
}
