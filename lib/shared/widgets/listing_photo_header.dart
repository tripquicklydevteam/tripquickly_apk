import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/shared/models/listing.dart';
import 'package:tripquickly/shared/services/app_session.dart';
import 'package:tripquickly/shared/widgets/listing_card.dart';

/// The photos of a stay or package, ending in a curve, with the wishlist button on it.
class ListingPhotoHeader extends StatefulWidget {
  const ListingPhotoHeader(this.listing, {super.key, required this.height});

  final Listing listing;
  final double height;

  @override
  State<ListingPhotoHeader> createState() => _ListingPhotoHeaderState();
}

class _ListingPhotoHeaderState extends State<ListingPhotoHeader> {
  static const _curve = 46.0;
  static const _wishSize = 64.0;

  int _photo = 0;

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    final still = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      // The wishlist button hangs below the photo.
      height: widget.height + 14,
      child: Stack(
        children: [
          SizedBox(
            height: widget.height,
            child: ClipPath(
              clipper: const _CurvedBottom(_curve),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PageView(
                    onPageChanged: (page) => setState(() => _photo = page),
                    children: [
                      for (final image in listing.images) Photo(image),
                    ],
                  ),
                  const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0, 0.3, 0.7, 1],
                          colors: [
                            Color(0x80021F40),
                            Color(0x00021F40),
                            Color(0x00021F40),
                            Color(0x66021F40),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 752),
                child: Stack(
                  children: [
                    Positioned(
                      right: 22,
                      bottom: 0,
                      child: _WishCircle(listing, size: _wishSize),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (listing.images.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: 34,
              child: Center(
                child: Semantics(
                  label: 'Photo ${_photo + 1} of ${listing.images.length}',
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: const Color(0x73FFFFFF),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [
                        for (var i = 0; i < listing.images.length; i++)
                          AnimatedContainer(
                            duration: Duration(milliseconds: still ? 0 : 250),
                            width: i == _photo ? 16 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _photo
                                  ? Colors.white
                                  : const Color(0x99021F40),
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A large round wishlist button. The heart grows for a moment when saved.
class _WishCircle extends StatelessWidget {
  const _WishCircle(this.listing, {required this.size});

  final Listing listing;
  final double size;

  @override
  Widget build(BuildContext context) => SessionBuilder(
    builder: (context, session) {
      final isWished = session.isWished(listing);
      final still = MediaQuery.disableAnimationsOf(context);
      return IconButton(
        tooltip: isWished ? 'Remove from wishlist' : 'Save to wishlist',
        style: IconButton.styleFrom(
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? AppColors.royalBlue
              : AppColors.navy,
          fixedSize: Size.square(size),
        ),
        onPressed: () => session.toggleWish(listing),
        icon: AnimatedSwitcher(
          duration: Duration(milliseconds: still ? 0 : 350),
          switchInCurve: Curves.easeOutBack,
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            isWished ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            key: ValueKey(isWished),
            size: 28,
            color: isWished ? AppColors.cyan : Colors.white,
          ),
        ),
      );
    },
  );
}

class _CurvedBottom extends CustomClipper<Path> {
  const _CurvedBottom(this.depth);

  /// How much lower the middle is than the sides.
  final double depth;

  @override
  Path getClip(Size size) => Path()
    ..lineTo(0, size.height - depth)
    ..quadraticBezierTo(
      size.width / 2,
      size.height + depth,
      size.width,
      size.height - depth,
    )
    ..lineTo(size.width, 0)
    ..close();

  @override
  bool shouldReclip(_CurvedBottom old) => old.depth != depth;
}
