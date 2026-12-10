import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/helpers/icon_helper.dart';
import '../../../../../core/helpers/time_helper.dart';
import '../../../../../core/types/media_type.dart';
import '../../../../../core/widgets/base/media_type_icon.dart';
import '../../../../../core/widgets/base/sensitive_text.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../data/models/history_model.dart';
import 'history_details_item_details_row.dart';
import 'history_details_subtitle_row.dart';
import 'history_details_title_row.dart';

class HistoryCardDetails extends StatelessWidget {
  final HistoryModel history;
  final Color iconColor;
  final Widget archivedIcon;
  final bool showUser;

  const HistoryCardDetails({
    super.key,
    required this.history,
    required this.iconColor,
    required this.archivedIcon,
    this.showUser = true,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return BlocBuilder<SettingsBloc, SettingsState>(
      buildWhen: (previous, current) {
        if (previous is SettingsSuccess && current is SettingsSuccess) {
          return previous.appSettings.activeServer.dateFormat != current.appSettings.activeServer.dateFormat ||
              previous.appSettings.activeServer.timeFormat != current.appSettings.activeServer.timeFormat;
        }
        return true;
      },
      builder: (context, state) {
        state as SettingsSuccess;

        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showUser)
                    Text(
                      history.fullTitle ?? '',
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (!showUser)
                    HistoryDetailsTitleRow(
                      history: history,
                      fontSize: 16,
                      maxLines: history.mediaType == MediaType.movie ? 2 : 1,
                    ),
                  if (!showUser && history.mediaType != MediaType.movie)
                    HistoryDetailsSubtitleRow(
                      history,
                      maxLines: 1,
                      fontSize: 16,
                    ),
                  if (showUser)
                    HistoryDetailsItemDetailsRow(
                      history,
                      dateFormat: state.appSettings.activeServer.dateFormat,
                    ),
                  if (showUser)
                    Text(
                      history.friendlyName ?? '',
                      overflow: TextOverflow.ellipsis,
                    ).sensitive(),
                  if (!showUser)
                    HistoryDetailsItemDetailsRow(
                      history,
                      dateFormat: state.appSettings.activeServer.dateFormat,
                      fontSize: 16,
                    ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (history.stopped != null)
                  Text(
                    TimeHelper.cleanDateTime(
                      history.stopped!,
                      dateFormat: state.appSettings.activeServer.dateFormat,
                      timeFormat: state.appSettings.activeServer.timeFormat,
                    ),
                    style: TextStyle(fontSize: !showUser ? 16 : null),
                  ),
                Row(
                  children: [
                    if (history.userIsArchived == true || history.libraryIsArchived == true) ...[
                      Semantics(
                        label: LocaleKeys.archived.tr(),
                        child: archivedIcon,
                      ),
                      const SizedBox(width: 5),
                    ],
                    MediaTypeIcon(
                      mediaType: history.mediaType,
                      iconColor: iconColor,
                    ),
                    const SizedBox(width: 5),
                    IconHelper.mapWatchedStatusToIcon(
                      color: iconColor,
                      watchedStatus: history.watchedStatus,
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
