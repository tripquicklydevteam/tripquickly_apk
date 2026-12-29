import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/core/utils/contact_launcher.dart';
import 'package:tripquickly/features/profile/widgets/coin_widgets.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/account.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/card_heading.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/gradient_button.dart';

/// The referral code to share, and what it has earned. Looks like My TQ Coins.
class ReferScreen extends StatelessWidget {
  const ReferScreen({super.key});

  static const _code = AppSession.referralCode;
  static const _message =
      'Join me on TripQuickly for holiday packages, hotels and homestays. '
      'Sign up with my code $_code and we both get '
      '${AppSession.referralCoins} TQ Coins.';

  static const _steps = [
    CoinTip(
      icon: Icons.share_outlined,
      title: '1. Share your code',
      text: 'Send it to friends and family.',
    ),
    CoinTip(
      icon: Icons.person_add_alt_rounded,
      title: '2. Your friend joins',
      text: 'They enter your code when they sign up.',
    ),
    CoinTip(
      icon: Icons.monetization_on_outlined,
      title: '3. You both get TQ Coins',
      text:
          '${AppSession.referralCoins} coins each, for your next package or '
          'stay.',
    ),
  ];

  @override
  Widget build(BuildContext context) => SessionBuilder(
    builder: (context, session) {
      final joined = [
        for (final entry in session.coinHistory)
          if (entry.reason == CoinReason.referral) entry,
      ];
      final earned = joined.fold(0, (sum, entry) => sum + entry.coins);
      return AppPage(
        title: 'Refer a Friend',
        bottom: GradientButton(
          label: 'Share on WhatsApp',
          onPressed: () => ContactLauncher.shareOnWhatsApp(context, _message),
        ),
        children: [
          CoinTotals(
            hero: CoinHero(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Your referral code (sample)'),
                  Row(
                    children: [
                      const Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _code,
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Copy code',
                        color: AppColors.navy,
                        onPressed: () => ContactLauncher.copy(context, _code),
                        icon: const Icon(Icons.copy_rounded),
                      ),
                    ],
                  ),
                  const Text(
                    'You both get ${AppSession.referralCoins} TQ Coins',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
            totals: [
              CoinTotal('Friends Joined', '${joined.length}'),
              CoinTotal(
                'Coins Earned',
                earned > 0 ? '+${earned.grouped}' : '0',
                color: AppColors.success,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const CoinRate(),
          const SizedBox(height: 12),
          const Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                CardHeading(
                  'How it works',
                  icon: Icons.card_giftcard_rounded,
                  note: 'Coins are added to your wallet automatically.',
                ),
                ..._steps,
              ],
            ),
          ),
          const SizedBox(height: 12),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CardHeading(
                  'Referral History',
                  icon: Icons.history_rounded,
                ),
                const SizedBox(height: 6),
                if (joined.isEmpty)
                  const EmptyState(
                    icon: Icons.group_add_outlined,
                    title: 'No friends yet',
                    message: 'Friends who join with your code show here.',
                  )
                else
                  CoinLines(joined),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Referral coins are given once per new user. TripQuickly may '
            'change or end the referral offer at any time.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 13,
            ),
          ),
        ],
      );
    },
  );
}
