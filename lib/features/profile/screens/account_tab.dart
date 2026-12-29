import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/offers/screens/offers_screen.dart';
import 'package:tripquickly/features/offers/screens/refer_screen.dart';
import 'package:tripquickly/features/profile/screens/edit_profile_screen.dart';
import 'package:tripquickly/features/profile/screens/wallet_screen.dart';
import 'package:tripquickly/features/reviews/screens/my_reviews_screen.dart';
import 'package:tripquickly/features/settings/screens/settings_screen.dart';
import 'package:tripquickly/features/support/screens/support_screen.dart';
import 'package:tripquickly/features/travelers/screens/traveller_list_screen.dart';
import 'package:tripquickly/features/wishlist/screens/wishlist_screen.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/models/country.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/profile_avatar.dart';
import 'package:tripquickly/shared/widgets/travel_backdrop.dart';

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context) => SessionBuilder(
    builder: (context, session) {
      final profile = session.profile;
      final name = profile.fullName;
      return AppPage(
        title: 'My Account',
        showBack: false,
        children: [
          TravelBackdrop(
            borderRadius: BorderRadius.circular(18),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: () => context.open<void>(const EditProfileScreen()),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      ProfileAvatar(profile, radius: 28),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name.isEmpty ? 'Add your name' : name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            if (profile.phone.isNotEmpty)
                              Text(
                                PhoneNumber.display(profile.phone),
                                style: const TextStyle(color: Colors.white),
                              ),
                          ],
                        ),
                      ),
                      const Icon(Icons.edit_outlined, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          MenuCard(
            items: [
              MenuItem(
                icon: Icons.monetization_on_outlined,
                title: 'My TQ Coins',
                subtitle: '${session.coinBalance.grouped} coins',
                onTap: () => context.open<void>(const WalletScreen()),
              ),
              MenuItem(
                icon: Icons.card_giftcard_rounded,
                title: 'Refer a friend',
                subtitle: 'You both get ${AppSession.referralCoins} TQ Coins',
                onTap: () => context.open<void>(const ReferScreen()),
              ),
              MenuItem(
                icon: Icons.local_offer_outlined,
                title: 'Offers',
                onTap: () => context.open<void>(const OffersScreen()),
              ),
            ],
          ),
          const SizedBox(height: 16),
          MenuCard(
            items: [
              MenuItem(
                icon: Icons.favorite_border_rounded,
                title: 'My wishlist',
                subtitle: '${session.wishlist.length} saved',
                onTap: () => context.open<void>(const WishlistScreen()),
              ),
              MenuItem(
                icon: Icons.groups_outlined,
                title: 'Saved travellers',
                onTap: () => context.open<void>(const TravellerListScreen()),
              ),
              MenuItem(
                icon: Icons.reviews_outlined,
                title: 'My reviews',
                onTap: () => context.open<void>(const MyReviewsScreen()),
              ),
            ],
          ),
          const SizedBox(height: 16),
          MenuCard(
            items: [
              MenuItem(
                icon: Icons.support_agent_rounded,
                title: 'Help and support',
                onTap: () => context.open<void>(const SupportScreen()),
              ),
              MenuItem(
                icon: Icons.settings_outlined,
                title: 'Settings',
                onTap: () => context.open<void>(const SettingsScreen()),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () => askToLogOut(context),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Log Out'),
          ),
        ],
      );
    },
  );
}
