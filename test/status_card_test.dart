import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tautulli_remote/core/widgets/cupertino/cupertino_style_status_card.dart';
import 'package:tautulli_remote/core/widgets/material/material_style_status_card.dart';

void main() {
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
  }
}
