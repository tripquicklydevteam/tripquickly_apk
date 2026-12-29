import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/widgets/app_lottie.dart';
import 'package:tripquickly/shared/widgets/logo_orbit.dart';
import 'package:tripquickly/shared/widgets/travel_backdrop.dart';

/// Shared frame of the sign-in screens: a blue header with the logo, a headline
/// and an animation, and a rounded sheet holding the form.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.headline,
    required this.highlight,
    required this.animation,
    required this.title,
    required this.subtitle,
    required this.children,
    this.headerAction,
  });

  /// Large text in the header.
  final String headline;

  /// The part of [headline] in the lighter blue.
  final String highlight;

  /// One of the `LottieAssets`.
  final String animation;

  final String title;
  final Widget subtitle;
  final List<Widget> children;

  /// Shown in the top right corner.
  final AuthHeaderAction? headerAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    const sheetShape = BorderRadius.vertical(top: Radius.circular(30));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppGradients.hero),
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                children: [
                  _Header(
                    headline: headline,
                    highlight: highlight,
                    animation: animation,
                    action: headerAction,
                  ),
                  Stack(
                    children: [
                      // The edge of a second card behind the sheet.
                      Positioned(
                        top: 0,
                        left: 18,
                        right: 18,
                        height: 60,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.3),
                            borderRadius: sheetShape,
                          ),
                        ),
                      ),
                      // At least fills the screen, and grows with the form.
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(top: _Header.cardEdge),
                        constraints: BoxConstraints(
                          minHeight: math.max(
                            0,
                            constraints.maxHeight -
                                _Header.height -
                                _Header.cardEdge -
                                MediaQuery.paddingOf(context).top,
                          ),
                        ),
                        child: Material(
                          color: colors.surface,
                          borderRadius: sheetShape,
                          child: SafeArea(
                            top: false,
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 480,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    26,
                                    24,
                                    24,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        title,
                                        textAlign: TextAlign.center,
                                        style: theme.textTheme.headlineMedium
                                            ?.copyWith(
                                              color: colors.onPrimaryContainer,
                                              fontWeight: FontWeight.w900,
                                            ),
                                      ),
                                      const SizedBox(height: 6),
                                      DefaultTextStyle.merge(
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: colors.onSurfaceVariant,
                                          fontSize: 15,
                                          height: 1.5,
                                        ),
                                        child: subtitle,
                                      ),
                                      const SizedBox(height: 22),
                                      ...children,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Don't have an account? [Create Account]" in the header.
class AuthHeaderAction extends StatelessWidget {
  const AuthHeaderAction({
    super.key,
    required this.question,
    required this.action,
    required this.onPressed,
  });

  final String question;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          question,
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
        const SizedBox(width: 10),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            minimumSize: const Size(0, 38),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            shape: StadiumBorder(
              side: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
            ),
            textStyle: const TextStyle(
              fontFamily: 'Lato',
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
          child: Text(action),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.headline,
    required this.highlight,
    required this.animation,
    this.action,
  });

  final String headline;
  final String highlight;
  final String animation;
  final Widget? action;

  static const _barHeight = 50.0;
  static const _bodyHeight = 188.0;
  static const height = _barHeight + _bodyHeight;

  /// How much of the second card shows above the sheet.
  static const cardEdge = 12.0;

  static const _maxWidth = 520.0;
  static const _logoSize = 60.0;

  /// Centre of the logo in the body, leaving room for the plane's path.
  static const _logoCenter = Offset(72, 42);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: TravelScenery(hasPlane: false)),
        SafeArea(
          bottom: false,
          // The scenery behind runs from edge to edge.
          left: false,
          right: false,
          child: Column(
            children: [
              SizedBox(
                height: _barHeight,
                child: Row(
                  children: [
                    if (Navigator.of(context).canPop())
                      const BackButton(color: Colors.white),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(8, 4, 14, 0),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: action,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: _bodyHeight,
                width: _maxWidth,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final artSize = math.min(
                      _bodyHeight,
                      constraints.maxWidth * 0.48,
                    );
                    return Stack(
                      // The plane flies a little outside.
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          right: 8,
                          bottom: -artSize * 0.05,
                          child: AppLottie(
                            animation,
                            size: artSize,
                            animate: !MediaQuery.disableAnimationsOf(context),
                            stillAt: 0.6,
                          ),
                        ),
                        Positioned(
                          left: _logoCenter.dx - _logoSize / 2,
                          top: _logoCenter.dy - _logoSize / 2,
                          child: const FlyingLogo(size: _logoSize),
                        ),
                        Positioned(
                          left: 22,
                          top: _logoCenter.dy + _logoSize / 2 + 20,
                          bottom: 6,
                          width: constraints.maxWidth - artSize - 30,
                          child: _Headline(headline, highlight),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline(this.text, this.highlight);

  final String text;
  final String highlight;

  @override
  Widget build(BuildContext context) {
    final start = text.indexOf(highlight);
    assert(start >= 0, '"$highlight" is not in "$text"');
    return LayoutBuilder(
      // Shrinks large text rather than running into the form.
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: SizedBox(
          width: constraints.maxWidth,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: text.substring(0, start)),
                TextSpan(
                  text: highlight,
                  style: const TextStyle(color: AppColors.cyan),
                ),
                TextSpan(text: text.substring(start + highlight.length)),
              ],
            ),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
