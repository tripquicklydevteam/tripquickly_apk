import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/bookings/data/booking_draft.dart';
import 'package:tripquickly/features/bookings/data/booking_rules.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/account.dart';
import 'package:tripquickly/shared/models/booking.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/catalog.dart';

/// Everything that belongs to the signed-in customer.
///
/// Kept in memory only, so it is lost when the app closes.
/// TODO(backend): load and save through the /customer/me endpoints.
class AppSession extends ChangeNotifier {
  AppSession() {
    _reset();
  }

  static const referralCoins = 200;

  /// Sample code. The real one comes from /customer/me/referral/get.
  static const referralCode = 'TQDEMO01';

  UserProfile _profile = const UserProfile();
  final List<Booking> _bookings = [];
  final List<Traveller> _travellers = [];
  final List<CoinEntry> _coins = [];
  final List<AppNotice> _notices = [];
  final List<Review> _reviews = [];
  final Set<String> _wishlist = {};

  /// The last opened comes last.
  final Set<String> _viewed = {};
  static const _maxViewed = 10;
  int _nextId = 1;

  UserProfile get profile => _profile;
  List<Booking> get bookings => List.unmodifiable(_bookings);
  List<Traveller> get travellers => List.unmodifiable(_travellers);
  List<CoinEntry> get coinHistory => List.unmodifiable(_coins);
  List<AppNotice> get notices => List.unmodifiable(_notices);
  List<Review> get reviews => List.unmodifiable(_reviews);
  List<Listing> get wishlist => [..._wishlist.map(Catalog.byId)];

  /// The packages and stays opened last, the newest first.
  List<Listing> get recentlyViewed => [
    for (final id in _viewed.toList().reversed) Catalog.byId(id),
  ];

  int get coinBalance => _coins.fold(0, (sum, entry) => sum + entry.coins);
  int get unreadCount => _notices.where((notice) => !notice.isRead).length;

  /// Starts a clean session for the customer who just signed in.
  void signIn({
    required String phone,
    String name = '',
    String email = '',
    String? referral,
  }) {
    _reset();
    final space = name.trim().indexOf(' ');
    _profile = UserProfile(
      firstName: space < 0 ? name.trim() : name.trim().substring(0, space),
      lastName: space < 0 ? '' : name.trim().substring(space + 1).trim(),
      phone: phone,
      email: email,
    );
    if (referral != null) {
      _addCoins(
        CoinReason.welcome,
        'Joined TripQuickly with a referral code',
        referralCoins,
      );
    }
    notifyListeners();
  }

  void signOut() {
    _reset();
    notifyListeners();
  }

  void _reset() {
    _profile = const UserProfile();
    _bookings.clear();
    _travellers.clear();
    _coins.clear();
    _notices.clear();
    _reviews.clear();
    _wishlist.clear();
    _viewed.clear();
    _bookings.addAll(_sampleTrips());
    _coins.addAll(_sampleCoins());
    _notify(
      NoticeKind.offer,
      'Welcome to TripQuickly',
      'Find holiday packages, hotels, homestays and villas in one place.',
    );
  }

  /// Examples of each kind, so that My Trips can be tried in the demo: a
  /// personal and a group package paid in parts, a hotel, a homestay, and a
  /// finished trip to review.
  /// TODO(backend): remove these once bookings are loaded.
  List<Booking> _sampleTrips() => [
    _sample(
      'TQP-SAMPLE-1',
      Catalog.byId('kashmir-paradise'),
      startsIn: 54,
      bookedAgo: 30,
      children: 1,
      paidParts: [(30, 'UPI'), (8, 'Debit Card')],
    ),
    _sample(
      'TQP-SAMPLE-2',
      Catalog.byId('sikkim'),
      startsIn: 95,
      bookedAgo: 12,
      paidParts: [(12, 'UPI')],
    ),
    _sample(
      'TQH-SAMPLE-1',
      Catalog.byId('mall-road-heritage'),
      startsIn: 16,
      bookedAgo: 24,
      paidInFull: 'UPI',
    ),
    _sample(
      'TQH-SAMPLE-2',
      Catalog.byId('homestay-curio'),
      startsIn: 40,
      bookedAgo: 6,
      paidInFull: 'Credit Card',
    ),
    _sample(
      'TQP-SAMPLE',
      Catalog.byId('goa-beach-holiday'),
      startsIn: -60,
      bookedAgo: 130,
      paidInFull: 'Net Banking',
      coins: referralCoins,
    ),
    _sample(
      'TQH-SAMPLE-3',
      Catalog.byId('kanchen-ridge'),
      startsIn: 25,
      bookedAgo: 50,
      paidInFull: 'UPI',
      isCancelled: true,
    ),
  ];

  /// Goes with [_sampleTrips]. The newest comes first.
  /// TODO(backend): remove these once the wallet is loaded.
  List<CoinEntry> _sampleCoins() {
    final used = bookingById('TQP-SAMPLE');
    final cancelled = bookingById('TQH-SAMPLE-3');
    CoinEntry entry(
      CoinReason reason,
      String details,
      int coins,
      int daysAgo,
    ) => CoinEntry(
      reason: reason,
      details: details,
      coins: coins,
      date: _sampleTime(daysAgo),
    );
    const joined = 'Your friend joined with your referral code';
    return [
      entry(CoinReason.referral, joined, referralCoins, 21),
      entry(CoinReason.refund, _aboutCoins(cancelled), cancelled.refund, 36),
      entry(CoinReason.used, _aboutCoins(used), -used.price.coins, 130),
      entry(CoinReason.referral, joined, referralCoins, 144),
    ];
  }

  static DateTime _sampleTime(int daysAgo) => DateTime.now().dateOnly
      .addDays(-daysAgo)
      .add(const Duration(hours: 14, minutes: 32));

  /// Two adults, and three nights for a stay. [paidParts] are quarters of the
  /// price, each with how many days ago it was paid.
  Booking _sample(
    String id,
    Listing listing, {
    required int startsIn,
    required int bookedAgo,
    int children = 0,
    List<(int, String)> paidParts = const [],
    String? paidInFull,
    int coins = 0,
    bool isCancelled = false,
  }) {
    final today = DateTime.now().dateOnly;
    final draft =
        BookingDraft(
            listing,
            room: listing is Stay ? listing.rooms.first : null,
          )
          ..start = today.addDays(startsIn)
          ..stayNights = 3
          ..children = children
          ..useCoins = coins > 0;
    final price = draft.price(balance: coins);
    return Booking(
      id: id,
      listing: listing,
      start: draft.start!,
      end: draft.end,
      bookedOn: _sampleTime(bookedAgo),
      adults: draft.adults,
      children: children,
      travellers: const [],
      price: price,
      payments: [
        for (final (daysAgo, method) in paidParts)
          Payment(
            amount: price.payable ~/ 4,
            on: _sampleTime(daysAgo),
            method: method,
          ),
        if (paidInFull != null)
          Payment(
            amount: price.payable,
            on: _sampleTime(bookedAgo),
            method: paidInFull,
          ),
      ],
      rooms: draft.isPackage ? 0 : draft.rooms,
      room: draft.room,
      isCancelled: isCancelled,
      refund: isCancelled ? price.payable : 0,
    );
  }

  bool isWished(Listing listing) => _wishlist.contains(listing.id);

  void toggleWish(Listing listing) {
    if (!_wishlist.remove(listing.id)) _wishlist.add(listing.id);
    notifyListeners();
  }

  void addViewed(Listing listing) {
    _viewed
      ..remove(listing.id)
      ..add(listing.id);
    if (_viewed.length > _maxViewed) _viewed.remove(_viewed.first);
    notifyListeners();
  }

  void saveProfile(UserProfile profile) {
    _profile = profile;
    notifyListeners();
  }

  String newId() => '${_nextId++}';

  /// Adds the traveller, or replaces the one with the same id.
  void saveTraveller(Traveller traveller) {
    final index = _travellers.indexWhere((t) => t.id == traveller.id);
    if (index < 0) {
      _travellers.add(traveller);
    } else {
      _travellers[index] = traveller;
    }
    notifyListeners();
  }

  void removeTraveller(Traveller traveller) {
    _travellers.removeWhere((t) => t.id == traveller.id);
    notifyListeners();
  }

  /// Saves a booking once its payment is through. [paid] is zero when paying
  /// at the office or hotel.
  Booking book(BookingDraft draft, {required int paid}) {
    final now = DateTime.now();
    final price = draft.price(balance: coinBalance);
    final prefix = draft.isPackage ? 'TQP' : 'TQH';
    final number = (_nextId++).toString().padLeft(2, '0');
    final booking = Booking(
      id:
          '$prefix${now.year % 100}${'${now.month}'.padLeft(2, '0')}'
          '${'${now.day}'.padLeft(2, '0')}$number',
      listing: draft.listing,
      start: draft.start!,
      end: draft.end,
      bookedOn: now,
      adults: draft.adults,
      children: draft.children,
      travellers: List.of(draft.travellers),
      price: price,
      payments: [if (paid > 0) Payment(amount: paid, on: now)],
      rooms: draft.isPackage ? 0 : draft.rooms,
      room: draft.room,
      extras: Map.of(draft.extras),
    );
    _bookings.insert(0, booking);
    if (price.coins > 0) {
      _addCoins(CoinReason.used, _aboutCoins(booking), -price.coins);
    }
    _notify(
      NoticeKind.booking,
      booking.status == BookingStatus.onHold
          ? 'Booking on hold'
          : 'Booking confirmed',
      '${booking.listing.title}, ${booking.start.readable}. '
      'Booking ID ${booking.id}.',
      bookingId: booking.id,
    );
    notifyListeners();
    return booking;
  }

  void addPayment(Booking booking, int amount) {
    _replace(
      booking.copyWith(
        payments: [
          ...booking.payments,
          Payment(amount: amount, on: DateTime.now()),
        ],
      ),
    );
    _notify(
      NoticeKind.payment,
      'Payment received',
      '${amount.rupees} for booking ${booking.id}.',
      bookingId: booking.id,
    );
    notifyListeners();
  }

  void cancel(Booking booking) {
    final refund = BookingRules.cancellation(booking, DateTime.now()).refund;
    _replace(booking.copyWith(isCancelled: true, refund: refund));
    if (refund > 0) {
      _addCoins(CoinReason.refund, _aboutCoins(booking), refund);
    }
    _notify(
      NoticeKind.booking,
      'Booking cancelled',
      refund > 0
          ? '${refund.grouped} TQ Coins were added to your wallet for booking '
                '${booking.id}.'
          : 'Booking ${booking.id} was cancelled.',
      bookingId: booking.id,
    );
    notifyListeners();
  }

  Booking bookingById(String id) => _bookings.firstWhere((b) => b.id == id);

  Review? reviewOf(Booking booking) =>
      _reviews.where((review) => review.bookingId == booking.id).firstOrNull;

  void addReview(Booking booking, {required int stars, required String text}) {
    _reviews.insert(
      0,
      Review(
        bookingId: booking.id,
        listingId: booking.listing.id,
        listingTitle: booking.listing.title,
        stars: stars,
        text: text,
        date: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void readNotice(AppNotice notice) {
    final index = _notices.indexOf(notice);
    if (index < 0 || notice.isRead) return;
    _notices[index] = notice.read;
    notifyListeners();
  }

  void readAllNotices() {
    for (final (index, notice) in _notices.indexed) {
      _notices[index] = notice.read;
    }
    notifyListeners();
  }

  void _replace(Booking booking) =>
      _bookings[_bookings.indexWhere((b) => b.id == booking.id)] = booking;

  static String _aboutCoins(Booking booking) =>
      '${booking.listing.title} - Booking ID ${booking.id}';

  void _addCoins(CoinReason reason, String details, int coins) {
    _coins.insert(
      0,
      CoinEntry(
        reason: reason,
        details: details,
        coins: coins,
        date: DateTime.now(),
      ),
    );
    if (coins > 0) {
      _notify(NoticeKind.coins, '${coins.grouped} TQ Coins added', '$details.');
    }
  }

  void _notify(
    NoticeKind kind,
    String title,
    String message, {
    String? bookingId,
  }) => _notices.insert(
    0,
    AppNotice(
      kind: kind,
      title: title,
      message: message,
      date: DateTime.now(),
      bookingId: bookingId,
    ),
  );
}

final session = AppSession();

/// Rebuilds when anything in the [session] changes.
class SessionBuilder extends StatelessWidget {
  const SessionBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, AppSession session) builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) => builder(context, session),
  );
}
