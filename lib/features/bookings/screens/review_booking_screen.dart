import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/bookings/data/booking_draft.dart';
import 'package:tripquickly/features/bookings/data/booking_rules.dart';
import 'package:tripquickly/features/bookings/screens/booking_confirmed_screen.dart';
import 'package:tripquickly/features/bookings/widgets/booking_widgets.dart';
import 'package:tripquickly/features/payments/screens/payment_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/account.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/gradient_button.dart';

/// Step 3: check everything, and use a coupon or TQ Coins.
class ReviewBookingScreen extends StatefulWidget {
  const ReviewBookingScreen({super.key, required this.draft});

  final BookingDraft draft;

  @override
  State<ReviewBookingScreen> createState() => _ReviewBookingScreenState();
}

class _ReviewBookingScreenState extends State<ReviewBookingScreen> {
  BookingDraft get _draft => widget.draft;

  void _pay() {
    final price = _draft.price(balance: session.coinBalance);
    final parts = BookingRules.instalments(
      payable: price.payable,
      paid: 0,
      bookedOn: DateTime.now(),
      travelDate: _draft.start!,
    );
    final dueNow = BookingRules.nextPayment(parts, DateTime.now());
    context.open<void>(
      PaymentScreen(
        isBookingStep: true,
        options: [
          if (price.payable == 0)
            const PaymentOption(
              label: 'Pay with TQ Coins',
              note: 'Your coins cover the full price.',
              amount: 0,
            )
          else ...[
            if (_draft.isPackage && dueNow < price.payable)
              PaymentOption(
                label: 'Pay in parts',
                note: 'Pay the rest before your trip, as in the payment plan.',
                amount: dueNow,
              ),
            if (_draft.room?.payment != StayPayment.atHotel)
              PaymentOption(
                label: 'Pay the full amount',
                note: 'Nothing more to pay before you travel.',
                amount: price.payable,
              ),
            if (_draft.room?.payment != StayPayment.online)
              PaymentOption(
                label: _draft.isPackage
                    ? 'Pay at our office'
                    : 'Pay at the hotel',
                note: _draft.isPackage
                    ? 'Your seats are on hold until the first payment.'
                    : 'Pay the full amount when you check in.',
                amount: 0,
              ),
          ],
        ],
        onPaid: (context, amount) {
          final booking = session.book(_draft, paid: amount);
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute<void>(
              builder: (_) => BookingConfirmedScreen(bookingId: booking.id),
            ),
            (route) => route.isFirst,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final balance = session.coinBalance;
    final price = _draft.price(balance: balance);
    final usable = Catalog.coupons.where((c) => _draft.base >= c.minimum);
    final colors = Theme.of(context).colorScheme;
    return AppPage(
      title: 'Review Booking',
      bottom: PriceBar(
        price: price.payable.rupees,
        note: 'total to pay',
        action: GradientButton(label: 'Continue', onPressed: _pay),
      ),
      children: [
        const BookingSteps(2),
        ListingSummary(
          listing: _draft.listing,
          details: [
            '${_draft.start!.readable} to ${_draft.end.readable}',
            guestLabel(_draft.adults, _draft.children),
            if (_draft.room case final room?)
              '${plural(_draft.rooms, 'room')}, ${room.name}',
            if (_draft.extras.isNotEmpty) extrasLabel(_draft.extras),
          ].join('\n'),
        ),
        const SectionTitle('Travellers'),
        Panel(
          child: Text(
            _draft.travellers.map((traveller) => traveller.name).join(', '),
            style: const TextStyle(fontSize: 15, height: 1.5),
          ),
        ),
        const SectionTitle('Offers'),
        Card(
          child: Column(
            children: [
              RadioGroup<Coupon?>(
                groupValue: _draft.coupon,
                onChanged: (coupon) => setState(() => _draft.coupon = coupon),
                child: Column(
                  children: [
                    const RadioListTile<Coupon?>(
                      value: null,
                      title: Text('No coupon'),
                    ),
                    for (final coupon in usable)
                      RadioListTile<Coupon?>(
                        value: coupon,
                        title: Text(coupon.code),
                        subtitle: Text(coupon.title),
                      ),
                  ],
                ),
              ),
              const Divider(),
              SwitchListTile(
                secondary: Icon(
                  Icons.monetization_on_outlined,
                  color: colors.primary,
                ),
                title: const Text('Use TQ Coins'),
                subtitle: Text(
                  balance == 0
                      ? 'You have no coins yet.'
                      : 'Balance: ${balance.grouped} (1 coin = ₹1)',
                ),
                value: _draft.useCoins,
                onChanged: balance == 0
                    ? null
                    : (isOn) => setState(() => _draft.useCoins = isOn),
              ),
            ],
          ),
        ),
        const SectionTitle('Price'),
        PricePanel(
          price: price,
          isPackage: _draft.isPackage,
          taxPercent: _draft.extras.isEmpty ? _draft.taxPercent : null,
          extraRows: [
            for (final extra in _draft.extras.keys)
              InfoRow(
                '${extra.name} (${extra.price.rupees} ${extra.charge.label})',
                _draft.amountOf(extra).rupees,
              ),
          ],
          baseLabel: _draft.isPackage
              ? '${_draft.listing.price.rupees} × '
                    '${plural(_draft.people, 'person', 'people')}'
              : !_draft.hasOnePrice
              ? '${plural(_draft.nights, 'night')} × '
                    '${plural(_draft.rooms, 'room')}, with weekend price'
              : '${(_draft.room?.price ?? _draft.listing.price).rupees} × '
                    '${plural(_draft.nights, 'night')} × '
                    '${plural(_draft.rooms, 'room')}',
        ),
        if (_draft.isPackage && price.payable > 0) ...[
          const SectionTitle('Payment plan'),
          InstalmentPanel(
            BookingRules.instalments(
              payable: price.payable,
              paid: 0,
              bookedOn: DateTime.now(),
              travelDate: _draft.start!,
            ),
          ),
        ],
        const SectionTitle('Cancellation policy'),
        BulletList(
          _draft.isPackage
              ? BookingRules.packageCancellationPolicy
              : BookingRules.stayCancellationOf(_draft.room),
          icon: Icons.event_busy_outlined,
        ),
      ],
    );
  }
}
