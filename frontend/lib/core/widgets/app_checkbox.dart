import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';
import '../theme/app_colors.dart';

enum AppCheckBoxState { normal, focus, selected, disabled }

class AppCheckBox extends StatelessWidget {
  const AppCheckBox({
    super.key,
    this.state = AppCheckBoxState.normal,
    this.size = 16,
    this.onTap,
  });

  final AppCheckBoxState state;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = SizedBox(
      width: size,
      height: size,
      child: state == AppCheckBoxState.selected
          ? SvgPicture.asset(
              AppAssets.iconCheckboxSelected,
              width: size,
              height: size,
            )
          : DecoratedBox(
              decoration: BoxDecoration(
                color: _backgroundColor,
                borderRadius: BorderRadius.circular(size * 0.2),
                border: Border.all(color: _borderColor),
                boxShadow: state == AppCheckBoxState.focus
                    ? const [
                        BoxShadow(
                          color: AppColors.primary200,
                          offset: Offset.zero,
                          blurRadius: 0,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
            ),
    );

    if (onTap == null || state == AppCheckBoxState.disabled) {
      return content;
    }

    return GestureDetector(onTap: onTap, child: content);
  }

  Color get _backgroundColor {
    return switch (state) {
      AppCheckBoxState.disabled => AppColors.gray50,
      AppCheckBoxState.normal || AppCheckBoxState.focus => AppColors.baseWhite,
      AppCheckBoxState.selected => AppColors.primary500,
    };
  }

  Color get _borderColor {
    return switch (state) {
      AppCheckBoxState.disabled => AppColors.gray300,
      AppCheckBoxState.normal || AppCheckBoxState.focus => AppColors.primary500,
      AppCheckBoxState.selected => AppColors.primary500,
    };
  }
}
