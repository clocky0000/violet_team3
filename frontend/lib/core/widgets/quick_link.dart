import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum QuickLinkType {
  instagram('인스타그램', AppAssets.socialInstagram),
  kakao('카카오채널', AppAssets.socialKakao),
  thread('스레드', AppAssets.socialThread),
  youtube('유튜브 채널', AppAssets.socialYoutube),
  blog('네이버블로그', AppAssets.socialBlog);

  const QuickLinkType(this.label, this.iconPath);

  final String label;
  final String iconPath;
}

class QuickLink extends StatelessWidget {
  const QuickLink({
    super.key,
    this.type = QuickLinkType.instagram,
    this.label,
    this.width = 335,
    this.onTap,
  });

  final QuickLinkType type;
  final String? label;
  final double width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: _SocialIcon(path: type.iconPath),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label ?? type.label,
                style: AppTextStyles.body12Regular.copyWith(
                  color: AppColors.gray800,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SvgPicture.asset(
              AppAssets.iconChevronForward,
              width: 16,
              height: 16,
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialIcon extends StatelessWidget {
  const _SocialIcon({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    if (path.endsWith('.png')) {
      return Image.asset(path, width: 20, height: 20, fit: BoxFit.cover);
    }
    return SvgPicture.asset(path, width: 20, height: 20, fit: BoxFit.cover);
  }
}
