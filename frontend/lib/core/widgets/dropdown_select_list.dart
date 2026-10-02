import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_text_styles.dart';

class DropdownSelectList extends StatelessWidget {
  const DropdownSelectList({
    super.key,
    this.options = const ['인스타그램', '스레드', '카카오채널', '유튜브', '네이버블로그'],
    this.selectedIndex,
    this.width = 335,
    this.onChanged,
  });

  final List<String> options;
  final int? selectedIndex;
  final double width;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final safeOptions = options.isEmpty
        ? const ['인스타그램', '스레드', '카카오채널', '유튜브', '네이버블로그']
        : options;
    final height = safeOptions.length * 51.0 - 1;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.baseWhite,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.coolGray200),
        boxShadow: const [AppShadows.floating],
      ),
      child: Column(
        children: [
          for (var index = 0; index < safeOptions.length; index++)
            _DropdownSelectListItem(
              label: safeOptions[index],
              selected: selectedIndex == index,
              onTap: () => onChanged?.call(index),
            ),
        ],
      ),
    );
  }
}

class _DropdownSelectListItem extends StatelessWidget {
  const _DropdownSelectListItem({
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
      height: 50.4,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                (selected
                        ? AppTextStyles.body12Medium
                        : AppTextStyles.body12Regular)
                    .copyWith(
                      color: selected
                          ? AppColors.primary500
                          : AppColors.gray700,
                    ),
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
