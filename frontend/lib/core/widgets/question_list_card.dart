import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'number_badge.dart';
import 'state_badge.dart';

enum QuestionListCardState { normal, pressed, cancel }

class QuestionListCard extends StatelessWidget {
  const QuestionListCard({
    super.key,
    this.number = 1,
    this.name = '',
    this.questionCount = 0,
    this.state = QuestionListCardState.normal,
    this.width = 335,
    this.onTap,
  });

  final int number;
  final String name;
  final int questionCount;
  final QuestionListCardState state;
  final double width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isPressed = state == QuestionListCardState.pressed;
    final isCancel = state == QuestionListCardState.cancel;
    final content = Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isPressed ? AppColors.coolGray200 : AppColors.coolGray50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              NumberBadge(number: number),
              const SizedBox(width: 10),
              SizedBox(
                width: 42,
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title14SemiBold.copyWith(
                    color: AppColors.gray800,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  '질문 $questionCount개',
                  maxLines: 1,
                  style: AppTextStyles.body12Regular.copyWith(
                    color: AppColors.gray400,
                  ),
                ),
              ),

              const SizedBox(width: 10),
              SvgPicture.asset(
                AppAssets.iconChevronForward,
                width: 12,
                height: 12,
                colorFilter: const ColorFilter.mode(
                  AppColors.gray500,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
          if (isCancel) ...[
            const SizedBox(height: 8),
            const Align(
              alignment: Alignment.centerRight,
              child: StateBadge(status: ReservationStatus.cancelRequested),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) {
      return content;
    }

    return GestureDetector(onTap: onTap, child: content);
  }
}
