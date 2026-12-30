import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tautulli_remote/core/error/failure.dart';
import 'package:tautulli_remote/core/widgets/cupertino/cupertino_style_status_card.dart';
import 'package:tautulli_remote/core/widgets/material/material_style_status_card.dart';
import 'package:tautulli_remote/translations/locale_keys.g.dart';

void main() {
  setUpAll(() => EasyLocalization.logger.enableBuildModes = []);

  for (final material in [true, false]) {
    testWidgets('${material ? 'Material' : 'Cupertino'} card grows with its text', (tester) async {
      // Text that doesn't fit fails the test.
      Future<double> height(String message) async {
        final list = ListView(
          children: [
            material ? MaterialStyleStatusCard(message: message) : CupertinoStyleStatusCard(message: message),
          ],
        );
        await tester.pumpWidget(material ? MaterialApp(home: Scaffold(body: list)) : CupertinoApp(home: list));
        return tester.getSize(find.byType(material ? MaterialStyleStatusCard : CupertinoStyleStatusCard)).height;
      }

      expect(await height('Short'), 100);
      expect(await height('A long message. ' * 40), greaterThan(100));
    });

    testWidgets('${material ? 'Material' : 'Cupertino'} failure card shows the texts of the failure', (tester) async {
      Future<void> show(Failure? failure) => tester.pumpWidget(
        material
            ? MaterialApp(home: ListView(children: [MaterialStyleStatusCard.failure(failure)]))
            : CupertinoApp(home: ListView(children: [CupertinoStyleStatusCard.failure(failure)])),
      );

      await show(TimeoutFailure());
      expect(find.text('${LocaleKeys.failure_title}: ${LocaleKeys.error_message_timeout}'), findsOneWidget);
      expect(find.text(LocaleKeys.error_suggestion_plex_connection), findsOneWidget);

      await show(null);
      expect(find.text('${LocaleKeys.failure_title}: ${LocaleKeys.error_message_generic}'), findsOneWidget);
    });
  }
}
