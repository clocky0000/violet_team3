import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';

enum AppIconName {
  add,
  addLink,
  applicationAlarmOff,
  applicationAlarmOn,
  applicationAlarmOnSelected,
  arrowDown,
  attention,
  back,
  check,
  chevronForward,
  counsel,
  edit,
  info,
  keyboardArrowDown,
  management,
  visibilityOff,
  visibilityOn,
}

class AppIcon extends StatelessWidget {
  const AppIcon({
    super.key,
    required this.name,
    this.size,
    this.color,
    this.onTap,
  });

  final AppIconName name;
  final double? size;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final iconSize = size ?? _defaultSize;
    final icon = SvgPicture.asset(
      _asset,
      width: iconSize,
      height: iconSize,
      colorFilter: color == null
          ? null
          : ColorFilter.mode(color!, BlendMode.srcIn),
    );

    if (onTap == null) {
      return icon;
    }

    return GestureDetector(onTap: onTap, child: icon);
  }

  double get _defaultSize {
    return switch (name) {
      AppIconName.back => 24,
      AppIconName.attention => 16,
      AppIconName.check => 60,
      AppIconName.add ||
      AppIconName.applicationAlarmOff ||
      AppIconName.applicationAlarmOn ||
      AppIconName.applicationAlarmOnSelected ||
      AppIconName.counsel ||
      AppIconName.edit ||
      AppIconName.management ||
      AppIconName.visibilityOff ||
      AppIconName.visibilityOn => 20,
      AppIconName.addLink ||
      AppIconName.arrowDown ||
      AppIconName.chevronForward ||
      AppIconName.info ||
      AppIconName.keyboardArrowDown => 16,
    };
  }

  String get _asset {
    return switch (name) {
      AppIconName.add => AppAssets.iconAddCore,
      AppIconName.addLink => AppAssets.iconAddLink,
      AppIconName.applicationAlarmOff =>
        AppAssets.iconApplicationAlarmOffDefault,
      AppIconName.applicationAlarmOn => AppAssets.iconApplicationAlarmOnDefault,
      AppIconName.applicationAlarmOnSelected =>
        AppAssets.iconApplicationAlarmOnSelected,
      AppIconName.arrowDown => AppAssets.iconArrowDown,
      AppIconName.attention => _attentionAsset,
      AppIconName.back => AppAssets.iconBack,
      AppIconName.check => AppAssets.iconCheck,
      AppIconName.chevronForward => AppAssets.iconChevronForwardCore,
      AppIconName.counsel => AppAssets.iconCounselDefault,
      AppIconName.edit => AppAssets.iconEdit,
      AppIconName.info => _infoAsset,
      AppIconName.keyboardArrowDown => AppAssets.iconKeyboardArrowDownCore,
      AppIconName.management => AppAssets.iconManagementDefault,
      AppIconName.visibilityOff => AppAssets.iconVisibilityOff,
      AppIconName.visibilityOn => AppAssets.iconVisibilityOn,
    };
  }

  String get _attentionAsset {
    final iconSize = size ?? _defaultSize;
    if (iconSize >= 60) {
      return AppAssets.iconAttention60;
    }
    if (iconSize >= 20) {
      return AppAssets.iconAttention20;
    }
    return AppAssets.iconAttention16;
  }

  String get _infoAsset {
    if (color == null) {
      return AppAssets.iconInfo500;
    }
    return AppAssets.iconInfo800;
  }
}
