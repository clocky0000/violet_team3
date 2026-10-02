import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class NoticePanel extends StatelessWidget {
  const NoticePanel({
    super.key,
    this.title = 'Title',
    this.body =
        'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
    this.expanded = false,
    this.width = 335,
    this.onTap,
  });

  final String title;
  final String body;
  final bool expanded;
  final double width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: expanded ? 140 : 51,
        decoration: BoxDecoration(
          color: expanded ? AppColors.baseWhite : AppColors.coolGray200,
          borderRadius: BorderRadius.circular(8),
          border: expanded ? Border.all(color: AppColors.coolGray500) : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Container(
              height: 51,
              color: expanded ? AppColors.coolGray500 : Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.body12Medium.copyWith(
                      color: AppColors.gray900,
                    ),
                  ),
                  SvgPicture.asset(
                    expanded
                        ? AppAssets.iconKeyboardArrowDown
                        : AppAssets.iconArrowDown,
                    width: 16,
                    height: 16,
                  ),
                ],
              ),
            ),
            if (expanded)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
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
      ),
    );
  }
}
