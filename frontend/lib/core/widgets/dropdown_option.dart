import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'app_icon.dart';

enum DropdownOptionType { day, week }

class DropdownOption extends StatelessWidget {
  const DropdownOption({
    super.key,
    this.type = DropdownOptionType.day,
    this.selected = false,
    this.onTap,
  });

  final DropdownOptionType type;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: selected ? AppColors.coolGray500 : AppColors.coolGray200,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _label,
            textAlign: TextAlign.center,
            style: AppTextStyles.title14Medium.copyWith(
              color: selected ? AppColors.gray800 : AppColors.gray600,
            ),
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
      ),
    );

    if (onTap == null) {
      return content;
    }

    return GestureDetector(onTap: onTap, child: content);
  }

  String get _label {
    return switch (type) {
      DropdownOptionType.day => '일',
      DropdownOptionType.week => '주',
    };
  }
}
