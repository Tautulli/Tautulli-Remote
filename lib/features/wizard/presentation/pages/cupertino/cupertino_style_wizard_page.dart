import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../../../core/pages/cupertino/cupertino_style_status_page.dart';
import '../../../../../core/types/wizard_skip_type.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_page_scaffold.dart';
import '../../../../../core/widgets/base/tautulli_logo_title.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../bloc/wizard_bloc.dart';
import '../../widgets/cupertino/buttons/cupertino_style_wizard_back_button.dart';
import '../../widgets/cupertino/buttons/cupertino_style_wizard_finish_button.dart';
import '../../widgets/cupertino/buttons/cupertino_style_wizard_next_button.dart';
import '../../widgets/cupertino/buttons/cupertino_style_wizard_quit_button.dart';
import '../../widgets/cupertino/buttons/cupertino_style_wizard_skip_button.dart';
import '../../widgets/cupertino/cupertino_style_wizard_accessibility.dart';
import '../../widgets/cupertino/cupertino_style_wizard_appearance.dart';
import '../../widgets/cupertino/cupertino_style_wizard_closing.dart';
import '../../widgets/cupertino/cupertino_style_wizard_notifications.dart';
import '../../widgets/cupertino/cupertino_style_wizard_servers.dart';
import '../../widgets/cupertino/cupertino_style_wizard_stepper.dart';

// Ignoring const as consts prevents the wizard from changing when the language is changed
// ignore_for_file: prefer_const_constructors

class CupertinoStyleWizardPage extends StatelessWidget {
  const CupertinoStyleWizardPage({super.key});

  static const routeName = '/wizard';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => WizardBloc(),
      child: CupertinoStyleWizardView(),
    );
  }
}

class CupertinoStyleWizardView extends StatefulWidget {
  const CupertinoStyleWizardView({super.key});

  @override
  State<CupertinoStyleWizardView> createState() => _CupertinoStyleWizardViewState();
}

class _CupertinoStyleWizardViewState extends State<CupertinoStyleWizardView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return BlocBuilder<WizardBloc, WizardState>(
      builder: (context, wizardState) {
        context.locale; // Ensures bloc updates when locale is changed
        wizardState as WizardInitial;

        return CupertinoStylePageScaffold(
          showBackButton: false,
          leading: _WizardLeftIosAction(activeStep: wizardState.activeStep),
          middle: CupertinoStyleWizardStepper(
            stepCount: wizardState.stepCount,
            activeStep: wizardState.activeStep,
          ),
          trailing: _WizardRightIosAction(
            activeStep: wizardState.activeStep,
            stepCount: wizardState.stepCount,
            serversSkipped: wizardState.serversSkipped,
            notificationsSkipped: wizardState.notificationsSkipped,
            notificationsAllowed: wizardState.notificationsAllowed,
          ),
          child: CupertinoScrollbar(
            controller: _scrollController,
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const TautulliLogoTitle(),
                    const Gap(16),
                    Builder(
                      builder: (context) {
                        switch (wizardState.activeStep) {
                          case 0:
                            return CupertinoStyleWizardServers();
                          case 1:
                            return CupertinoStyleWizardNotifications();
                          case 2:
                            return CupertinoStyleWizardAppearance();
                          case 3:
                            return CupertinoStyleWizardAccessibility();
                          case 4:
                            return CupertinoStyleWizardClosing();
                          default:
                            return Container(
                              color: CupertinoTheme.of(context).scaffoldBackgroundColor,
                              child: CupertinoStyleStatusPage(
                                message: LocaleKeys.wizard_error_title.tr(),
                                suggestion: LocaleKeys.wizard_error_suggestion.tr(),
                                action: CupertinoButton.filled(
                                  child: const Text(LocaleKeys.exit_title).tr(),
                                  onPressed: () {
                                    context.read<SettingsBloc>().add(const SettingsUpdateWizardComplete(true));
                                    CupertinoSheetRoute.popSheet(context);
                                  },
                                ),
                              ),
                            );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WizardLeftIosAction extends StatelessWidget {
  final int activeStep;

  const _WizardLeftIosAction({
    required this.activeStep,
  });

  @override
  Widget build(BuildContext context) {
    if (activeStep == 0) {
      return const CupertinoStyleWizardQuitButton();
    }

    return const CupertinoStyleWizardBackButton();
  }
}

class _WizardRightIosAction extends StatelessWidget {
  final int activeStep;
  final int stepCount;
  final bool serversSkipped;
  final bool notificationsSkipped;
  final bool notificationsAllowed;

  const _WizardRightIosAction({
    required this.activeStep,
    required this.stepCount,
    required this.serversSkipped,
    required this.notificationsSkipped,
    required this.notificationsAllowed,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settingsState) {
        settingsState as SettingsSuccess;

        if (activeStep == 0 && (settingsState.serverList.isEmpty && !serversSkipped)) {
          return const CupertinoStyleWizardSkipButton(wizardSkipType: WizardSkipType.servers);
        } else if (activeStep == 1 && !(notificationsSkipped || notificationsAllowed)) {
          return const CupertinoStyleWizardSkipButton(wizardSkipType: WizardSkipType.notifications);
        } else if (activeStep == stepCount - 1) {
          return const CupertinoStyleWizardFinishButton();
        }

        return const CupertinoStyleWizardNextButton();
      },
    );
  }
}
