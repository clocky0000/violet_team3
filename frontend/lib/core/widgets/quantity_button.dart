import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';

enum QuantityButtonType { add, remove }

enum QuantityButtonState { normal, disabled }

class QuantityButton extends StatelessWidget {
  const QuantityButton({
    super.key,
    this.type = QuantityButtonType.remove,
    this.state = QuantityButtonState.normal,
    this.onTap,
    this.size = 32,
  });

  final QuantityButtonType type;
  final QuantityButtonState state;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: state == QuantityButtonState.disabled ? null : onTap,
      child: SvgPicture.asset(_assetPath, width: size, height: size),
    );
  }

  String get _assetPath {
    return switch ((type, state)) {
      (QuantityButtonType.add, QuantityButtonState.normal) =>
        AppAssets.quantityAddDefault,
      (QuantityButtonType.add, QuantityButtonState.disabled) =>
        AppAssets.quantityAddDisabled,
      (QuantityButtonType.remove, QuantityButtonState.normal) =>
        AppAssets.quantityRemoveDefault,
      (QuantityButtonType.remove, QuantityButtonState.disabled) =>
        AppAssets.quantityRemoveDisabled,
    };
  }
}
