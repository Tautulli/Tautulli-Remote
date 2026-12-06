import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/material/material_style_notice_card.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../bloc/wizard_bloc.dart';
import 'buttons/material_style_wizard_finish_button.dart';
import 'buttons/material_style_wizard_previous_button.dart';
import 'material_style_wizard_stepper.dart';

class MaterialStyleWizardClosing extends StatelessWidget {
  const MaterialStyleWizardClosing({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return Expanded(
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const Text(
                    LocaleKeys.wizard_closing_title,
                    style: TextStyle(
                      fontSize: 18,
                    ),
                  ).tr(),
                  const Gap(8),
                  MaterialStyleNoticeCard(
                    leading: FaIcon(
                      FontAwesomeIcons.bullhorn,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    title: LocaleKeys.wizard_closing_announcements.tr(),
                  ),
                  const Gap(8),
                  MaterialStyleNoticeCard(
                    leading: FaIcon(
                      FontAwesomeIcons.solidHandshake,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    title: LocaleKeys.wizard_closing_support.tr(),
                  ),
                  BlocBuilder<WizardBloc, WizardState>(
                    builder: (context, state) {
                      state as WizardInitial;

                      if (state.notificationsAllowed) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Gap(8),
                            MaterialStyleNoticeCard(
                              leading: FaIcon(
                                FontAwesomeIcons.solidBell,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              title: LocaleKeys.wizard_closing_notifications.tr(),
                            ),
                          ],
                        );
                      }
                      return const SizedBox(height: 0, width: 0);
                    },
                  ),
                  const Gap(8),
                  MaterialStyleNoticeCard(
                    leading: FaIcon(
                      FontAwesomeIcons.brush,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    title: LocaleKeys.wizard_closing_styles.tr(),
                  ),
                  const Gap(8),
                  MaterialStyleNoticeCard(
                    leading: FaIcon(
                      FontAwesomeIcons.language,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    title: LocaleKeys.wizard_closing_translate.tr(),
                  ),
                ],
              ),
            ),
          ),
          const MaterialStyleWizardStepper(
            leftAction: MaterialStyleWizardPreviousButton(),
            rightAction: MaterialStyleWizardFinishButton(),
          ),
        ],
      ),
    );
  }
}
