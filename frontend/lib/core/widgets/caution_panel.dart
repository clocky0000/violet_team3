import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum CautionPanelTone { neutral, primary }

class CautionPanel extends StatelessWidget {
  const CautionPanel({
    super.key,
    this.arrowSize = 20,
    this.title = 'Title',
    this.body = 'Text',
    this.tone = CautionPanelTone.neutral,
    this.trailing = false,
    this.showIcon = true,
    this.width = 335,
    this.bodyMaxLines = 2,
    this.onTap,
  });

  final String title;
  final String body;
  final CautionPanelTone tone;
  final bool trailing;
  final bool showIcon;
  final double width;
  final int bodyMaxLines;
  final VoidCallback? onTap;

  Color get _backgroundColor {
    return switch (tone) {
      CautionPanelTone.neutral => AppColors.coolGray50,
      CautionPanelTone.primary => AppColors.primary100,
    };
  }

  final double arrowSize;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: width,
      constraints: const BoxConstraints(minHeight: 70),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (showIcon) ...[
                      SvgPicture.asset(
                        AppAssets.iconError,
                        width: 16,
                        height: 16,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body12SemiBold.copyWith(
                          color: AppColors.gray900,
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.only(left: showIcon ? 20 : 0),
                  child: Text(
                    body,
                    maxLines: bodyMaxLines,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body12Regular.copyWith(
                      color: AppColors.gray700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (trailing) ...[
            const SizedBox(width: 10),
            SvgPicture.asset(
              AppAssets.iconChevronForward,
              width: arrowSize,
              height: arrowSize,
              colorFilter: const ColorFilter.mode(
                AppColors.gray500,
                BlendMode.srcIn,
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) {
      return content;
    }

    return GestureDetector(onTap: onTap, child: content);
  }
}
