import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tautulli_remote/core/error/failure.dart';
import 'package:tautulli_remote/core/types/bloc_status.dart';
import 'package:tautulli_remote/core/types/graph_chart_type.dart';
import 'package:tautulli_remote/core/types/graph_type.dart';
import 'package:tautulli_remote/core/types/play_metric_type.dart';
import 'package:tautulli_remote/features/graphs/data/models/graph_model.dart';
import 'package:tautulli_remote/features/graphs/presentation/widgets/cupertino/cupertino_style_graph_card.dart';
import 'package:tautulli_remote/features/graphs/presentation/widgets/material/material_style_graph_card.dart';
import 'package:tautulli_remote/translations/locale_keys.g.dart';

const _type = GraphType.playsByDate;

void main() {
  setUpAll(() => EasyLocalization.logger.enableBuildModes = []);

  for (final material in [true, false]) {
    testWidgets('${material ? 'Material' : 'Cupertino'} graph card shows its failure and fits large text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      // Text that doesn't fit fails the test.
      Future<double> height(GraphModel graph) async {
        final list = Center(
          child: SizedBox(
            width: 200,
            child: ListView(
              children: [
                material
                    ? MaterialStyleGraphCard(
                        graphChartType: GraphChartType.line,
                        yAxis: PlayMetricType.plays,
                        graphType: _type,
                        graph: graph,
                      )
                    : CupertinoStyleGraphCard(
                        graphChartType: GraphChartType.line,
                        yAxis: PlayMetricType.plays,
                        graphType: _type,
                        graph: graph,
                      ),
              ],
            ),
          ),
        );
        await tester.pumpWidget(material ? MaterialApp(home: Scaffold(body: list)) : CupertinoApp(home: list));
        return tester.getSize(find.byType(material ? MaterialStyleGraphCard : CupertinoStyleGraphCard)).height;
      }

      final normal = await height(const GraphModel(graphType: _type, status: BlocStatus.success));
      final failed = await height(
        GraphModel(graphType: _type, status: BlocStatus.failure, failure: TimeoutFailure()),
      );
      expect(find.text(LocaleKeys.error_message_timeout), findsOneWidget);
      expect(find.text(LocaleKeys.error_suggestion_plex_connection), findsOneWidget);
      expect(failed, greaterThan(normal));
      expect(await height(const GraphModel(graphType: _type, status: BlocStatus.initial)), normal);
    });
  }
}
