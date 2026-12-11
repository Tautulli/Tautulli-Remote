import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/helpers/string_helper.dart';
import '../../../../../core/types/bloc_status.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../../data/models/history_model.dart';
import '../../bloc/stream_data_bloc.dart';
import 'history_details_page_details.dart';
import 'stream_data_details.dart';

class HistoryDetailsPageStream extends StatelessWidget {
  final HistoryModel history;
  final Color titleColor;
  final Widget loadingIndicator;
  final Widget Function(String message, String? suggestion) failureBuilder;

  const HistoryDetailsPageStream({
    super.key,
    required this.history,
    required this.titleColor,
    required this.loadingIndicator,
    required this.failureBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StreamDataBloc, StreamDataState>(
      builder: (context, state) {
        if (state.status == BlocStatus.failure) {
          return failureBuilder(state.message ?? LocaleKeys.error_message_generic.tr(), state.suggestion);
        }

        final streamData = state.streamData;
        if (streamData == null) return loadingIndicator;

        return StreamDataDetails(
          streamData: streamData,
          mediaType: history.mediaType,
          streamDecision: StringHelper.mapStreamDecisionToString(history.transcodeDecision),
          titleColor: titleColor,
          alignWith: HistoryDetailsPageDetails.tabTitles(),
        );
      },
    );
  }
}
