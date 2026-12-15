import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/widgets/base/list_detail_layout.dart';

const _listText = 'LIST';
const _placeholderText = 'PLACEHOLDER';

BuildContext? _listContext;

Route<void> _paneRoute(WidgetBuilder builder) {
  return PageRouteBuilder<void>(pageBuilder: (context, _, _) => builder(context));
}

Widget _layout() {
  return ListDetailLayout(
    list: Builder(
      builder: (context) {
        _listContext = context;
        return const ColoredBox(
          color: Color(0xFFEEEEEE),
          child: Center(child: Text(_listText)),
        );
      },
    ),
    placeholderBuilder: (_) => const ColoredBox(
      color: Color(0xFFDDDDDD),
      child: Center(child: Text(_placeholderText)),
    ),
    dividerColor: const Color(0xFF000000),
    routeBuilder: _paneRoute,
  );
}

DisplayFeature _fold(Rect bounds) {
  return DisplayFeature(
    bounds: bounds,
    type: DisplayFeatureType.fold,
    state: DisplayFeatureState.postureHalfOpened,
  );
}

Future<void> _pump(
  WidgetTester tester,
  Size size, {
  Rect? fold,
  Widget Function(Widget layout)? wrap,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFFFFFFFF),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(size: size, displayFeatures: [if (fold != null) _fold(fold)]),
          child: child!,
        ),
      ),
      onGenerateRoute: (settings) => PageRouteBuilder<void>(
        settings: settings,
        pageBuilder: (context, _, _) => wrap == null ? _layout() : wrap(_layout()),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  final list = find.text(_listText);
  final placeholder = find.text(_placeholderText);

  testWidgets('narrow window shows only the list', (tester) async {
    await _pump(tester, const Size(400, 800));

    expect(list, findsOneWidget);
    expect(placeholder, findsNothing);
  });

  testWidgets('wide window without fold is side by side', (tester) async {
    await _pump(tester, const Size(1000, 700));

    expect(list, findsOneWidget);
    expect(placeholder, findsOneWidget);
    expect(tester.getSize(find.byType(ListDetailLayout)).width, 1000);
    expect(tester.getTopRight(list).dx, lessThan(1000));
    expect(tester.getTopLeft(list).dx, lessThan(tester.getTopLeft(placeholder).dx));
    expect(tester.getTopLeft(list).dy, tester.getTopLeft(placeholder).dy);
  });

  testWidgets('upright window under 700 wide without fold stacks details above the list', (tester) async {
    await _pump(tester, const Size(669, 951));

    expect(list, findsOneWidget);
    expect(placeholder, findsOneWidget);
    expect(tester.getTopLeft(placeholder).dy, lessThan(tester.getTopLeft(list).dy));
  });

  testWidgets('closed Duo landscape shows a single pane', (tester) async {
    await _pump(tester, const Size(678, 466));

    expect(list, findsOneWidget);
    expect(placeholder, findsNothing);
  });

  testWidgets('vertical fold keeps the list left of the fold and details right of it', (tester) async {
    await _pump(tester, const Size(951, 669), fold: const Rect.fromLTRB(455.5, 0, 495.5, 669));

    expect(placeholder, findsOneWidget);
    expect(tester.getTopRight(list).dx, lessThanOrEqualTo(455.5));
    expect(tester.getTopLeft(placeholder).dx, greaterThanOrEqualTo(495.5));
  });

  testWidgets('horizontal fold keeps details above the fold and the list below it', (tester) async {
    await _pump(tester, const Size(669, 951), fold: const Rect.fromLTRB(0, 455.5, 669, 495.5));

    expect(placeholder, findsOneWidget);
    expect(tester.getBottomLeft(placeholder).dy, lessThanOrEqualTo(455.5));
    expect(tester.getTopLeft(list).dy, greaterThanOrEqualTo(495.5));
  });

  testWidgets('vertical fold is converted to the layout coordinates when a rail precedes it', (tester) async {
    await _pump(
      tester,
      const Size(951, 669),
      fold: const Rect.fromLTRB(455.5, 0, 495.5, 669),
      wrap: (layout) => Row(
        children: [
          const SizedBox(width: 80),
          Expanded(child: layout),
        ],
      ),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getTopRight(list).dx, lessThanOrEqualTo(455.5));
    expect(tester.getTopLeft(placeholder).dx, greaterThanOrEqualTo(495.5));
  });

  testWidgets('panes fit the layout when a rail takes part of the window', (tester) async {
    await _pump(
      tester,
      const Size(700, 900),
      wrap: (layout) => Row(
        children: [
          const SizedBox(width: 80),
          Expanded(child: layout),
        ],
      ),
    );

    expect(tester.takeException(), isNull);
    expect(placeholder, findsOneWidget);
    expect(tester.getSize(find.byType(ListDetailLayout)).width, 620);
    expect(tester.getTopLeft(list).dx, greaterThanOrEqualTo(80));
    expect(tester.getTopRight(list).dx, lessThanOrEqualTo(700));
    expect(tester.getTopRight(placeholder).dx, lessThanOrEqualTo(700));
  });

  testWidgets('a layout narrower than 600 after insets does not split', (tester) async {
    await _pump(
      tester,
      const Size(650, 900),
      wrap: (layout) => Row(
        children: [
          const SizedBox(width: 80),
          Expanded(child: layout),
        ],
      ),
    );

    expect(list, findsOneWidget);
    expect(placeholder, findsNothing);
  });

  testWidgets('openDetail in split opens in the detail pane and marks the selection', (tester) async {
    await _pump(tester, const Size(1000, 700));

    expect(ListDetailLayout.isSelected(_listContext!, 'a'), isFalse);

    openDetail(
      _listContext!,
      builder: (_) => const Center(child: Text('DETAIL A')),
      fallbackRoute: _paneRoute,
      selectionKey: 'a',
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('DETAIL A'), findsOneWidget);
    expect(placeholder, findsNothing);
    expect(list, findsOneWidget);
    expect(ListDetailLayout.isSelected(_listContext!, 'a'), isTrue);
    expect(ListDetailLayout.isSelected(_listContext!, 'b'), isFalse);
  });

  testWidgets('openDetail on a narrow window pushes a full route', (tester) async {
    await _pump(tester, const Size(400, 800));

    openDetail(
      _listContext!,
      builder: (_) => const Center(child: Text('DETAIL A')),
      fallbackRoute: _paneRoute,
      selectionKey: 'a',
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('DETAIL A'), findsOneWidget);
    expect(ListDetailLayout.isSelected(_listContext!, 'a'), isFalse);
  });

  testWidgets('system back pops the detail pane route before the outer route', (tester) async {
    await _pump(tester, const Size(1000, 700));

    BuildContext? detailContext;
    openDetail(
      _listContext!,
      builder: (context) {
        detailContext = context;
        return const Center(child: Text('DETAIL A'));
      },
      fallbackRoute: _paneRoute,
      selectionKey: 'a',
    );
    await tester.pump();
    await tester.pump();

    openDetail(
      detailContext!,
      builder: (_) => const Center(child: Text('DETAIL B')),
      fallbackRoute: _paneRoute,
    );
    await tester.pumpAndSettle();
    expect(find.text('DETAIL B'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('DETAIL B'), findsNothing);
    expect(find.text('DETAIL A'), findsOneWidget);
    expect(list, findsOneWidget);
    expect(find.byType(ListDetailLayout), findsOneWidget);
  });
}
