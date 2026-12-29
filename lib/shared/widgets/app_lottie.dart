import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

/// Plays a looping Lottie animation from [LottieAssets].
class AppLottie extends StatelessWidget {
  const AppLottie(
    this.asset, {
    super.key,
    this.size,
    this.animate = true,
    this.stillAt = 0,
  });

  final String asset;

  /// Width and height. Fits the available space when null.
  final double? size;

  final bool animate;

  /// The point shown when not animating, from 0 to 1.
  final double stillAt;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Lottie.asset(
        asset,
        width: size,
        height: size,
        controller: animate ? null : AlwaysStoppedAnimation(stillAt),
      ),
    );
  }
}
