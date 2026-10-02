import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_text_styles.dart';
import 'dropdown_filter.dart';

class DropdownFilterList extends StatelessWidget {
  const DropdownFilterList({
    super.key,
    this.type = DropdownFilterType.answer,
    this.selectedStatus = DropdownFilterStatus.waiting,
    this.onChanged,
  });

  final DropdownFilterType type;
  final DropdownFilterStatus selectedStatus;
  final ValueChanged<DropdownFilterStatus>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 65,
      height: type == DropdownFilterType.answer ? 80 : 54,
      decoration: BoxDecoration(
        color: AppColors.baseWhite,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.coolGray200),
        boxShadow: const [AppShadows.floating],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _DropdownFilterListItem(
            label: _waitingLabel,
            selected: selectedStatus == DropdownFilterStatus.waiting,
            onTap: () => onChanged?.call(DropdownFilterStatus.waiting),
          ),
          _DropdownFilterListItem(
            label: _completeLabel,
            selected: selectedStatus == DropdownFilterStatus.complete,
            onTap: () => onChanged?.call(DropdownFilterStatus.complete),
          ),
          if (type == DropdownFilterType.answer)
            _DropdownFilterListItem(
              label: '취소 요청',
              selected: selectedStatus == DropdownFilterStatus.cancelRequested,
              onTap: () =>
                  onChanged?.call(DropdownFilterStatus.cancelRequested),
            ),
        ],
      ),
    );
  }

  String get _waitingLabel {
    return switch (type) {
      DropdownFilterType.answer => '답변 대기',
      DropdownFilterType.admission => '승인 대기',
    };
  }

  String get _completeLabel {
    return switch (type) {
      DropdownFilterType.answer => '답변 완료',
      DropdownFilterType.admission => '처리 완료',
    };
  }
}

class _DropdownFilterListItem extends StatelessWidget {
  const _DropdownFilterListItem({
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
      height: 26,
      child: Center(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style:
              (selected
                      ? AppTextStyles.body12Medium
                      : AppTextStyles.body12Regular)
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
