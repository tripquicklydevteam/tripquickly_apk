import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/error/app_exception.dart';
import 'package:tripquickly/features/bookings/widgets/booking_widgets.dart';
import 'package:tripquickly/features/payments/data/payment_repository.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/slide_button.dart';

/// A way to pay. An [amount] of zero means nothing is charged now.
class PaymentOption {
  const PaymentOption({
    required this.label,
    required this.note,
    required this.amount,
  });

  final String label;
  final String note;
  final int amount;
}

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({
    super.key,
    required this.options,
    required this.onPaid,
    this.isBookingStep = false,
  });

  final List<PaymentOption> options;

  /// Called once the payment is through, or at once when nothing is charged.
  final void Function(BuildContext context, int amount) onPaid;
  final bool isBookingStep;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late PaymentOption _option = widget.options.first;
  bool _isPaying = false;
  String? _error;

  Future<void> _pay() async {
    final amount = _option.amount;
    setState(() {
      _isPaying = true;
      _error = null;
    });
    String? failure;
    try {
      if (amount > 0) await paymentRepository.pay(amount);
    } on AppException catch (e) {
      failure = e.message;
    } on Exception catch (e) {
      debugPrint('Payment failed: $e');
      failure = 'The payment did not go through. Please try again.';
    }
    if (!mounted) return;
    setState(() {
      _isPaying = false;
      _error = failure;
    });
    if (failure == null) widget.onPaid(context, amount);
  }

  @override
  Widget build(BuildContext context) {
    final amount = _option.amount;
    // Leaving mid-payment could hide whether it went through.
    return PopScope(
      canPop: !_isPaying,
      child: AppPage(
        title: 'Payment',
        bottom: SlideButton(
          label: amount > 0 ? 'Pay ${amount.rupees}' : 'Confirm Booking',
          busyLabel: _isPaying ? 'Please wait...' : null,
          onSubmitted: _pay,
        ),
        children: [
          if (widget.isBookingStep) const BookingSteps(3),
          const Notice(
            'Demo payment: no money is taken. Real payments will open '
            'Razorpay for UPI, cards and net banking.',
            icon: Icons.science_outlined,
          ),
          const SectionTitle('How would you like to pay?'),
          RadioGroup<PaymentOption>(
            groupValue: _option,
            onChanged: (option) {
              if (!_isPaying) setState(() => _option = option ?? _option);
            },
            child: Column(
              spacing: 12,
              children: [
                for (final option in widget.options)
                  Card(
                    child: RadioListTile<PaymentOption>(
                      value: option,
                      title: Text(
                        option.label,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      subtitle: Text(
                        option.amount > 0
                            ? '${option.amount.rupees} now. ${option.note}'
                            : option.note,
                        style: const TextStyle(height: 1.4),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (_error case final error?)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
