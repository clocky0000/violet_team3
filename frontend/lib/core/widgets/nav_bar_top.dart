import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'app_icon.dart';
import 'swipe_back_region.dart';

class NavBarTop extends StatelessWidget {
  const NavBarTop({
    super.key,
    this.title = 'Title',
    this.showBack = true,
    this.width = double.infinity,
    this.right,
    this.onBack,
  });

  final String title;
  final bool showBack;
  final double width;
  final Widget? right;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return SwipeBackTarget(
      onBack: showBack ? onBack : null,
      child: Container(
        width: width,
        height: 48,
        decoration: const BoxDecoration(
          color: AppColors.baseWhite,
          border: Border(bottom: BorderSide(color: AppColors.gray50)),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (showBack)
              Positioned(
                left: 20,
                top: 12,
                child: AppIcon(
                  name: AppIconName.back,
                  size: 24,
                  color: AppColors.gray600,
                  onTap: onBack,
                ),
              ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 64),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.title16SemiBold.copyWith(
                    color: AppColors.gray900,
                  ),
                ),
              ),
            ),
            if (right != null)
              Positioned(
                right: 20,
                top: 0,
                bottom: 0,
                child: Center(child: right),
              ),
          ],
        ),
      ),
    );
  }
}
