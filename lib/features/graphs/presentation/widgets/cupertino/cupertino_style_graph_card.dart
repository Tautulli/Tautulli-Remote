import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/helpers/failure_helper.dart';
import '../../../../../core/helpers/theme_helper.dart';
import '../../../../../core/types/bloc_status.dart';
import '../../../../../core/types/graph_chart_type.dart';
import '../../../../../core/types/graph_type.dart';
import '../../../../../core/types/play_metric_type.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_card.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../../data/models/graph_model.dart';
import '../../../data/models/graph_series_data_model.dart';
import '../base/bar_chart_graph.dart';
import '../base/graph_card_legend.dart';
import '../base/line_chart_graph.dart';

class CupertinoStyleGraphCard extends StatelessWidget {
  final GraphChartType graphChartType;
  final PlayMetricType yAxis;
  final GraphType graphType;
  final GraphModel graph;
  final bool? isVertical;

  const CupertinoStyleGraphCard({
    super.key,
    required this.graphChartType,
    required this.yAxis,
    required this.graphType,
    required this.graph,
    this.isVertical,
  });

  @override
  Widget build(BuildContext context) {
    // Make sure the seriesDataModel contains data > 0 so the graphs can display.
    bool containsData = false;
    if (graph.graphDataModel != null) {
      for (GraphSeriesDataModel seriesDataModel in graph.graphDataModel!.seriesDataList) {
        if (seriesDataModel.seriesData.isNotEmpty && seriesDataModel.seriesData.reduce(max) > 0) {
          containsData = true;
          break;
        }
      }
    }

    return CupertinoStyleCard(
      showLoading: graph.status == BlocStatus.initial,
      child: ConstrainedBox(
        // Only an error may need more room than a chart.
        constraints: BoxConstraints(
          minHeight: 275,
          maxHeight: graph.status == BlocStatus.failure ? double.infinity : 275,
        ),
        child: Builder(
          builder: (context) {
            if (graph.status == BlocStatus.failure) {
              final failure = graph.failure ?? GenericFailure();

              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      FailureHelper.mapFailureToMessage(failure),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      FailureHelper.mapFailureToSuggestion(failure),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            if (graph.graphDataModel == null && graph.status != BlocStatus.initial) {
              return Center(
                child: const Text(LocaleKeys.no_data).tr(),
              );
            }

            return Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 16, 8, 16),
                    child: Builder(
                      builder: (context) {
                        if (graph.graphDataModel != null) {
                          if (containsData == true) {
                            switch (graphChartType) {
                              case (GraphChartType.line):
                                return LineChartGraph(
                                  yAxis: yAxis,
                                  graphData: graph.graphDataModel!,
                                  horizontalLineColor: ThemeHelper.cupertinoChartLineColor,
                                  verticalLineColor: ThemeHelper.cupertinoChartLineColor,
                                );
                              case (GraphChartType.bar):
                                return BarChartGraph(
                                  yAxis: yAxis,
                                  graphType: graphType,
                                  graphData: graph.graphDataModel!,
                                  isVertical: isVertical,
                                  horizontalLineColor: ThemeHelper.cupertinoChartLineColor,
                                  verticalLineColor: CupertinoColors.white,
                                );
                            }
                          } else {
                            return Center(
                              child: const Text(LocaleKeys.no_data).tr(),
                            );
                          }
                        }

                        return const SizedBox(height: 0, width: 0);
                      },
                    ),
                  ),
                ),
                if (graph.graphDataModel != null && containsData)
                  GraphCardLegend(
                    graphData: graph.graphDataModel!,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
