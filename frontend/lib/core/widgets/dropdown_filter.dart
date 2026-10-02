import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'app_icon.dart';

enum DropdownFilterType { answer, admission }

enum DropdownFilterStatus { waiting, complete, cancelRequested }

class DropdownFilter extends StatelessWidget {
  const DropdownFilter({
    super.key,
    this.type = DropdownFilterType.answer,
    this.status = DropdownFilterStatus.waiting,
    this.selected = false,
    this.onTap,
  });

  final DropdownFilterType type;
  final DropdownFilterStatus status;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _label,
          textAlign: TextAlign.center,
          style: AppTextStyles.body12Medium.copyWith(color: AppColors.gray600),
        ),
        const SizedBox(width: 4),
        Transform.rotate(
          angle: selected ? math.pi : 0,
          child: AppIcon(
            name: AppIconName.arrowDown,
            size: 16,
            color: AppColors.gray500,
          ),
        ),
      ],
    );

    if (onTap == null) {
      return content;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: content,
    );
  }

  String get _label {
    return switch ((type, status)) {
      (DropdownFilterType.answer, DropdownFilterStatus.waiting) => '답변 대기',
      (DropdownFilterType.answer, DropdownFilterStatus.complete) => '답변 완료',
      (DropdownFilterType.answer, DropdownFilterStatus.cancelRequested) =>
        '취소 요청',
      (DropdownFilterType.admission, DropdownFilterStatus.waiting) => '승인 대기',
      (DropdownFilterType.admission, DropdownFilterStatus.complete) => '처리 완료',
      (DropdownFilterType.admission, DropdownFilterStatus.cancelRequested) =>
        '취소 요청',
    };
  }
}
