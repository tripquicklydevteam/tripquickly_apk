import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/bookings/screens/booking_detail_screen.dart';
import 'package:tripquickly/features/offers/screens/offers_screen.dart';
import 'package:tripquickly/features/profile/screens/wallet_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/account.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static IconData _icon(NoticeKind kind) => switch (kind) {
    NoticeKind.booking => Icons.luggage_outlined,
    NoticeKind.payment => Icons.receipt_long_outlined,
    NoticeKind.coins => Icons.monetization_on_outlined,
    NoticeKind.offer => Icons.local_offer_outlined,
  };

  void _open(BuildContext context, AppNotice notice) {
    session.readNotice(notice);
    context.open<void>(switch (notice) {
      AppNotice(:final bookingId?) => BookingDetailScreen(bookingId: bookingId),
      AppNotice(kind: NoticeKind.coins) => const WalletScreen(),
      _ => const OffersScreen(),
    });
  }

  @override
  Widget build(BuildContext context) => SessionBuilder(
    builder: (context, session) {
      final colors = Theme.of(context).colorScheme;
      return AppPage(
        title: 'Notifications',
        actions: [
          if (session.unreadCount > 0)
            IconButton(
              tooltip: 'Mark all as read',
              onPressed: session.readAllNotices,
              icon: const Icon(Icons.done_all_rounded),
            ),
        ],
        children: [
          for (final notice in session.notices)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: Icon(_icon(notice.kind)),
                  title: Text(notice.title),
                  subtitle: Text('${notice.message}\n${notice.date.readable}'),
                  trailing: notice.isRead
                      ? null
                      : Icon(
                          Icons.circle,
                          size: 10,
                          color: colors.primary,
                          semanticLabel: 'Unread',
                        ),
                  onTap: () => _open(context, notice),
                ),
              ),
            ),
          if (session.notices.isEmpty)
            const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All caught up',
              message: 'Booking and payment updates will show here.',
            ),
        ],
      );
    },
  );
}
