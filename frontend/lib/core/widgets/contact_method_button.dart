import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum ContactMethodButtonSize {
  big(163.5),
  small(77.75);

  const ContactMethodButtonSize(this.defaultWidth);

  final double defaultWidth;
}

enum ContactMethodButtonState { normal, selected, disabled }

class ContactMethodButton extends StatelessWidget {
  const ContactMethodButton({
    super.key,
    required this.label,
    this.size = ContactMethodButtonSize.big,
    this.state = ContactMethodButtonState.normal,
    this.width,
    this.onTap,
  });

  final String label;
  final ContactMethodButtonSize size;
  final ContactMethodButtonState state;
  final double? width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: state == ContactMethodButtonState.disabled ? null : onTap,
      child: Container(
        width: width ?? size.defaultWidth,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _backgroundColor,
          borderRadius: BorderRadius.circular(8),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: size == ContactMethodButtonSize.small ? 8 : 23,
          vertical: 8,
        ),
        child: Text(
          label,
          style: AppTextStyles.body12Medium.copyWith(color: _textColor),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Color get _backgroundColor {
    return switch (state) {
      ContactMethodButtonState.normal => AppColors.coolGray200,
      ContactMethodButtonState.selected => AppColors.primary900,
      ContactMethodButtonState.disabled => AppColors.gray300,
    };
  }

  Color get _textColor {
    return switch (state) {
      ContactMethodButtonState.normal => AppColors.gray600,
      ContactMethodButtonState.selected ||
      ContactMethodButtonState.disabled => AppColors.baseWhite,
    };
  }
}
