import 'package:material_ui/material_ui.dart';

class TermsNote extends StatelessWidget {
  const TermsNote({super.key, required this.action});

  /// What the user is doing, such as "logging in".
  final String action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final name = TextStyle(color: colors.primary, fontWeight: FontWeight.w700);
    // TODO(content): link these once the two pages exist.
    return Text.rich(
      TextSpan(
        text: "By $action, you agree to TripQuickly's ",
        children: [
          TextSpan(text: 'Privacy Policy', style: name),
          const TextSpan(text: ' and '),
          TextSpan(text: 'T&Cs', style: name),
          const TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
      style: TextStyle(
        color: colors.onSurfaceVariant,
        fontSize: 13,
        height: 1.5,
      ),
    );
  }
}
