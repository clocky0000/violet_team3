import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'app_checkbox.dart';

class AgreeCard extends StatelessWidget {
  const AgreeCard({
    super.key,
    this.label = 'Text',
    this.body =
        'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
    this.expanded = false,
    this.width = 335,
    this.onTap,
  });

  final String label;
  final String body;
  final bool expanded;
  final double width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: width,
      height: expanded ? 140 : 51,
      decoration: BoxDecoration(
        color: expanded ? AppColors.baseWhite : AppColors.coolGray50,
        borderRadius: BorderRadius.circular(8),
        border: expanded ? Border.all(color: AppColors.coolGray200) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            height: 51,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            color: expanded ? AppColors.coolGray200 : Colors.transparent,
            child: Row(
              children: [
                const AppCheckBox(state: AppCheckBoxState.selected),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body12Medium.copyWith(
                      color: AppColors.gray800,
                    ),
                  ),
                ),
                Transform.rotate(
                  angle: expanded ? math.pi : 0,
                  child: SvgPicture.asset(
                    AppAssets.iconArrowDown,
                    width: 16,
                    height: 16,
                  ),
                ),
              ],
            ),
          ),
          if (expanded)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    body,
                    style: AppTextStyles.body12Regular.copyWith(
                      color: AppColors.gray800,
                    ),
                  ),
                ),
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
}
