import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/types/graph_chart_type.dart';
import '../../../../../core/types/graph_type.dart';
import '../../../../../core/types/play_metric_type.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../bloc/graphs_bloc.dart';
import 'material_style_graph_heading.dart';
import 'material_style_graph_card.dart';

class MaterialStylePlayTotalsGraphsTab extends StatelessWidget {
  const MaterialStylePlayTotalsGraphsTab({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return BlocBuilder<GraphsBloc, GraphsState>(
      builder: (context, state) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(8, 8, 8, 8 + MediaQuery.paddingOf(context).bottom),
          children: [
            MaterialStyleGraphHeading(
              text: state.yAxis == PlayMetricType.plays
                  ? LocaleKeys.total_play_count_for_last_12_months_title.tr()
                  : LocaleKeys.total_play_time_for_last_12_months_title.tr(),
              color: Theme.of(context).colorScheme.onSurface,
            ),
            MaterialStyleGraphCard(
              graphChartType: GraphChartType.bar,
              yAxis: state.yAxis,
              graphType: GraphType.playsPerMonth,
              graph: state.graphs[GraphType.playsPerMonth]!,
            ),
          ],
        );
      },
    );
  }
}
