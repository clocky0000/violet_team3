import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_text_styles.dart';
import 'dropdown_option.dart';

class DropdownOptionList extends StatelessWidget {
  const DropdownOptionList({
    super.key,
    this.selectedType = DropdownOptionType.day,
    this.onChanged,
  });

  final DropdownOptionType selectedType;
  final ValueChanged<DropdownOptionType>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 49,
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.baseWhite,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.coolGray200),
        boxShadow: const [AppShadows.floating],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _DropdownListItem(
            label: '일',
            selected: selectedType == DropdownOptionType.day,
            onTap: () => onChanged?.call(DropdownOptionType.day),
          ),
          _DropdownListItem(
            label: '주',
            selected: selectedType == DropdownOptionType.week,
            onTap: () => onChanged?.call(DropdownOptionType.week),
          ),
        ],
      ),
    );
  }
}

class _DropdownListItem extends StatelessWidget {
  const _DropdownListItem({
    required this.label,
    required this.selected,
    this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = SizedBox(
      height: 27,
      child: Center(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style:
              (selected
                      ? AppTextStyles.title14Medium
                      : AppTextStyles.title14Regular)
                  .copyWith(
                    color: selected ? AppColors.primary500 : AppColors.gray300,
                  ),
        ),
      ),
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
}
