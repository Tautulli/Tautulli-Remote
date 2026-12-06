import 'package:flutter/widgets.dart';

class WizardStepperDots extends StatelessWidget {
  final int stepCount;
  final int activeStep;
  final Color activeColor;

  const WizardStepperDots({
    super.key,
    required this.stepCount,
    required this.activeStep,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        for (int step = 0; step < stepCount; step++)
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: step == activeStep ? activeColor : const Color(0xFF9E9E9E),
            ),
          ),
      ],
    );
  }
}
