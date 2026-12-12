import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/helpers/time_helper.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../data/models/activity_model.dart';

class TimeLeft extends StatelessWidget {
  final ActivityModel activity;

  const TimeLeft({
    super.key,
    required this.activity,
  });

  @override
  Widget build(BuildContext context) {
    if (activity.live == true && activity.channelCallSign != null) {
      return Text(activity.channelCallSign!);
    }

    final autoRefresh = context.select<SettingsBloc, bool>((bloc) {
      final state = bloc.state;
      return state is SettingsSuccess && state.appSettings.refreshRate > 0;
    });

    if (activity.timeRemaining case final timeRemaining?) {
      return Text(
        LocaleKeys.time_left_format.tr(
          args: [
            autoRefresh ? TimeHelper.hourMinSec(timeRemaining) : TimeHelper.timeLeft(timeRemaining, context.locale),
          ],
        ),
      );
    }

    return const SizedBox();
  }
}
