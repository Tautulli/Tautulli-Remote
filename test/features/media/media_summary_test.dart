import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tautulli_remote/features/media/data/models/media_model.dart';
import 'package:tautulli_remote/features/media/presentation/widgets/cupertino/cupertino_style_media_details_tab_summary.dart';
import 'package:tautulli_remote/features/media/presentation/widgets/material/material_style_media_details_tab_summary.dart';
import 'package:tautulli_remote/translations/codegen_loader.g.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    EasyLocalization.logger.enableBuildModes = [];
    await EasyLocalization.ensureInitialized();
  });

  Future<void> check(WidgetTester tester, double scale, Widget Function(MediaModel metadata) app) async {
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.physicalSize = const Size(340, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    double? lineHeight;
    final wrong = <String>[];
    for (var words = 1; words <= 40; words++) {
      final summary = List.filled(words, 'words').join(' ');
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en')],
          path: 'assets/translations',
          assetLoader: const CodegenLoader(),
          child: app(MediaModel(summary: summary)),
        ),
      );
      await tester.pumpAndSettle();

      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: find.text(summary), matching: find.byType(RichText)),
      );
      lineHeight ??= paragraph.size.height;
      final lines = (paragraph.size.height / lineHeight).round();
      if (paragraph.maxLines == null && lines > 5) wrong.add('$words words: $lines lines, not shortened');
      if (paragraph.maxLines != null && !paragraph.didExceedMaxLines) wrong.add('$words words: fits, but tappable');
    }
    expect(wrong, isEmpty);
  }

  for (final scale in [1.0, 1.5]) {
    testWidgets('Material shortens a summary only past 5 lines at ${scale}x text', (tester) async {
      await check(
        tester,
        scale,
        (metadata) => MaterialApp(
          home: Scaffold(
            body: ListView(children: [MaterialStyleMediaDetailsTabSummary(metadata: metadata)]),
          ),
        ),
      );
    });

    testWidgets('Cupertino shortens a summary only past 5 lines at ${scale}x text', (tester) async {
      await check(
        tester,
        scale,
        (metadata) => CupertinoApp(
          home: CupertinoPageScaffold(
            child: ListView(children: [CupertinoStyleMediaDetailsTabSummary(metadata: metadata)]),
          ),
        ),
      );
    });
  }
}
