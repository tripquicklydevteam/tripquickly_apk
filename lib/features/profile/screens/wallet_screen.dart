import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/bookings/screens/trips_tab.dart';
import 'package:tripquickly/features/offers/screens/refer_screen.dart';
import 'package:tripquickly/features/profile/widgets/coin_widgets.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/account.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/card_heading.dart';
import 'package:tripquickly/shared/widgets/common.dart';

enum _CoinFilter {
  all('All'),
  credit('Credit'),
  debit('Debit');

  const _CoinFilter(this.label);

  final String label;

  bool holds(CoinEntry entry) => switch (this) {
    all => true,
    credit => entry.coins > 0,
    debit => entry.coins < 0,
  };
}

/// TQ Coin balance, how to earn more, and the history.
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  _CoinFilter _filter = _CoinFilter.all;

  void _openTrips() => context.open<void>(
    TripsTab(
      onExplore: () => Navigator.of(context).popUntil((route) => route.isFirst),
    ),
  );

  @override
  Widget build(BuildContext context) => SessionBuilder(
    builder: (context, session) {
      final balance = session.coinBalance;
      final earned = session.coinHistory
          .where(_CoinFilter.credit.holds)
          .fold(0, (sum, entry) => sum + entry.coins);
      final shown = session.coinHistory.where(_filter.holds).toList();
      return AppPage(
        title: 'My TQ Coins',
        children: [
          CoinTotals(
            hero: CoinHero(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Available Balance'),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      spacing: 10,
                      children: [
                        const TqCoin(size: 44),
                        Text(
                          balance.grouped,
                          style: const TextStyle(
                            fontSize: 38,
                            height: 1.2,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Worth ${balance.rupees}',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
            totals: [
              CoinTotal(
                'Total Earned',
                earned > 0 ? '+${earned.grouped}' : '0',
                color: AppColors.success,
              ),
              CoinTotal(
                'Total Used',
                (balance - earned).grouped,
                color: AppColors.error,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const CoinRate(),
          const SizedBox(height: 12),
          Panel(child: _ways()),
          const SizedBox(height: 12),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    const CardHeading(
                      'Coin History',
                      icon: Icons.history_rounded,
                    ),
                    _FilterSwitch(
                      selected: _filter,
                      onSelect: (filter) => setState(() => _filter = filter),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (shown.isEmpty)
                  const EmptyState(
                    icon: Icons.monetization_on_outlined,
                    title: 'No coins here yet',
                    message: 'Coins you earn or use will show here.',
                  )
                else
                  CoinLines(shown),
              ],
            ),
          ),
        ],
      );
    },
  );

  Widget _ways() {
    final ways = [
      CoinTip(
        icon: Icons.group_add_outlined,
        title: 'Refer a Friend',
        text:
            'When your friend joins with your referral code, you both get '
            '${AppSession.referralCoins} TQ Coins.',
        link: 'Get your referral code',
        onTap: () => context.open<void>(const ReferScreen()),
      ),
      CoinTip(
        icon: Icons.luggage_outlined,
        title: 'Booking cancellation',
        text:
            'If you cancel a booking, your refund is added to your wallet as '
            'TQ Coins.',
        link: 'Go to My Trips',
        onTap: _openTrips,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CardHeading(
          'How to earn TQ Coins',
          icon: Icons.savings_outlined,
          note: 'Coins are added to your wallet automatically.',
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) => constraints.maxWidth >= 560
              ? IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [for (final way in ways) Expanded(child: way)],
                  ),
                )
              : Column(spacing: 10, children: ways),
        ),
      ],
    );
  }
}

/// All, Credit and Debit in one rounded bar.
class _FilterSwitch extends StatelessWidget {
  const _FilterSwitch({required this.selected, required this.onSelect});

  final _CoinFilter selected;
  final ValueChanged<_CoinFilter> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(99),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final filter in _CoinFilter.values)
              Semantics(
                button: true,
                selected: filter == selected,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(filter),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    constraints: const BoxConstraints(minHeight: 40),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.blue.withValues(
                        alpha: filter == selected ? 1 : 0,
                      ),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        filter.label,
                        style: TextStyle(
                          color: filter == selected
                              ? Colors.white
                              : colors.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
