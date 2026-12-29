import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_colors.dart';
import 'package:tripquickly/core/theme/app_theme.dart';
import 'package:tripquickly/shared/widgets/app_page.dart';

import 'screens.dart';

/// Every screen must fit, whatever the phone and text size. Anything that
/// overflows fails the test.
void main() {
  const layouts = [
    (name: 'small phone', size: Size(320, 568), scale: 1.0, dark: false),
    (name: 'large text', size: Size(360, 740), scale: 1.6, dark: true),
    (name: 'landscape', size: Size(740, 360), scale: 1.0, dark: false),
    (name: 'tablet', size: Size(1024, 1366), scale: 1.0, dark: true),
  ];
  final names = sampleScreens().keys.toList();

  for (final layout in layouts) {
    for (final name in names) {
      testWidgets('$name fits on ${layout.name}', (tester) async {
        tester.view
          ..physicalSize = layout.size
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: layout.dark ? AppTheme.dark : AppTheme.light,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(layout.scale)),
              child: child!,
            ),
            home: sampleScreens()[name],
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
        // White titles are only readable on the gradient.
        final bar = find.byType(GradientAppBar);
        if (bar.evaluate().isNotEmpty) {
          final gradient = find.descendant(
            of: bar,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is DecoratedBox &&
                  widget.decoration ==
                      const BoxDecoration(gradient: AppGradients.hero),
            ),
          );
          expect(tester.getSize(gradient), tester.getSize(bar));
        }
        // The bar at the bottom must leave room for the page.
        if (find.byType(BottomPanel).evaluate().isNotEmpty) {
          expect(
            tester.getSize(find.byType(BottomPanel)).height,
            lessThan(layout.size.height * 0.4),
          );
        }
      });
    }
  }
}
