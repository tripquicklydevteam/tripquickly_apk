import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/account.dart';
import 'package:tripquickly/shared/widgets/profile_avatar.dart';

/// The profile photo in a ring, with the TQ Coins on a badge at its foot.
class CoinAvatar extends StatelessWidget {
  const CoinAvatar(this.profile, {super.key, required this.coins});

  static const _width = 48.0;

  final UserProfile profile;
  final int coins;

  /// "850", "1,250" or "12K".
  static String short(int coins) =>
      coins < 10000 ? coins.grouped : '${(coins ~/ 1000).grouped}K';

  @override
  Widget build(BuildContext context) => SizedBox(
    width: _width,
    height: _width,
    child: Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(
            color: AppColors.cyan,
            shape: BoxShape.circle,
          ),
          child: ProfileAvatar(profile, radius: 17),
        ),
        Positioned(
          bottom: -6,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _width),
            child: FittedBox(fit: BoxFit.scaleDown, child: _badge()),
          ),
        ),
      ],
    ),
  );

  Widget _badge() => Container(
    padding: const EdgeInsets.fromLTRB(3, 1, 6, 1),
    decoration: ShapeDecoration(
      color: AppColors.cyan,
      shape: StadiumBorder(
        side: BorderSide(
          color: AppColors.navy,
          width: 1.5,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
    ),
    child: Row(
      spacing: 2,
      children: [
        const Icon(Icons.toll_rounded, size: 14, color: AppColors.navy),
        Text(
          short(coins),
          semanticsLabel: '${coins.grouped} TQ Coins',
          textScaler: TextScaler.noScaling,
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 12,
            height: 1.25,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );
}
