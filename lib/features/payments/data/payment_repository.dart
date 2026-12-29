/// Takes a payment. Throws an AppException with a message to show on failure.
abstract interface class PaymentRepository {
  Future<void> pay(int amount);
}

/// Stand-in until Razorpay is connected. NO MONEY IS TAKEN and every payment
/// succeeds. Must be replaced before release.
class DemoPaymentRepository implements PaymentRepository {
  const DemoPaymentRepository();

  @override
  Future<void> pay(int amount) =>
      Future.delayed(const Duration(milliseconds: 900));
}

// TODO(backend): open Razorpay Checkout with the order made by the API, and
// treat it as paid only after the API has verified the signature.
PaymentRepository paymentRepository = const DemoPaymentRepository();
