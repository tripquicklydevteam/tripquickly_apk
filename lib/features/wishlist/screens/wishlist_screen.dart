import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/listings/screens/listings_screen.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/listing_tickets.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  ListingKind? _kind;

  @override
  Widget build(BuildContext context) => SessionBuilder(
    builder: (context, session) {
      final all = session.wishlist;
      final shown = all.where((item) => _kind == null || item.kind == _kind);
      return AppPage(
        title: 'Wishlist',
        children: [
          if (all.isEmpty)
            EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'Save trips you love',
              message: 'Tap the heart on any package or stay to keep it here.',
              action: 'Explore Trips',
              onAction: () => context.open<void>(const ListingsScreen()),
            )
          else ...[
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final kind in [null, ...ListingKind.values])
                  ChoiceChip(
                    label: Text(kind?.label ?? 'All'),
                    selected: _kind == kind,
                    onSelected: (_) => setState(() => _kind = kind),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.favorite_border_rounded,
                title: 'Nothing saved here',
                message: 'You have no saved items under ${_kind!.label}.',
              )
            else
              ListingTickets(shown),
          ],
        ],
      );
    },
  );
}
