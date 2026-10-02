import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';

enum AppLogoVariant {
  logo1(AppAssets.logo1),
  logo2(AppAssets.logo2),
  logo3(AppAssets.logo3);

  const AppLogoVariant(this.assetPath);

  final String assetPath;
}

class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.variant = AppLogoVariant.logo1,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });

  final AppLogoVariant variant;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      variant.assetPath,
      width: width,
      height: height,
      fit: fit,
    );
  }
}
