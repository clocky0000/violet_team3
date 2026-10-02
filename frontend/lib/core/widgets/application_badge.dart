import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum ApplicationType { time, question }

class ApplicationBadge extends StatelessWidget {
  const ApplicationBadge({
    super.key,
    this.type = ApplicationType.time,
    this.compact = false,
  });

  final ApplicationType type;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isQuestion = type == ApplicationType.question;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isQuestion ? AppColors.baseWhite : AppColors.primary500,
        borderRadius: BorderRadius.circular(4),
        border: isQuestion ? Border.all(color: AppColors.primary500) : null,
      ),
      child: Text(
        isQuestion ? '질문제' : '시간제',
        textAlign: TextAlign.center,
        style:
            (compact
                    ? AppTextStyles.caption10SemiBold
                    : AppTextStyles.body12SemiBold)
                .copyWith(
                  color: isQuestion
                      ? AppColors.primary500
                      : AppColors.baseWhite,
                ),
      ),
    );
  }
}
