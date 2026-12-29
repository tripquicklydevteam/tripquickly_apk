import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/account.dart';
import 'package:tripquickly/shared/widgets/section_tint.dart';
import 'package:tripquickly/shared/widgets/soft_pill.dart';

/// The mark of a TQ Coin.
class TqCoin extends StatelessWidget {
  const TqCoin({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.08),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.navy, width: size * 0.05),
        ),
        child: Center(
          child: Text(
            'TQ',
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              color: AppColors.navy,
              fontSize: size * 0.36,
              height: 1.1,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ),
    ),
  );
}

/// The large card at the top of the coin pages, with navy text on it.
class CoinHero extends StatelessWidget {
  const CoinHero({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      gradient: AppGradients.highlight,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Stack(
      children: [
        Positioned(
          right: -40,
          top: -50,
          child: Container(
            width: 170,
            height: 170,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.22),
            ),
          ),
        ),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 128),
          padding: const EdgeInsets.all(18),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: AppColors.navy, fontSize: 14),
            child: child,
          ),
        ),
      ],
    ),
  );
}

/// [hero] with two totals: below it, or next to it on tablets.
class CoinTotals extends StatelessWidget {
  const CoinTotals({super.key, required this.hero, required this.totals});

  final Widget hero;
  final List<Widget> totals;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final tiles = [for (final tile in totals) Expanded(flex: 3, child: tile)];
      if (constraints.maxWidth >= 600) {
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Expanded(flex: 5, child: hero),
              ...tiles,
            ],
          ),
        );
      }
      return Column(
        spacing: 12,
        children: [
          hero,
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: tiles,
            ),
          ),
        ],
      );
    },
  );
}

class CoinTotal extends StatelessWidget {
  const CoinTotal(this.label, this.value, {super.key, this.color});

  final String label;
  final String value;

  /// Null for the colour of headings.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13.5),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  color: switch (color) {
                    final color? => SoftPill.textOn(context, color),
                    null => colors.onPrimaryContainer,
                  },
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What a coin is worth.
class CoinRate extends StatelessWidget {
  const CoinRate({super.key});

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          const TqCoin(size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              const TextSpan(
                text: '1 TQ Coin = ₹1 ',
                style: TextStyle(fontWeight: FontWeight.w900),
                children: [
                  TextSpan(
                    text: 'on any package, hotel or homestay.',
                    style: TextStyle(fontWeight: FontWeight.w400),
                  ),
                ],
              ),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 14,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A way to earn or a step, on a lighter box inside a card.
class CoinTip extends StatelessWidget {
  const CoinTip({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    this.link,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String text;
  final String? link;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: theme.brightness == Brightness.dark
          ? AppColors.nightSoft
          : Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.dividerTheme.color!),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: onCardTint(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 22, color: colors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      text,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                    if (link case final link?) ...[
                      const SizedBox(height: 6),
                      Text(
                        '$link →',
                        style: TextStyle(
                          color: colors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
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

/// Lines of the coin history: green for coins that came in, red for used ones.
class CoinLines extends StatelessWidget {
  const CoinLines(this.entries, {super.key});

  final List<CoinEntry> entries;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Column(
      children: [
        for (final (index, entry) in entries.indexed) ...[
          if (index > 0) const Divider(height: 1),
          _line(context, entry, isWide: constraints.maxWidth >= 560),
        ],
      ],
    ),
  );

  Widget _line(BuildContext context, CoinEntry entry, {required bool isWide}) {
    final colors = Theme.of(context).colorScheme;
    final isCredit = entry.coins > 0;
    final color = SoftPill.textOn(
      context,
      isCredit ? AppColors.success : AppColors.error,
    );
    final small = TextStyle(
      color: colors.onSurfaceVariant,
      fontSize: 12.5,
      height: 1.4,
    );
    final date = Text(entry.date.withTime, style: small);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(
              isCredit
                  ? Icons.arrow_downward_rounded
                  : Icons.arrow_upward_rounded,
              size: 18,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(entry.details, style: small),
                if (!isWide) date,
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isCredit ? '+' : ''}${entry.coins.grouped}',
                style: TextStyle(
                  color: color,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (isWide) date,
            ],
          ),
        ],
      ),
    );
  }
}
