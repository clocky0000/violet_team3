import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class NumberBadge extends StatelessWidget {
  const NumberBadge({super.key, this.number = 1});

  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 24,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: AppColors.primary200,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        number.toString().padLeft(2, '0'),
        maxLines: 1,
        textAlign: TextAlign.center,
        style: AppTextStyles.body12SemiBold.copyWith(
          color: AppColors.primary500,
        ),
      ),
    );
  }
}
