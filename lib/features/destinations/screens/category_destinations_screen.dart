import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/features/destinations/data/travel_category.dart';
import 'package:tripquickly/features/destinations/widgets/place_card.dart';
import 'package:tripquickly/shared/extensions/format.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/widgets/app_lottie.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';
import 'package:tripquickly/shared/widgets/common.dart';
import 'package:tripquickly/shared/widgets/travel_backdrop.dart';

/// Choosing a country for a visa. The other categories have theirs in
/// `ListingsScreen`.
class CategoryDestinationsScreen extends StatefulWidget {
  const CategoryDestinationsScreen({
    super.key,
    required this.category,
    this.footer = const [],
    this.bottom,
  });

  final TravelCategory category;

  /// Shown under the destinations.
  final List<Widget> footer;
  final Widget? bottom;

  @override
  State<CategoryDestinationsScreen> createState() =>
      _CategoryDestinationsScreenState();
}

class _CategoryDestinationsScreenState
    extends State<CategoryDestinationsScreen> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<Destination> get _found {
    final query = _query.text.trim().toLowerCase();
    return [
      for (final place in widget.category.places)
        if ('${place.name} ${place.region}'.toLowerCase().contains(query))
          place,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final bottom = widget.bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        bottomNavigationBar: bottom == null ? null : BottomPanel(child: bottom),
        body: Builder(
          builder: (context) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(
              bottom: 24 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              children: [
                _header(context),
                SafeArea(
                  top: false,
                  bottom: false,
                  child: _Centered(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [..._places(), ...widget.footer],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) => TravelBackdrop(
    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
    // It would cross the title.
    hasPlane: false,
    child: SafeArea(
      bottom: false,
      child: _Centered(
        child: Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Lines the arrow up with the title.
              Transform.translate(
                offset: const Offset(-12, 0),
                child: const BackButton(color: Colors.white),
              ),
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            widget.category.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 27,
                              height: 1.15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        Text(
                          'Which country are you visiting?',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _picture(context),
                ],
              ),
              const SizedBox(height: 16),
              _searchField(context),
            ],
          ),
        ),
      ),
    ),
  );

  /// The same round picture as on the Home card.
  Widget _picture(BuildContext context) => Container(
    width: 84,
    height: 84,
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Theme.of(context).brightness == Brightness.dark
          ? AppColors.paleSky
          : Colors.white,
      border: Border.all(color: AppColors.sky, width: 2),
    ),
    child: AppLottie(
      widget.category.illustration,
      animate: !MediaQuery.disableAnimationsOf(context),
      stillAt: 0.6,
    ),
  );

  Widget _searchField(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    );
    return TextField(
      controller: _query,
      textInputAction: TextInputAction.search,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        filled: true,
        fillColor: Theme.of(context).cardTheme.color,
        border: border,
        enabledBorder: border,
        hintText: 'Search countries',
        prefixIcon: Icon(
          Icons.search_rounded,
          color: Theme.of(context).colorScheme.primary,
        ),
        suffixIcon: _query.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear',
                onPressed: () => setState(_query.clear),
                icon: const Icon(Icons.close_rounded),
              ),
      ),
    );
  }

  List<Widget> _places() {
    final found = _found;
    return [
      SectionTitle(plural(found.length, 'country', 'countries')),
      if (found.isEmpty)
        const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'No places match',
          message: 'Please try another name.',
        )
      else
        PlaceGrid(category: widget.category, places: found, isTinted: true),
    ];
  }
}

/// Keeps the content readable on tablets.
class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 752),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: child,
      ),
    ),
  );
}
