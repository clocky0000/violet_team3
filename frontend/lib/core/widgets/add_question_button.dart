import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum AddQuestionButtonState { normal, pressed, disabled }

class AddQuestionButton extends StatelessWidget {
  const AddQuestionButton({
    super.key,
    this.label = '질문 추가',
    this.state = AddQuestionButtonState.normal,
    this.width = 335,
    this.onTap,
  });

  final String label;
  final AddQuestionButtonState state;
  final double width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDisabled = state == AddQuestionButtonState.disabled;

    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: Container(
        width: width,
        height: 44,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: _backgroundColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              AppAssets.iconAddQuestion,
              width: 20,
              height: 20,
              colorFilter: ColorFilter.mode(_contentColor, BlendMode.srcIn),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTextStyles.body12Medium.copyWith(color: _contentColor),
            ),
          ],
        ),
      ),
    );
  }

  Color get _backgroundColor {
    return switch (state) {
      AddQuestionButtonState.normal => AppColors.coolGray200,
      AddQuestionButtonState.pressed => AppColors.coolGray500,
      AddQuestionButtonState.disabled => AppColors.gray200,
    };
  }

  Color get _contentColor {
    return switch (state) {
      AddQuestionButtonState.normal => AppColors.gray600,
      AddQuestionButtonState.pressed => AppColors.gray600,
      AddQuestionButtonState.disabled => AppColors.gray300,
    };
  }
}
