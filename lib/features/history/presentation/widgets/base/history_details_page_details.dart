import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/helpers/ip_address_helper.dart';
import '../../../../../core/helpers/time_helper.dart';
import '../../../../../core/types/bloc_status.dart';
import '../../../../../core/widgets/base/details_item_column.dart';
import '../../../../../core/widgets/base/details_item_row.dart';
import '../../../../../core/widgets/base/sensitive_text.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../../../geo_ip/data/models/geo_ip_model.dart';
import '../../../../geo_ip/presentation/bloc/geo_ip_bloc.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../data/models/history_model.dart';
import 'stream_data_details.dart';

class HistoryDetailsPageDetails extends StatefulWidget {
  final ServerModel server;
  final HistoryModel history;
  final Color titleColor;
  final Widget loadingIndicator;

  static const titleKeys = [
    LocaleKeys.user_title,
    LocaleKeys.platform_title,
    LocaleKeys.product_title,
    LocaleKeys.player_title,
    LocaleKeys.ip_address_title,
    LocaleKeys.location_title,
    LocaleKeys.date_title,
    LocaleKeys.started_title,
    LocaleKeys.stopped_title,
    LocaleKeys.paused_title,
    LocaleKeys.duration_title,
    LocaleKeys.progress_title,
  ];

  /// Every title either History details tab can show, so both tabs line up.
  static List<String> tabTitles() => [
    for (final key in [...titleKeys, ...StreamDataDetails.titleKeys]) key.tr(),
  ];

  const HistoryDetailsPageDetails({
    super.key,
    required this.server,
    required this.history,
    required this.titleColor,
    required this.loadingIndicator,
  });

  @override
  State<HistoryDetailsPageDetails> createState() => _HistoryDetailsPageDetailsState();
}

class _HistoryDetailsPageDetailsState extends State<HistoryDetailsPageDetails> {
  @override
  void initState() {
    super.initState();

    if (widget.history.ipAddress != null) {
      context.read<GeoIpBloc>().add(
        GeoIpFetched(server: widget.server, ipAddress: widget.history.ipAddress!),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settingsState) {
        settingsState as SettingsSuccess;

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: DetailsItemColumn(
            alignWith: HistoryDetailsPageDetails.tabTitles(),
            children: [
              DetailsItemRow(
                title: LocaleKeys.user_title.tr(),
                item: Text(widget.history.friendlyName ?? '').sensitive(),
                titleColor: widget.titleColor,
              ),
              DetailsItemRow(
                title: LocaleKeys.platform_title.tr(),
                item: Text(widget.history.platform ?? ''),
                titleColor: widget.titleColor,
              ),
              DetailsItemRow(
                title: LocaleKeys.product_title.tr(),
                item: Text(widget.history.product ?? ''),
                titleColor: widget.titleColor,
              ),
              DetailsItemRow(
                title: LocaleKeys.player_title.tr(),
                item: Text(widget.history.player ?? ''),
                titleColor: widget.titleColor,
              ),
              DetailsItemRow(
                title: LocaleKeys.ip_address_title.tr(),
                item: Text(widget.history.ipAddress ?? '').sensitive(),
                titleColor: widget.titleColor,
              ),
              if (widget.history.ipAddress != null && IpAddressHelper.isPublic(widget.history.ipAddress!))
                DetailsItemRow(
                  title: LocaleKeys.location_title.tr(),
                  item: BlocBuilder<GeoIpBloc, GeoIpState>(
                    builder: (context, geoIpState) {
                      final GeoIpModel? geoIpItem = geoIpState.geoIpMap[widget.history.ipAddress];
                      final String? city = geoIpItem?.city;
                      final String? region = geoIpItem?.region;
                      final String? code = geoIpItem?.code;

                      if (geoIpState.status == BlocStatus.success) {
                        return Text('$city, $region $code').sensitive();
                      } else if (geoIpState.status == BlocStatus.failure) {
                        return const Text(LocaleKeys.location_lookup_failed_message).tr();
                      } else {
                        return widget.loadingIndicator;
                      }
                    },
                  ),
                  titleColor: widget.titleColor,
                ),
              const Gap(8),
              if (widget.history.date != null)
                DetailsItemRow(
                  title: LocaleKeys.date_title.tr(),
                  item: Text(
                    TimeHelper.cleanDateTime(
                      widget.history.date!,
                      dateFormat: settingsState.appSettings.activeServer.dateFormat,
                      dateOnly: true,
                    ),
                  ),
                  titleColor: widget.titleColor,
                ),
              if (widget.history.started != null)
                DetailsItemRow(
                  title: LocaleKeys.started_title.tr(),
                  item: Text(
                    TimeHelper.cleanDateTime(
                      widget.history.started!,
                      timeFormat: settingsState.appSettings.activeServer.timeFormat,
                      timeOnly: true,
                    ),
                  ),
                  titleColor: widget.titleColor,
                ),
              if (widget.history.stopped != null)
                DetailsItemRow(
                  title: LocaleKeys.stopped_title.tr(),
                  item: Text(
                    TimeHelper.cleanDateTime(
                      widget.history.stopped!,
                      timeFormat: settingsState.appSettings.activeServer.timeFormat,
                      timeOnly: true,
                    ),
                  ),
                  titleColor: widget.titleColor,
                ),
              if (widget.history.pausedCounter != null)
                DetailsItemRow(
                  title: LocaleKeys.paused_title.tr(),
                  item: Text(TimeHelper.simple(widget.history.pausedCounter!, context.locale)),
                  titleColor: widget.titleColor,
                ),
              if (widget.history.duration != null)
                DetailsItemRow(
                  title: LocaleKeys.duration_title.tr(),
                  item: Text(TimeHelper.simple(widget.history.duration!, context.locale)),
                  titleColor: widget.titleColor,
                ),
              DetailsItemRow(
                title: LocaleKeys.progress_title.tr(),
                item: Text('${widget.history.percentComplete}%'),
                titleColor: widget.titleColor,
              ),
            ],
          ),
        );
      },
    );
  }
}
