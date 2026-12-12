import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/device_layout/fold_anchor.dart';

const _fold = DisplayFeature(
  bounds: Rect.fromLTWH(395, 0, 10, 600),
  type: DisplayFeatureType.fold,
  state: DisplayFeatureState.postureHalfOpened,
);

/// Pumps [panes] side by side under a root navigator and returns the context of each pane.
Future<List<BuildContext>> _pump(
  WidgetTester tester,
  List<double> widths, {
  List<DisplayFeature> features = const [_fold],
}) async {
  final contexts = <BuildContext>[];
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(size: const Size(800, 600), displayFeatures: features),
        child: Navigator(
          onGenerateRoute: (_) => PageRouteBuilder<void>(
            pageBuilder: (context, _, _) => Row(
              children: [
                for (final width in widths)
                  SizedBox(
                    width: width,
                    height: 600,
                    child: Builder(
                      builder: (context) {
                        contexts.add(context);
                        return const SizedBox.expand();
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  return contexts;
}

void main() {
  testWidgets('is null without a fold', (tester) async {
    final contexts = await _pump(tester, [800], features: const []);

    expect(foldAnchorPoint(contexts.single), isNull);
  });

  testWidgets('is the center of a pane left of the fold', (tester) async {
    final contexts = await _pump(tester, [395, 10, 395]);

    expect(foldAnchorPoint(contexts.first), const Offset(197.5, 300));
  });

  testWidgets('is the center of a pane right of the fold', (tester) async {
    final contexts = await _pump(tester, [395, 10, 395]);

    expect(foldAnchorPoint(contexts.last), const Offset(602.5, 300));
  });

  testWidgets('is null when the widget spans the fold', (tester) async {
    final contexts = await _pump(tester, [800]);

    expect(foldAnchorPoint(contexts.single), isNull);
  });

  testWidgets('follows a horizontal fold', (tester) async {
    final contexts = await _pump(
      tester,
      [800],
      features: const [
        DisplayFeature(
          bounds: Rect.fromLTWH(0, 295, 800, 10),
          type: DisplayFeatureType.fold,
          state: DisplayFeatureState.postureHalfOpened,
        ),
      ],
    );

    // The single 600dp tall box crosses the horizontal fold.
    expect(foldAnchorPoint(contexts.single), isNull);
  });
}
