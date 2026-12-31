import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tautulli_remote/core/widgets/cupertino/bottom_sheets/cupertino_style_time_range_bottom_sheet.dart';
import 'package:tautulli_remote/core/widgets/material/bottom_sheets/material_style_time_range_bottom_sheet.dart';
import 'package:tautulli_remote/translations/codegen_loader.g.dart';
import 'package:tautulli_remote/translations/locale_keys.g.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    EasyLocalization.logger.enableBuildModes = [];
    await EasyLocalization.ensureInitialized();
  });

  Widget localized(Widget app) => EasyLocalization(
    supportedLocales: const [Locale('en')],
    path: 'assets/translations',
    assetLoader: const CodegenLoader(),
    child: app,
  );

  Future<void> check(WidgetTester tester, Type field) async {
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    for (final invalid in ['1', '']) {
      await tester.enterText(find.byType(field), '9');
      await tester.enterText(find.byType(field), invalid);
      await tester.pump();
      await tester.tap(find.text(LocaleKeys.save_title));
      await tester.pumpAndSettle();
      expect(find.byType(field), findsOneWidget, reason: 'saved with "$invalid" in the field');
    }

    await tester.enterText(find.byType(field), '2');
    await tester.pump();
    await tester.tap(find.text(LocaleKeys.save_title));
    await tester.pumpAndSettle();
    expect(find.byType(field), findsNothing);
  }

  testWidgets('Material only saves a custom range of at least 2 days', (tester) async {
    int? result;
    await tester.pumpWidget(
      localized(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await showModalBottomSheet<int>(
                context: context,
                isScrollControlled: true,
                builder: (_) => const MaterialStyleTimeRangeBottomSheet(initialValue: 30),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await check(tester, TextField);
    expect(result, 2);
  });

  testWidgets('Cupertino only saves a custom range of at least 2 days', (tester) async {
    int? result;
    await tester.pumpWidget(
      localized(
        CupertinoApp(
          home: Builder(
            builder: (context) => CupertinoButton(
              onPressed: () async => result = await showCupertinoModalPopup<int>(
                context: context,
                builder: (_) => const CupertinoStyleTimeRangeBottomSheet(initialValue: 30),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await check(tester, CupertinoTextField);
    expect(result, 2);
  });
}
