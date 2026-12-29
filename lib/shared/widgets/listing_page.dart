import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/core/utils/contact_launcher.dart';
import 'package:tripquickly/features/bookings/data/booking_draft.dart';
import 'package:tripquickly/features/bookings/screens/trip_details_screen.dart';
import 'package:tripquickly/features/bookings/widgets/trip_fields.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/gradient_button.dart';
import 'package:tripquickly/shared/widgets/listing_photo_header.dart';
import 'package:tripquickly/shared/widgets/listing_summary.dart';
import 'package:tripquickly/shared/widgets/section_tint.dart';

/// A part of a [ListingPage] with a tab. [key] goes on the widget it leads to.
class PageTab {
  PageTab(this.label);

  final String label;
  final GlobalKey key = GlobalKey();
}

/// The page of a hotel, homestay or package: photos, then [children], with the
/// dates at the top and the total at the bottom staying in place.
class ListingPage extends StatefulWidget {
  const ListingPage({
    super.key,
    required this.listing,
    required this.draft,
    required this.onChanged,
    required this.shareText,
    required this.tabs,
    required this.children,
  });

  final Listing listing;

  /// Dates, guests and the rest, filled in here and on the next steps.
  final BookingDraft draft;

  /// Called when [draft] was changed.
  final VoidCallback onChanged;
  final String shareText;

  /// In the order of the page.
  final List<PageTab> tabs;
  final List<Widget> children;

  @override
  State<ListingPage> createState() => ListingPageState();
}

class ListingPageState extends State<ListingPage> {
  static const _side = 16.0;

  BookingDraft get _draft => widget.draft;

  /// Whether the photo is out of view, so that the top bar needs a colour.
  bool _isPastPhoto = false;

  final _scroll = ScrollController();
  late PageTab _tab = widget.tabs.first;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// The height of the bar at the top once it has tabs.
  double get _barHeight =>
      MediaQuery.paddingOf(context).top + 64 + _TabStrip.height;

  double? _topOf(PageTab tab) =>
      switch (tab.key.currentContext?.findRenderObject()) {
        final RenderBox box => box.localToGlobal(Offset.zero).dy,
        _ => null,
      };

  /// Scrolls to a part of the page.
  void goTo(PageTab tab) {
    final top = _topOf(tab);
    if (top == null) return;
    final target = (_scroll.offset + top - _barHeight - 10).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(
        target,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  /// Asks for the dates and guests.
  Future<void> changeTrip() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(_side, 0, _side, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TripFields(draft: _draft, onChanged: widget.onChanged),
              const SizedBox(height: 20),
              GradientButton(
                label: 'Done',
                onPressed: () => Navigator.of(sheet).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Goes on to the next step.
  Future<void> book() async {
    await context.open<void>(TripDetailsScreen(draft: _draft));
    // The dates and guests may have changed there.
    if (mounted) widget.onChanged();
  }

  bool _onScroll(ScrollNotification notification, double photoHeight) {
    if (notification.metrics.axis != Axis.vertical) return false;
    final isPast = notification.metrics.pixels > photoHeight - 130;
    // The last part that has reached the bar.
    var tab = _tab;
    if (isPast) {
      tab = widget.tabs.first;
      for (final next in widget.tabs) {
        final top = _topOf(next);
        if (top != null && top < _barHeight + 40) tab = next;
      }
      // The last part may be too short to reach the bar.
      if (notification.metrics.extentAfter < 1) {
        tab = widget.tabs.lastWhere((next) => _topOf(next) != null);
      }
    }
    if (isPast != _isPastPhoto || tab != _tab) {
      setState(() {
        _isPastPhoto = isPast;
        _tab = tab;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final page = isDark ? AppColors.night : Colors.white;
    final photoHeight = (MediaQuery.sizeOf(context).height * 0.44).clamp(
      280.0,
      480.0,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: page,
        bottomNavigationBar: _bookBar(context),
        body: Stack(
          children: [
            NotificationListener<ScrollNotification>(
              onNotification: (notification) =>
                  _onScroll(notification, photoHeight),
              child: SingleChildScrollView(
                controller: _scroll,
                child: Column(
                  children: [
                    ListingPhotoHeader(widget.listing, height: photoHeight),
                    SafeArea(
                      top: false,
                      bottom: false,
                      child: Center(
                        heightFactor: 1,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 752),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              _side,
                              14,
                              _side,
                              24,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 12,
                              children: tintCards(context, widget.children),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(top: 0, left: 0, right: 0, child: _topBar(context)),
          ],
        ),
      ),
    );
  }

  /// Stays in place while the page scrolls below it.
  Widget _topBar(BuildContext context) {
    final duration = Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 200,
    );
    return AnimatedContainer(
      duration: duration,
      color: AppColors.navy.withValues(alpha: _isPastPhoto ? 1 : 0),
      child: SafeArea(
        bottom: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 752),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(_side, 8, _side, 8),
                  child: Row(
                    spacing: 8,
                    children: [
                      _GlassButton(
                        label: 'Back',
                        icon: Icons.arrow_back_rounded,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      Expanded(
                        child: Center(
                          child: _TripPill(_draft, onTap: changeTrip),
                        ),
                      ),
                      _GlassButton(
                        label: 'Share on WhatsApp',
                        icon: Icons.ios_share_rounded,
                        onPressed: () => ContactLauncher.shareOnWhatsApp(
                          context,
                          widget.shareText,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_isPastPhoto)
                  _TabStrip(tabs: widget.tabs, selected: _tab, onTap: goTo),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bookBar(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    // Coins are only used on the last step.
    final total = _draft.price(balance: 0).total;
    final extras = _draft.extras.length;
    final faint = TextStyle(color: colors.onSurfaceVariant, fontSize: 13);
    return Material(
      color: theme.brightness == Brightness.dark
          ? AppColors.nightRaised
          : Colors.white,
      elevation: 12,
      shadowColor: const Color(0x66021F40),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outlineVariant),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 752),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, _side, 14),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    flex: 4,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _draft.isPackage
                              ? 'Total (${plural(_draft.people, 'person', 'people')})'
                              : 'Total (${plural(_draft.nights, 'night')})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: faint,
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            total.rupees,
                            style: TextStyle(
                              color: colors.onPrimaryContainer,
                              fontSize: 23,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        Text(
                          extras == 0
                              ? 'with taxes'
                              : 'with ${plural(extras, 'extra')}, taxes',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: faint,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: SolidButton(
                      label: 'Confirm Booking',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: book,
                    ),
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

/// The dates and guests. Tap to change them.
class _TripPill extends StatelessWidget {
  const _TripPill(this.draft, {required this.onTap});

  final BookingDraft draft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final start = draft.start;
    return Material(
      color: theme.brightness == Brightness.dark
          ? AppColors.nightRaised
          : Colors.white,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              [
                if (start == null)
                  'Add dates'
                else ...[
                  dateRange(start, draft.end),
                  plural(draft.nights, 'night'),
                ],
                plural(draft.people, 'guest'),
              ].join('  •  '),
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A round see-through button that can be read on any photo.
class _GlassButton extends StatelessWidget {
  const _GlassButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    style: IconButton.styleFrom(
      backgroundColor: const Color(0x8C021F40),
      foregroundColor: Colors.white,
      fixedSize: const Size.square(48),
    ),
    onPressed: onPressed,
    icon: Icon(icon, size: 22),
  );
}

/// Jumps to a part of the page. Follows the page as it scrolls.
class _TabStrip extends StatefulWidget {
  const _TabStrip({
    required this.tabs,
    required this.selected,
    required this.onTap,
  });

  static const height = 48.0;

  final List<PageTab> tabs;
  final PageTab selected;
  final ValueChanged<PageTab> onTap;

  @override
  State<_TabStrip> createState() => _TabStripState();
}

class _TabStripState extends State<_TabStrip> {
  late final _keys = {for (final tab in widget.tabs) tab: GlobalKey()};

  @override
  void didUpdateWidget(_TabStrip old) {
    super.didUpdateWidget(old);
    if (old.selected == widget.selected) return;
    final still = MediaQuery.disableAnimationsOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tab = _keys[widget.selected]!.currentContext;
      if (tab == null) return;
      Scrollable.ensureVisible(
        tab,
        alignment: 0.5,
        duration: Duration(milliseconds: still ? 0 : 200),
      );
    });
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _TabStrip.height,
    child: Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            for (final tab in widget.tabs)
              Semantics(
                key: _keys[tab],
                button: true,
                selected: tab == widget.selected,
                child: InkWell(
                  onTap: () => widget.onTap(tab),
                  child: Container(
                    height: _TabStrip.height,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 13),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: tab == widget.selected
                              ? AppColors.cyan
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                    ),
                    child: Text(
                      tab.label,
                      style: TextStyle(
                        color: tab == widget.selected
                            ? Colors.white
                            : const Color(0xCCFFFFFF),
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// A card with its title inside, on the next shade of [tintCards].
class DetailSection extends StatelessWidget {
  const DetailSection({
    super.key,
    this.title,
    this.count,
    this.action,
    this.onAction,
    this.isFlush = false,
    this.bottom = 16,
    required this.child,
  });

  final String? title;

  /// Shown faintly after the title.
  final int? count;
  final String? action;
  final VoidCallback? onAction;

  /// For rows that reach the sides of the card.
  final bool isFlush;

  /// The space below [child], less when it ends in a button.
  final double bottom;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: EdgeInsets.only(
          top: action == null ? 16 : 6,
          bottom: isFlush ? 4 : bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title case final title?)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  0,
                  action == null ? 16 : 6,
                  action == null ? 8 : 0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text.rich(
                          TextSpan(
                            text: title,
                            children: [
                              if (count case final count?)
                                TextSpan(
                                  text: ' (${count.grouped})',
                                  style: TextStyle(
                                    color: colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                            ],
                          ),
                          style: TextStyle(
                            color: colors.onPrimaryContainer,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    if (action case final action?)
                      TextButton(onPressed: onAction, child: Text(action)),
                  ],
                ),
              ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: isFlush ? 0 : 16),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}
