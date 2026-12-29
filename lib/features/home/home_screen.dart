import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/features/bookings/screens/trips_tab.dart';
import 'package:tripquickly/features/categories/screens/category_tab.dart';
import 'package:tripquickly/features/explore/screens/explore_tab.dart';
import 'package:tripquickly/features/home/home_tab.dart';
import 'package:tripquickly/features/home/widgets/home_nav_bar.dart';
import 'package:tripquickly/features/profile/screens/account_tab.dart';

/// The signed-in app: five tabs, each keeping its place when you switch.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  static const _exploreTab = 1;
  static const _accountTab = 4;

  /// Slides in the tab that was just opened, and the old one out.
  late final AnimationController _change = AnimationController(
    vsync: this,
    duration: HomeNavBar.duration,
    value: 1,
  );

  int _tab = 0;

  /// The tab that is leaving, while the pages move.
  int _oldTab = 0;

  /// Where the leaving page set off from, in screen widths. Not zero when a tab
  /// is tapped while the pages are still moving.
  double _start = 0;

  double get _side => _tab > _oldTab ? 1 : -1;
  double get _progress => HomeNavBar.curve.transform(_change.value);

  /// Where the open page is now, in screen widths.
  double get _openOffset => (_start + _side) * (1 - _progress);

  /// Tabs are built the first time they are opened.
  final Set<int> _opened = {0};

  @override
  void dispose() {
    _change.dispose();
    super.dispose();
  }

  void _open(int tab) {
    if (tab == _tab) return;
    setState(() {
      _start = _change.isAnimating ? _openOffset : 0;
      _oldTab = _tab;
      _tab = tab;
      _opened.add(tab);
    });
    if (!MediaQuery.disableAnimationsOf(context)) _change.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      HomeTab(onProfile: () => _open(_accountTab)),
      const ExploreTab(),
      const CategoryTab(),
      TripsTab(onExplore: () => _open(_exploreTab)),
      const AccountTab(),
    ];
    // Back returns to the first tab before leaving the app.
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _open(0);
      },
      child: Scaffold(
        // Pages scroll behind the floating bar.
        extendBody: true,
        body: AnimatedBuilder(
          animation: _change,
          builder: (context, _) => Stack(
            fit: StackFit.expand,
            children: [
              for (final (index, tab) in tabs.indexed) _page(index, tab),
            ],
          ),
        ),
        bottomNavigationBar: HomeNavBar(selected: _tab, onSelect: _open),
      ),
    );
  }

  /// One tab, a screen's width to the side when it is coming or going. The
  /// others stay alive out of sight.
  Widget _page(int index, Widget tab) {
    final isOpen = index == _tab;
    final isLeaving = index == _oldTab && !isOpen && _change.isAnimating;
    return Offstage(
      offstage: !isOpen && !isLeaving,
      child: TickerMode(
        enabled: isOpen,
        child: IgnorePointer(
          ignoring: !isOpen,
          child: ExcludeSemantics(
            excluding: !isOpen,
            child: FractionalTranslation(
              translation: Offset(
                isOpen ? _openOffset : _openOffset - _side,
                0,
              ),
              child: RepaintBoundary(
                child: _opened.contains(index) ? tab : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
