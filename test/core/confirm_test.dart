import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoAlertDialog;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/theme/app_theme.dart';
import 'package:tripquickly/shared/widgets/common.dart';

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('asks before doing something on ${platform.name}', (
      tester,
    ) async {
      final answers = <bool>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light.copyWith(platform: platform),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => answers.add(
                await confirm(
                  context,
                  title: 'Log out?',
                  message: 'You can log in again.',
                  action: 'Yes',
                ),
              ),
              child: const Text('Ask'),
            ),
          ),
        ),
      );
      for (final reply in ['Not now', 'Yes']) {
        await tester.tap(find.text('Ask'));
        await tester.pumpAndSettle();
        expect(
          find.byType(CupertinoAlertDialog),
          platform == TargetPlatform.iOS ? findsOneWidget : findsNothing,
        );
        await tester.tap(find.text(reply));
        await tester.pumpAndSettle();
      }
      expect(answers, [false, true]);
    });
  }
}
