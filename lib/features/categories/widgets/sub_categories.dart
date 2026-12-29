import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/categories/widgets/browse_tiles.dart';
import 'package:tripquickly/shared/widgets/sliding_pages.dart';

/// Slides [child] open and shut.
class Unfold extends StatelessWidget {
  const Unfold({super.key, required this.isOpen, required this.child});

  final bool isOpen;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 280),
    curve: SlidingPages.curve,
    alignment: Alignment.topCenter,
    child: isOpen ? child : const SizedBox(width: double.infinity),
  );
}

/// The categories inside the open one. Closed until its title row is tapped.
class SubCategories extends StatefulWidget {
  const SubCategories(this.entries, {super.key, required this.photoSize});

  final List<BrowseEntry> entries;
  final double photoSize;

  @override
  State<SubCategories> createState() => _SubCategoriesState();
}

class _SubCategoriesState extends State<SubCategories> {
  var _isOpen = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _isOpen,
          child: Material(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => setState(() => _isOpen = !_isOpen),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Sub-categories (${widget.entries.length})',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: AnimatedRotation(
                        // Points up while open.
                        turns: _isOpen ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: colors.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Unfold(
          isOpen: _isOpen,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: BrowseGrid(widget.entries, photoSize: widget.photoSize),
          ),
        ),
      ],
    );
  }
}
