import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/widgets/section_tint.dart';
import 'package:tripquickly/shared/widgets/travel_backdrop.dart';

/// The standard page: a gradient app bar, content that stays readable on
/// tablets, and an optional bar of actions fixed to the bottom.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.children,
    this.bands = const [],
    this.actions,
    this.bottom,
    this.showBack = true,
  });

  final String title;
  final List<Widget> children;

  /// Sections below [children], coloured from edge to edge.
  final List<Widget> bands;
  final List<Widget>? actions;
  final Widget? bottom;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: title,
        actions: actions,
        showBack: showBack,
      ),
      body: PageBody(bands: bands, children: children),
      bottomNavigationBar: bottom == null ? null : BottomPanel(child: bottom!),
    );
  }
}

class GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GradientAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showBack = true,
  });

  final String title;
  final List<Widget>? actions;
  final bool showBack;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: actions,
      automaticallyImplyLeading: showBack,
      backgroundColor: AppColors.navy,
      surfaceTintColor: Colors.transparent,
      foregroundColor: Colors.white,
      titleTextStyle: const TextStyle(
        fontFamily: 'Lato',
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w900,
      ),
      systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      flexibleSpace: const TravelBackdrop(child: SizedBox.expand()),
    );
  }
}

class PageBody extends StatelessWidget {
  const PageBody({
    super.key,
    required this.children,
    this.bands = const [],
    this.controller,
  });

  static const _maxWidth = 720.0;

  final List<Widget> children;
  final List<Widget> bands;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      // Added inside the scroll view, so the page runs behind what is there.
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = constraints.maxWidth > _maxWidth + 32
              ? (constraints.maxWidth - _maxWidth) / 2
              : 16.0;
          return SingleChildScrollView(
            controller: controller,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(
              bottom:
                  (bands.isEmpty ? 24 : 0) +
                  MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (children.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.fromLTRB(side, 16, side, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: tintCards(context, children),
                    ),
                  ),
                if (bands.isNotEmpty)
                  Bands(
                    padding: EdgeInsets.fromLTRB(side, 0, side, 22),
                    children: bands,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class BottomPanel extends StatelessWidget {
  const BottomPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.cardTheme.color,
      elevation: 12,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// A price on the left and the next step on the right.
class PriceBar extends StatelessWidget {
  const PriceBar({
    super.key,
    required this.price,
    required this.note,
    required this.action,
  });

  final String price;
  final String note;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                price,
                style: TextStyle(
                  color: colors.onPrimaryContainer,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                note,
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Flexible(child: action),
      ],
    );
  }
}
