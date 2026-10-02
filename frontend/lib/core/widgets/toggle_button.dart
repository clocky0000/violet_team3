import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';

class ToggleButton extends StatelessWidget {
  const ToggleButton({
    super.key,
    this.value = true,
    this.onChanged,
    this.width = 44,
    this.height = 24,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: SvgPicture.asset(
        value ? AppAssets.toggleOn : AppAssets.toggleOff,
        width: width,
        height: height,
      ),
    );
  }
}
