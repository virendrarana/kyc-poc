import 'package:flutter/material.dart';

class KycStepIndicator extends StatelessWidget {
  const KycStepIndicator({
    super.key,
    required this.currentStep,
    required this.primaryColor,
    required this.accentColor,
    this.totalSteps = 5,
  });

  /// 0-based index of current step: 0..(totalSteps-1)
  final int currentStep;
  final int totalSteps;
  final Color primaryColor;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    // For this POC:
    // - 5 steps:   Details → Document → Photo → OTP → Result
    // - 6 steps:   Details → Document → Photo → Liveliness → OTP → Result
    final List<String> labels;
    if (totalSteps == 5) {
      labels = <String>[
        'Details',
        'Document',
        'Photo',
        'OTP',
        'Result',
      ];
    } else if (totalSteps == 6) {
      labels = <String>[
        'Details',     // 0
        'Document',    // 1
        'Photo',       // 2
        'Liveliness',  // 3
        'OTP',         // 4
        'Result',      // 5
      ];
    } else {
      labels = List<String>.generate(
        totalSteps,
            (int i) => 'Step ${i + 1}',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: List<Widget>.generate(totalSteps, (int index) {
            final bool isCompleted = index < currentStep;
            final bool isCurrent = index == currentStep;

            final Color circleColor = isCurrent
                ? primaryColor
                : isCompleted
                ? accentColor
                : Colors.grey.shade300;

            final Color borderColor = isCurrent || isCompleted
                ? circleColor
                : Colors.grey.shade400;

            return Expanded(
              child: Row(
                children: <Widget>[
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCurrent ? circleColor : Colors.white,
                      border: Border.all(
                        color: borderColor,
                        width: 2,
                      ),
                    ),
                    child: isCompleted
                        ? Icon(
                      Icons.check,
                      size: 14,
                      color: Colors.white,
                    )
                        : isCurrent
                        ? Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: circleColor,
                      ),
                    )
                        : const SizedBox.shrink(),
                  ),
                  if (index != totalSteps - 1)
                    Expanded(
                      child: Container(
                        height: 2,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        color: index < currentStep
                            ? accentColor
                            : Colors.grey.shade300,
                      ),
                    ),
                ],
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        Row(
          children: List<Widget>.generate(totalSteps, (int index) {
            final bool isCurrent = index == currentStep;
            return Expanded(
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight:
                    isCurrent ? FontWeight.w600 : FontWeight.w400,
                    color:
                    isCurrent ? primaryColor : Colors.grey.shade600,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
