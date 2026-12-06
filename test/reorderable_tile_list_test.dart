import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/widgets/base/reorderable_tile_list.dart';

void main() {
  testWidgets('onReorder gives the index to insert at after the removal', (tester) async {
    final items = [0, 1, 2, 3];

    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xff000000),
        onGenerateRoute: (_) => PageRouteBuilder(
          pageBuilder: (_, _, _) => StatefulBuilder(
            builder: (context, setState) => ReorderableTileList(
              proxyDecorator: (child, _, _) => child,
              onReorder: (oldIndex, newIndex) => setState(() => items.insert(newIndex, items.removeAt(oldIndex))),
              children: [for (final item in items) SizedBox(key: ValueKey(item), height: 60, child: Text('$item'))],
            ),
          ),
        ),
      ),
    );

    Future<void> drag(int item, double distance) async {
      final gesture = await tester.startGesture(tester.getCenter(find.text('$item')));
      await tester.pump(const Duration(seconds: 1));
      for (int i = 0; i < 10; i++) {
        await gesture.moveBy(Offset(0, distance / 10));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await gesture.up();
      await tester.pumpAndSettle();
    }

    await drag(0, 130);
    expect(items, [1, 2, 0, 3]);

    await drag(3, -130);
    expect(items, [1, 3, 2, 0]);
  });
}
