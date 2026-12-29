import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/constants/lottie_assets.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/core/utils/contact_launcher.dart';
import 'package:tripquickly/features/home/widgets/best_deals.dart';
import 'package:tripquickly/features/home/widgets/stay_sections.dart';
import 'package:tripquickly/features/offers/screens/offers_screen.dart';
import 'package:tripquickly/features/offers/screens/refer_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/services/catalog.dart';
import 'package:tripquickly/shared/widgets/app_lottie.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';

/// One slide of the [OfferZone].
class Offer {
  const Offer({
    required this.label,
    required this.headline,
    required this.details,
    required this.action,
    required this.onOpen,
    this.code,
    this.photo,
    this.lottie,
    this.gradient = AppGradients.hero,
    this.color = Colors.white,
  });

  final String label;
  final String headline;
  final String details;

  /// The words on the button.
  final String action;
  final void Function(BuildContext context) onOpen;

  /// A coupon code, which the button copies.
  final String? code;

  /// Either a photo or an animation is shown on the right.
  final String? photo;
  final String? lottie;

  final Gradient gradient;

  /// Of the text.
  final Color color;
}

/// The app's offers as large slides that move on by themselves or with a
/// finger, round and round.
class OfferZone extends StatefulWidget {
  const OfferZone(this.offers, {super.key});

  final List<Offer> offers;

  /// For the packages on Home.
  static List<Offer> offersOf(PackageType type) => _offers[type]!;

  /// For the hotels or homestays on Home.
  static List<Offer> stayOffersOf(ListingKind kind) => _stayOffers[kind]!;

  /// One from everything, for the Explore page.
  static final everyOffer = _build([
    for (final (label, deals) in <(String, List<Listing>)>[
      (
        'Package deal',
        [for (final type in PackageType.values) ...BestDeals.packagesOf(type)],
      ),
      ('Hotel deal', [...StayDeals.staysOf(ListingKind.hotel)]),
      ('Homestay deal', [...StayDeals.staysOf(ListingKind.homestay)]),
    ])
      _deal(
        label,
        deals.reduce((a, b) => b.discountPercent > a.discountPercent ? b : a),
      ),
  ]);

  static final _offers = {
    for (final type in PackageType.values)
      type: _build([
        _deal('${type.label} deal', BestDeals.packagesOf(type).first),
        _deal(
          'Stay deal',
          Catalog.stays.reduce(
            (a, b) => b.discountPercent > a.discountPercent ? b : a,
          ),
        ),
      ]),
  };

  static final _stayOffers = {
    for (final (kind, label) in const [
      (ListingKind.hotel, 'Hotel deal'),
      (ListingKind.homestay, 'Homestay deal'),
    ])
      kind: _build([
        for (final stay in StayDeals.staysOf(kind).take(2)) _deal(label, stay),
      ]),
  };

  /// The coupons and [deals] in turn, then the reward for a friend.
  static List<Offer> _build(List<Offer> deals) =>
      _mix([
        for (final (index, coupon) in Catalog.coupons.indexed)
          Offer(
            label: 'Sample coupon',
            headline: '${coupon.amount.rupees} OFF',
            details: 'On bookings above ${coupon.minimum.rupees}',
            action: coupon.code,
            code: coupon.code,
            lottie: index.isEven
                ? LottieAssets.tripPackage
                : LottieAssets.tripMap,
            onOpen: (context) => context.open<void>(const OffersScreen()),
          ),
      ], deals)..add(
        Offer(
          label: 'Refer a friend',
          headline: '${AppSession.referralCoins} TQ Coins',
          details: 'For you and your friend when they join',
          action: 'Invite now',
          lottie: LottieAssets.tripEnjoy,
          gradient: AppGradients.highlight,
          color: AppColors.navy,
          onOpen: (context) => context.open<void>(const ReferScreen()),
        ),
      );

  static Offer _deal(String label, Listing listing) => Offer(
    label: label,
    headline: '${listing.discountPercent}% OFF',
    details: '${listing.title}\nNow ${listing.price.rupees}',
    action: 'View deal',
    photo: listing.image,
    gradient: AppGradients.button,
    onOpen: (context) => openListing(context, listing),
  );

  /// Takes from both lists in turn.
  static List<Offer> _mix(List<Offer> a, List<Offer> b) => [
    for (var i = 0; i < math.max(a.length, b.length); i++) ...[
      if (i < a.length) a[i],
      if (i < b.length) b[i],
    ],
  ];

  @override
  State<OfferZone> createState() => _OfferZoneState();
}

class _OfferZoneState extends State<OfferZone> with TickerProviderStateMixin {
  /// Fills the mark below the open slide, then moves on. Like all animations
  /// it waits while the page is hidden.
  late final _wait =
      AnimationController(vsync: this, duration: const Duration(seconds: 5))
        ..addStatusListener((status) {
          if (status.isCompleted) _slideOn();
        });

  /// Moves the shapes and the shine on the slides.
  late final _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  /// Far from the start, so that there are slides on both sides.
  late final _offers = widget.offers;
  late int _page = _offers.length * 1000;
  PageController? _pages;
  bool _isStill = false;
  bool _slidesAlone = true;
  bool _isTouched = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isStill = MediaQuery.disableAnimationsOf(context);
    _slidesAlone = !_isStill && !MediaQuery.accessibleNavigationOf(context);
    if (_isStill) {
      _drift
        ..stop()
        ..value = 0;
    } else if (!_drift.isAnimating) {
      _drift.repeat();
    }

    // The next slides peek in at the sides. Wide screens show more of them.
    final fraction = math.min(0.9, 600 / MediaQuery.sizeOf(context).width);
    final old = _pages;
    if (old?.viewportFraction != fraction) {
      _pages = PageController(initialPage: _page, viewportFraction: fraction);
      if (old != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
      }
    }
    _startWaiting();
  }

  @override
  void dispose() {
    _wait.dispose();
    _drift.dispose();
    _pages?.dispose();
    super.dispose();
  }

  void _startWaiting() {
    _wait.value = 0;
    if (_slidesAlone && !_isTouched) _wait.forward();
  }

  void _slideOn() => _pages!.nextPage(
    duration: const Duration(milliseconds: 800),
    curve: Curves.easeInOutCubic,
  );

  void _touch({required bool isTouched}) {
    _isTouched = isTouched;
    if (isTouched) {
      _wait.stop();
    } else {
      _startWaiting();
    }
  }

  bool _onScroll(ScrollNotification scroll) {
    if (scroll is ScrollStartNotification) {
      _wait.stop();
    } else if (scroll is ScrollEndNotification) {
      _startWaiting();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.3)
        .scale(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 752),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SectionTitle(
                'Offer Zone',
                action: 'View all',
                onAction: () => context.open<void>(const OffersScreen()),
              ),
            ),
          ),
        ),
        SizedBox(
          // Room for the shadow, and for larger text.
          height: (72 + 116 * textScale).roundToDouble(),
          child: Listener(
            onPointerDown: (_) => _touch(isTouched: true),
            onPointerUp: (_) => _touch(isTouched: false),
            onPointerCancel: (_) => _touch(isTouched: false),
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: PageView.builder(
                key: ValueKey(_pages!.viewportFraction),
                controller: _pages,
                onPageChanged: (page) => setState(() => _page = page),
                itemBuilder: (context, index) => _slide(index),
              ),
            ),
          ),
        ),
        _marks(_offers.length),
        const SizedBox(height: 22),
      ],
    );
  }

  Widget _slide(int index) => AnimatedBuilder(
    animation: _pages!,
    builder: (context, _) {
      final pages = _pages!;
      final page = pages.hasClients && pages.position.haveDimensions
          ? pages.page!
          : _page.toDouble();
      // 0 when open, -1 on the left and 1 on the right.
      final side = _isStill ? 0.0 : (index - page).clamp(-1.0, 1.0);
      return Transform.scale(
        scale: 1 - 0.07 * side.abs(),
        child: OfferSlide(
          _offers[index % _offers.length],
          side: side,
          drift: _drift,
        ),
      );
    },
  );

  /// One mark for each slide. The open one is longer and fills up until the
  /// next slide comes.
  Widget _marks(int count) {
    final colors = Theme.of(context).colorScheme;
    final empty = colors.primary.withValues(alpha: 0.25);
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: Duration(milliseconds: _isStill ? 0 : 300),
              curve: Curves.easeOutCubic,
              width: i == _page % count ? 30 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              alignment: Alignment.centerLeft,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: empty,
                borderRadius: BorderRadius.circular(4),
              ),
              child: i != _page % count
                  ? null
                  : AnimatedBuilder(
                      animation: _wait,
                      builder: (context, _) => FractionallySizedBox(
                        widthFactor: _slidesAlone ? _wait.value : 1,
                        heightFactor: 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}

class OfferSlide extends StatelessWidget {
  const OfferSlide(
    this.offer, {
    super.key,
    required this.side,
    required this.drift,
  });

  final Offer offer;

  /// From -1 on the left, through 0 when open, to 1 on the right.
  final double side;

  /// Runs from 0 to 1 again and again.
  final Animation<double> drift;

  static const _radius = BorderRadius.all(Radius.circular(24));

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 2, 6, 18),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: _radius,
        boxShadow: [
          BoxShadow(
            color: Color(0x40021F40),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        borderRadius: _radius,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(gradient: offer.gradient),
          child: InkWell(
            onTap: () => offer.onOpen(context),
            child: CustomPaint(
              painter: _ShapesPainter(drift),
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: LayoutBuilder(
                  builder: (context, constraints) => Row(
                    children: [
                      Expanded(
                        // The words come in a little after the slide.
                        child: Opacity(
                          opacity: (1 - 1.4 * side.abs()).clamp(0, 1),
                          child: Transform.translate(
                            offset: Offset(side * 50, 0),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(18, 12, 6, 12),
                              child: _words(context),
                            ),
                          ),
                        ),
                      ),
                      Transform.translate(
                        offset: Offset(side * 70, 0),
                        child: Transform.rotate(
                          angle: side * 0.35,
                          child: _picture(
                            context,
                            math.min(
                              constraints.maxWidth * 0.38,
                              constraints.maxHeight - 24,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _words(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        offer.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: offer.color,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          offer.headline,
          style: TextStyle(
            color: offer.color,
            fontSize: 30,
            height: 1.25,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      Text(
        offer.details,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: offer.color, fontSize: 13, height: 1.3),
      ),
      const SizedBox(height: 9),
      _button(context),
    ],
  );

  Widget _button(BuildContext context) {
    final code = offer.code;
    final isOnLight = offer.color != Colors.white;
    final color = isOnLight ? Colors.white : AppColors.navy;
    return Semantics(
      button: true,
      label: code == null ? null : 'Copy $code',
      excludeSemantics: code != null,
      child: Material(
        color: isOnLight ? AppColors.navy : Colors.white,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => code == null
              ? offer.onOpen(context)
              : ContactLauncher.copy(context, code),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    offer.action,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  code == null
                      ? Icons.arrow_forward_rounded
                      : Icons.copy_rounded,
                  size: 16,
                  color: color,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _picture(BuildContext context, double size) {
    final photo = offer.photo;
    return AnimatedBuilder(
      animation: drift,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, math.sin(drift.value * 2 * math.pi) * 4),
        child: child,
      ),
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(photo == null ? 6 : 4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: photo == null ? 0.92 : 1),
        ),
        child: photo == null
            ? AppLottie(
                offer.lottie!,
                animate: !MediaQuery.disableAnimationsOf(context),
                stillAt: 0.5,
              )
            : ClipOval(
                child: Photo(
                  photo,
                  // Enough for wide photos, which are cut to fit.
                  cacheHeight: (size * MediaQuery.devicePixelRatioOf(context))
                      .round(),
                ),
              ),
      ),
    );
  }
}

/// Soft circles that float behind the words, and a shine that passes over.
class _ShapesPainter extends CustomPainter {
  _ShapesPainter(this.drift) : super(repaint: drift);

  final Animation<double> drift;

  @override
  void paint(Canvas canvas, Size size) {
    final turn = drift.value * 2 * math.pi;
    final soft = Paint()..color = const Color(0x1AFFFFFF);
    for (final (x, y, radius, start) in [
      (0.04, 0.95, 0.42, 0.0),
      (0.52, 0.02, 0.26, 2.0),
      (0.96, 0.85, 0.55, 4.0),
    ]) {
      canvas.drawCircle(
        Offset(
          size.width * x + math.cos(turn + start) * 8,
          size.height * y + math.sin(turn + start) * 8,
        ),
        size.height * radius,
        soft,
      );
    }

    // Passes in the first third of the time, then stays away.
    final way = drift.value * 3;
    if (way <= 0 || way >= 1) return;
    const width = 70.0;
    final reach = size.width + size.height + 2 * width;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(way * reach - size.height - width, 0)
      ..skew(0.4, 0);
    const band = Rect.fromLTWH(0, 0, width, 1);
    canvas
      ..drawRect(
        Rect.fromLTWH(0, 0, width, size.height),
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0x00FFFFFF), Color(0x38FFFFFF), Color(0x00FFFFFF)],
          ).createShader(band),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_ShapesPainter old) => old.drift != drift;
}
