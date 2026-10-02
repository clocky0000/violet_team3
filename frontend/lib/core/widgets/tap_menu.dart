import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class TapMenu extends StatelessWidget {
  const TapMenu({
    super.key,
    this.labels = const ['Text1', 'Text2'],
    this.selectedIndex = 0,
    this.width = 375,
    this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final double width;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final menuLabels = labels.length > 1 ? labels : const ['Text1', 'Text2'];
    final safeSelectedIndex = selectedIndex.clamp(0, menuLabels.length - 1);

    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (var index = 0; index < menuLabels.length; index++)
            Expanded(
              child: _TapMenuItem(
                label: menuLabels[index],
                selected: index == safeSelectedIndex,
                onTap: () => onChanged?.call(index),
              ),
            ),
        ],
      ),
    );
  }
}

class _TapMenuItem extends StatelessWidget {
  const _TapMenuItem({required this.label, required this.selected, this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.fromLTRB(10, 20, 10, 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: selected ? AppColors.primary500 : AppColors.gray50,
            width: selected ? 1.5 : 1,
          ),
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: AppTextStyles.title14SemiBold.copyWith(
          color: selected ? AppColors.primary500 : AppColors.gray300,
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
