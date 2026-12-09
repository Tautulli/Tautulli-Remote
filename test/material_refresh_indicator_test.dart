import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tautulli_remote/core/widgets/material/material_style_refresh_indicator.dart';

void main() {
  late ValueNotifier<bool> loading;
  late bool fetchStarts;
  late bool empty;

  setUp(() {
    loading = ValueNotifier(false);
    fetchStarts = true;
    empty = false;
  });

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: ValueListenableBuilder(
        valueListenable: loading,
        builder: (context, value, child) => MaterialStyleRefreshIndicator(
          loading: value,
          empty: empty,
          onRefresh: () async {
            if (fetchStarts) Future.microtask(() => loading.value = true);
          },
          child: ListView(children: const [SizedBox(height: 100, child: Text('row'))]),
        ),
      ),
    ),
  );

  Future<void> pull(WidgetTester tester) async {
    await tester.fling(find.text('row'), const Offset(0, 400), 1000);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('a pull keeps its indicator over the list until the fetch ends', (tester) async {
    await pump(tester);
    await pull(tester);

    expect(loading.value, isTrue);
    expect(find.byType(RefreshProgressIndicator), findsOneWidget);
    expect(find.text('row'), findsOneWidget);

    loading.value = false;
    await tester.pumpAndSettle();
    expect(find.byType(RefreshProgressIndicator), findsNothing);

    await pull(tester);
    expect(find.byType(RefreshProgressIndicator), findsOneWidget);
    loading.value = false;
    await tester.pumpAndSettle();
  });

  testWidgets('a pull on an empty page shows the centered indicator until the fetch ends', (tester) async {
    empty = true;
    await pump(tester);
    await pull(tester);

    expect(loading.value, isTrue);
    expect(find.byType(RefreshProgressIndicator), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('row'), findsNothing);

    loading.value = false;
    await tester.pumpAndSettle();
    expect(find.text('row'), findsOneWidget);
  });

  testWidgets('a pull that starts no fetch ends by itself', (tester) async {
    fetchStarts = false;
    await pump(tester);
    await pull(tester);
    await tester.pumpAndSettle();

    expect(find.byType(RefreshProgressIndicator), findsNothing);
  });

  testWidgets('any other fetch replaces the list with a centered indicator', (tester) async {
    await pump(tester);
    loading.value = true;
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('row'), findsNothing);

    loading.value = false;
    await tester.pump();
    expect(find.text('row'), findsOneWidget);
  });
}
