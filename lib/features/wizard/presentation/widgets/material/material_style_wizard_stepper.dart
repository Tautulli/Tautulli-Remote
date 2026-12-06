import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../bloc/wizard_bloc.dart';
import '../base/wizard_stepper_dots.dart';

class MaterialStyleWizardStepper extends StatelessWidget {
  final Widget leftAction;
  final Widget rightAction;

  const MaterialStyleWizardStepper({
    super.key,
    required this.leftAction,
    required this.rightAction,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WizardBloc, WizardState>(
      builder: (context, state) {
        state as WizardInitial;

        return Padding(
          padding: const EdgeInsets.only(
            top: 8,
            left: 8,
            right: 8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              leftAction,
              WizardStepperDots(
                stepCount: state.stepCount,
                activeStep: state.activeStep,
                activeColor: Theme.of(context).colorScheme.primary,
              ),
              rightAction,
            ],
          ),
        );
      },
    );
  }
}
