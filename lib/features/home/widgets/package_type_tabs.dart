import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/sliding_pages.dart';

/// Group Package and Personal Package side by side. A blue shape glides to the
/// open one, in step with [SlidingPages].
class PackageTypeTabs extends StatelessWidget {
  const PackageTypeTabs({
    super.key,
    required this.selected,
    required this.onSelect,
    this.height = 58,
    this.margin = 16,
  });

  final PackageType selected;
  final ValueChanged<PackageType> onSelect;
  final double height;

  /// Left and right.
  final double margin;

  static const _icons = {
    PackageType.group: Icons.groups_rounded,
    PackageType.personal: Icons.person_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : SlidingPages.duration;
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 752),
        child: Container(
          height: height,
          margin: EdgeInsets.symmetric(horizontal: margin),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? AppColors.nightBorder : AppColors.sky,
              width: 1.5,
            ),
          ),
          child: Stack(
            children: [
              AnimatedAlign(
                duration: duration,
                curve: SlidingPages.curve,
                alignment: selected == PackageType.values.first
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: 1 / PackageType.values.length,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.blue, AppColors.royalBlue],
                      ),
                      borderRadius: BorderRadius.circular(13),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x590A5BA8),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final type in PackageType.values)
                    Expanded(child: _tab(context, type, duration)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, PackageType type, Duration duration) {
    final isOpen = type == selected;
    return Semantics(
      button: true,
      selected: isOpen,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelect(type),
        child: TweenAnimationBuilder<Color?>(
          duration: duration,
          tween: ColorTween(
            end: isOpen
                ? Colors.white
                : Theme.of(context).colorScheme.onPrimaryContainer,
          ),
          builder: (context, color, _) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    Icon(_icons[type], size: 22, color: color),
                    const SizedBox(width: 7),
                    Text(
                      type.label,
                      style: TextStyle(
                        color: color,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
