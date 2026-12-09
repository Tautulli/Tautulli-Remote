import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../../../core/helpers/time_helper.dart';
import '../../../../../core/widgets/base/sensitive_text.dart';
import '../../../../../core/widgets/base/statistic_duration_rich_text.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../data/models/user_table_model.dart';

class UserDetails extends StatelessWidget {
  final UserTableModel user;
  final bool showLastStreamed;
  final Color? textColor;

  const UserDetails({
    super.key,
    required this.user,
    this.showLastStreamed = true,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            state as SettingsSuccess;

            return Text(
              user.friendlyName ?? LocaleKeys.name_missing.tr(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ).sensitive();
          },
        ),
        if (showLastStreamed)
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: LocaleKeys.streamed_title.tr(),
                ),
                const TextSpan(
                  text: ' ',
                ),
                TextSpan(
                  text: user.lastSeen != null
                      ? TimeHelper.relativeTime(user.lastSeen, context.locale)
                      : LocaleKeys.never.tr(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w300,
                    fontSize: 13,
                  ),
                ),
              ],
              style: TextStyle(
                color: textColor,
              ),
            ),
            style: const TextStyle(fontSize: 14, height: 1.2),
          ),
        _playsAndDuration(context),
      ],
    );
  }

  Widget _playsAndDuration(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: LocaleKeys.plays_title.tr(),
                  ),
                  const TextSpan(
                    text: ' ',
                  ),
                  TextSpan(
                    text: user.plays.toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w300,
                      fontSize: 13,
                    ),
                  ),
                ],
                style: TextStyle(
                  color: textColor,
                ),
              ),
              style: const TextStyle(fontSize: 14, height: 1.2),
            ),
          ],
        ),
        const Gap(6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatisticDurationRichText(
                duration: Duration(seconds: user.duration ?? 0),
                textColor: textColor,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
