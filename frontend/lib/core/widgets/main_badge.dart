import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class MainBadge extends StatelessWidget {
  const MainBadge({
    super.key,
    this.label = 'Badge',
    this.width = 45,
    this.height = 24,
    this.color = AppColors.gray300,
  });

  final String label;
  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppTextStyles.caption10Regular.copyWith(color: color),
        ),
      ),
    );
  }
}
