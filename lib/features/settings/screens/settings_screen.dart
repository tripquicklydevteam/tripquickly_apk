import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/routing/flight_route.dart';
import 'package:tripquickly/core/theme/theme_controller.dart';
import 'package:tripquickly/features/authentication/screens/login_screen.dart';
import 'package:tripquickly/features/settings/screens/info_screens.dart';
import 'package:tripquickly/shared/extensions/navigation.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';

/// Asks first, then returns to the login screen.
Future<void> askToLogOut(BuildContext context) async {
  final isSure = await confirm(
    context,
    title: 'Log out?',
    message: 'In this demo, your bookings and saved trips will be cleared.',
    action: 'Log out',
  );
  if (isSure && context.mounted) _leave(context);
}

/// Asks first, then ends the session here and on every other device.
Future<void> askToLogOutEverywhere(BuildContext context) async {
  final isSure = await confirm(
    context,
    title: 'Log out from all devices?',
    message:
        'You will need to log in again on every phone, tablet and computer. '
        'In this demo, your bookings and saved trips will be cleared.',
    action: 'Log out',
  );
  // TODO(backend): end the other sessions with the "all" option of log out.
  if (isSure && context.mounted) _leave(context);
}

Future<void> askToDeleteAccount(BuildContext context) async {
  final isSure = await confirm(
    context,
    title: 'Delete your account?',
    message:
        "Your account, trip history and TQ Coins will be deleted. This "
        "can't be undone.",
    action: 'Delete account',
  );
  // TODO(backend): ask for an OTP and delete the account on the server.
  if (isSure && context.mounted) _leave(context);
}

void _leave(BuildContext context) {
  Navigator.of(context)
      .pushAndRemoveUntil(flightRoute(const LoginScreen()), (_) => false);
  session.signOut();
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Settings',
    children: [
      const SectionTitle('Appearance'),
      Card(
        child: ValueListenableBuilder(
          valueListenable: themeMode,
          builder: (context, mode, _) => RadioGroup<ThemeMode>(
            groupValue: mode,
            onChanged: (mode) => themeMode.value = mode ?? ThemeMode.system,
            child: const Column(
              children: [
                RadioListTile(
                  value: ThemeMode.system,
                  title: Text('Automatic'),
                  subtitle: Text("Follows your phone's setting"),
                ),
                RadioListTile(value: ThemeMode.light, title: Text('Light')),
                RadioListTile(value: ThemeMode.dark, title: Text('Dark')),
              ],
            ),
          ),
        ),
      ),
      const SectionTitle('About'),
      MenuCard(
        items: [
          MenuItem(
            icon: Icons.info_outline_rounded,
            title: 'About TripQuickly',
            onTap: () => context.open<void>(const AboutScreen()),
          ),
          MenuItem(
            icon: Icons.policy_outlined,
            title: 'Payment and cancellation policy',
            onTap: () => context.open<void>(const PolicyScreen()),
          ),
          MenuItem(
            icon: Icons.article_outlined,
            title: 'Open-source licences',
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'TripQuickly',
            ),
          ),
        ],
      ),
      const SectionTitle('Account'),
      MenuCard(
        items: [
          MenuItem(
            icon: Icons.logout_rounded,
            title: 'Log out',
            onTap: () => askToLogOut(context),
          ),
          MenuItem(
            icon: Icons.delete_forever_outlined,
            title: 'Delete account',
            isDanger: true,
            onTap: () => askToDeleteAccount(context),
          ),
        ],
      ),
    ],
  );
}
