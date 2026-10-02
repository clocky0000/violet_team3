import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_text_styles.dart';

class TypeListCard extends StatelessWidget {
  const TypeListCard({
    super.key,
    required this.title,
    required this.price,
    required this.description,
    this.selected = false,
    this.width = 335,
    this.onTap,
  });

  final String title;
  final String price;
  final String description;
  final bool selected;
  final double width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: width,
      height: 89,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary50 : AppColors.baseWhite,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: selected ? AppColors.primary500 : AppColors.gray50,
        ),
        boxShadow: selected ? const [AppShadows.selected] : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title14SemiBold.copyWith(
                    color: selected ? AppColors.primary500 : AppColors.gray800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                price,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: AppTextStyles.title14SemiBold.copyWith(
                  color: AppColors.gray800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Container(height: 1, color: AppColors.gray50),
          const SizedBox(height: 9),
          Text(
            description,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.body12Regular.copyWith(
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
}
