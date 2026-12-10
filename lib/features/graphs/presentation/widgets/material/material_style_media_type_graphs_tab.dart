import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/types/graph_chart_type.dart';
import '../../../../../core/types/graph_type.dart';
import '../../../../../core/types/play_metric_type.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../bloc/graphs_bloc.dart';
import 'material_style_graph_heading.dart';
import 'material_style_graph_card.dart';

class MaterialStyleMediaTypeGraphsTab extends StatelessWidget {
  const MaterialStyleMediaTypeGraphsTab({super.key});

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
                  ? LocaleKeys.daily_play_count_by_media_type_title.tr()
                  : LocaleKeys.daily_play_time_by_media_type_title.tr(),
              color: Theme.of(context).colorScheme.onSurface,
            ),
            MaterialStyleGraphCard(
              graphChartType: GraphChartType.line,
              yAxis: state.yAxis,
              graphType: GraphType.playsByDate,
              graph: state.graphs[GraphType.playsByDate]!,
            ),
            const Gap(18),
            MaterialStyleGraphHeading(
              text: state.yAxis == PlayMetricType.plays
                  ? LocaleKeys.play_count_by_day_of_the_week.tr()
                  : LocaleKeys.play_time_by_day_of_the_week.tr(),
              color: Theme.of(context).colorScheme.onSurface,
            ),
            MaterialStyleGraphCard(
              graphChartType: GraphChartType.bar,
              yAxis: state.yAxis,
              graphType: GraphType.playsByDayOfWeek,
              graph: state.graphs[GraphType.playsByDayOfWeek]!,
            ),
            const Gap(18),
            MaterialStyleGraphHeading(
              text: state.yAxis == PlayMetricType.plays
                  ? LocaleKeys.play_count_by_hour_of_the_day.tr()
                  : LocaleKeys.play_time_by_hour_of_the_day.tr(),
              color: Theme.of(context).colorScheme.onSurface,
            ),
            MaterialStyleGraphCard(
              graphChartType: GraphChartType.bar,
              yAxis: state.yAxis,
              graphType: GraphType.playsByHourOfDay,
              graph: state.graphs[GraphType.playsByHourOfDay]!,
              isVertical: true,
            ),
            const Gap(18),
            MaterialStyleGraphHeading(
              text: state.yAxis == PlayMetricType.plays
                  ? LocaleKeys.play_count_by_top_10_platforms.tr()
                  : LocaleKeys.play_time_by_top_10_platforms.tr(),
              color: Theme.of(context).colorScheme.onSurface,
            ),
            MaterialStyleGraphCard(
              graphChartType: GraphChartType.bar,
              yAxis: state.yAxis,
              graphType: GraphType.playsByTop10Platforms,
              graph: state.graphs[GraphType.playsByTop10Platforms]!,
            ),
            const Gap(18),
            MaterialStyleGraphHeading(
              text: state.yAxis == PlayMetricType.plays
                  ? LocaleKeys.play_count_by_top_10_users.tr()
                  : LocaleKeys.play_time_by_top_10_users.tr(),
              color: Theme.of(context).colorScheme.onSurface,
            ),
            MaterialStyleGraphCard(
              graphChartType: GraphChartType.bar,
              yAxis: state.yAxis,
              graphType: GraphType.playsByTop10Users,
              graph: state.graphs[GraphType.playsByTop10Users]!,
            ),
          ],
        );
      },
    );
  }
}
