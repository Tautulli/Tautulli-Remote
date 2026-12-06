import 'package:cupertino_ui/cupertino_ui.dart';

import '../base/wizard_stepper_dots.dart';

class CupertinoStyleWizardStepper extends StatelessWidget {
  final int stepCount;
  final int activeStep;

  const CupertinoStyleWizardStepper({
    super.key,
    required this.stepCount,
    required this.activeStep,
  });

  @override
  Widget build(BuildContext context) {
    return WizardStepperDots(
      stepCount: stepCount,
      activeStep: activeStep,
      activeColor: CupertinoTheme.of(context).primaryColor,
    );
  }
}
