import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'app_icon.dart';

enum BottomNavTab { application, counsel, management }

class NavBarBottom extends StatelessWidget {
  const NavBarBottom({
    super.key,
    this.selectedTab = BottomNavTab.application,
    this.alarm = false,
    this.width = 375,
    this.onChanged,
  });

  final BottomNavTab selectedTab;
  final bool alarm;
  final double width;
  final ValueChanged<BottomNavTab>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
      decoration: const BoxDecoration(
        color: AppColors.baseWhite,
        border: Border(top: BorderSide(color: AppColors.gray50)),
      ),
      child: Row(
        children: [
          _NavItem(
            label: '신청',
            iconName: _applicationIconName,
            selected: selectedTab == BottomNavTab.application,
            onTap: () => onChanged?.call(BottomNavTab.application),
          ),
          _NavItem(
            label: '상담',
            iconName: AppIconName.counsel,
            selected: selectedTab == BottomNavTab.counsel,
            onTap: () => onChanged?.call(BottomNavTab.counsel),
          ),
          _NavItem(
            label: '관리',
            iconName: AppIconName.management,
            selected: selectedTab == BottomNavTab.management,
            onTap: () => onChanged?.call(BottomNavTab.management),
          ),
        ],
      ),
    );
  }

  AppIconName get _applicationIconName {
    if (alarm && selectedTab == BottomNavTab.application) {
      return AppIconName.applicationAlarmOnSelected;
    }
    if (alarm) {
      return AppIconName.applicationAlarmOn;
    }
    return AppIconName.applicationAlarmOff;
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.iconName,
    required this.selected,
    this.onTap,
  });

  final String label;
  final AppIconName iconName;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = _NavItemContent(
      label: label,
      iconName: iconName,
      selected: selected,
    );

    if (onTap == null) {
      return Expanded(child: content);
    }

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: content,
      ),
    );
  }
}

class _NavItemContent extends StatelessWidget {
  const _NavItemContent({
    required this.label,
    required this.iconName,
    required this.selected,
  });

  final String label;
  final AppIconName iconName;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIcon(name: iconName, size: 20, color: _iconTint),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: selected
              ? AppTextStyles.body12SemiBold.copyWith(
                  color: AppColors.primary500,
                )
              : AppTextStyles.body12Medium.copyWith(color: AppColors.gray300),
        ),
      ],
    );
  }

  Color? get _iconTint {
    if (iconName == AppIconName.applicationAlarmOn ||
        iconName == AppIconName.applicationAlarmOnSelected) {
      return null;
    }
    if (iconName == AppIconName.applicationAlarmOff ||
        iconName == AppIconName.counsel ||
        iconName == AppIconName.management) {
      return selected ? AppColors.primary500 : AppColors.gray300;
    }
    return null;
  }
}
