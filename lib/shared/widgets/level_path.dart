import 'package:material_ui/material_ui.dart';

/// Goes to [level], one of the pages [below] this one, or to the page all of
/// them came from when null. Opens [screen] when it was skipped on the way
/// here.
void goToLevel<T extends Object>(
  BuildContext context,
  T? level, {
  required List<T> below,
  required WidgetBuilder screen,
}) {
  final navigator = Navigator.of(context);
  final at = level == null ? -1 : below.indexOf(level);
  if (level != null && at < 0) {
    navigator.pushReplacement<void, void>(MaterialPageRoute(builder: screen));
    return;
  }
  for (var i = below.length; i > at; i--) {
    navigator.pop();
  }
}

/// The way to the open page, such as "Destinations > Goa > North Goa". Each
/// step but the last can be tapped.
class LevelPath extends StatelessWidget {
  const LevelPath({super.key, required this.steps, required this.current});

  final List<(String, VoidCallback)> steps;
  final String current;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 2,
      children: [
        for (final (label, onTap) in steps) ...[
          Semantics(
            button: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                child: Text(
                  label,
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: colors.onSurfaceVariant,
          ),
        ],
        Text(
          current,
          style: TextStyle(
            color: colors.onPrimaryContainer,
            fontSize: 14,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}
