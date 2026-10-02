import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class BookingProgressBar extends StatelessWidget {
  const BookingProgressBar({
    super.key,
    this.currentStep = 1,
    this.totalSteps = 4,
    this.width = double.infinity,
  }) : assert(totalSteps > 0);

  final int currentStep;
  final int totalSteps;
  final double width;

  double get _progress {
    final clampedStep = currentStep.clamp(1, totalSteps);
    return clampedStep / totalSteps;
  }

  @override
  Widget build(BuildContext context) {
    final clampedStep = currentStep.clamp(1, totalSteps);

    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: width,
            height: 4,
            child: Stack(
              children: [
                Container(
                  width: width,
                  height: 4,
                  color: AppColors.coolGray200,
                ),
                FractionallySizedBox(
                  widthFactor: _progress,
                  child: Container(height: 4, color: AppColors.primary500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: RichText(
              text: TextSpan(
                style: AppTextStyles.body12Medium.copyWith(
                  color: AppColors.gray300,
                ),
                children: [
                  TextSpan(
                    text: '$clampedStep',
                    style: AppTextStyles.body12SemiBold.copyWith(
                      color: AppColors.primary500,
                    ),
                  ),
                  TextSpan(text: ' / $totalSteps'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
