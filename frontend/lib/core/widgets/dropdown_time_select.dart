import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'app_icon.dart';

enum DropdownTimeSelectState { empty, selected, disabled, dropdown, focus }

class DropdownTimeSelect extends StatelessWidget {
  const DropdownTimeSelect({
    super.key,
    this.label = '시작 시간',
    this.state = DropdownTimeSelectState.empty,
    this.width = 163.5,
    this.onTap,
    this.layerLink,
  });

  final String label;
  final DropdownTimeSelectState state;
  final double width;
  final VoidCallback? onTap;
  final LayerLink? layerLink;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body12Regular.copyWith(color: _textColor),
            ),
          ),
          const SizedBox(width: 12),
          Transform.rotate(
            angle:
                state == DropdownTimeSelectState.dropdown ||
                    state == DropdownTimeSelectState.focus
                ? math.pi
                : 0,
            child: AppIcon(
              name: AppIconName.arrowDown,
              size: 20,
              color: _iconColor,
            ),
          ),
        ],
      ),
    );

    if (onTap == null || state == DropdownTimeSelectState.disabled) {
      return content;
    }

    final button = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: content,
    );
    return layerLink == null
        ? button
        : CompositedTransformTarget(link: layerLink!, child: button);
  }

  Color get _backgroundColor {
    return switch (state) {
      DropdownTimeSelectState.disabled => AppColors.gray50,
      DropdownTimeSelectState.empty ||
      DropdownTimeSelectState.selected ||
      DropdownTimeSelectState.dropdown ||
      DropdownTimeSelectState.focus => AppColors.baseWhite,
    };
  }

  Color get _borderColor {
    return switch (state) {
      DropdownTimeSelectState.focus ||
      DropdownTimeSelectState.dropdown => AppColors.primary500,
      DropdownTimeSelectState.empty ||
      DropdownTimeSelectState.selected ||
      DropdownTimeSelectState.disabled => AppColors.gray200,
    };
  }

  Color get _textColor {
    return switch (state) {
      DropdownTimeSelectState.selected ||
      DropdownTimeSelectState.focus => AppColors.gray800,
      DropdownTimeSelectState.empty ||
      DropdownTimeSelectState.dropdown ||
      DropdownTimeSelectState.disabled => AppColors.gray300,
    };
  }

  Color get _iconColor {
    return state == DropdownTimeSelectState.disabled
        ? AppColors.gray300
        : AppColors.gray500;
  }
}
