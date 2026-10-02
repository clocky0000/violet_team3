import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/nav_bar_bottom.dart';
import '../../../core/widgets/sub_button.dart';
import '../seller_components.dart';
import 'seller_management_api.dart';

class SellerManagementContent extends StatelessWidget {
  const SellerManagementContent({
    super.key,
    required this.profile,
    required this.sections,
    required this.onAccountInfoTap,
    required this.onCopySalesPageTap,
    required this.onMenuTap,
    required this.onBottomNavChanged,
  });

  final SellerManagementProfile profile;
  final List<SellerManagementSection> sections;
  final VoidCallback onAccountInfoTap;
  final VoidCallback onCopySalesPageTap;
  final ValueChanged<SellerManagementMenu> onMenuTap;
  final ValueChanged<BottomNavTab> onBottomNavChanged;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 92),
          child: Column(
            children: [
              const SellerMockStatusBar(),
              const SizedBox(height: 28),
              SizedBox(
                width: MediaQuery.sizeOf(context).width - 40,
                child: Column(
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: AppLogo(
                        variant: AppLogoVariant.logo2,
                        width: 124,
                        height: 24,
                      ),
                    ),
                    const SizedBox(height: 28),
                    SellerManagementProfileCard(
                      profile: profile,
                      onAccountInfoTap: onAccountInfoTap,
                    ),
                    const SizedBox(height: 12),
                    SellerSalesPageCard(
                      url: profile.salesPageUrl,
                      onCopyTap: onCopySalesPageTap,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              for (final section in sections)
                SellerManagementMenuSection(
                  section: section,
                  onMenuTap: onMenuTap,
                ),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: NavBarBottom(
            width: double.infinity,
            selectedTab: BottomNavTab.management,
            alarm: true,
            onChanged: onBottomNavChanged,
          ),
        ),
      ],
    );
  }
}

class SellerManagementProfileCard extends StatelessWidget {
  const SellerManagementProfileCard({
    super.key,
    required this.profile,
    required this.onAccountInfoTap,
  });

  final SellerManagementProfile profile;
  final VoidCallback onAccountInfoTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width - 40,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.coolGray50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              '${profile.name} 님',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.title16SemiBold.copyWith(
                color: AppColors.primary900,
              ),
            ),
          ),
          const SizedBox(width: 12),
          SubButton(
            label: '계정정보',
            variant: SubButtonVariant.neutral,
            onTap: onAccountInfoTap,
          ),
        ],
      ),
    );
  }
}

class SellerSalesPageCard extends StatelessWidget {
  const SellerSalesPageCard({
    super.key,
    required this.url,
    required this.onCopyTap,
  });

  final String url;
  final VoidCallback onCopyTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width - 40,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.baseWhite,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.coolGray200),
      ),
      child: Row(
        children: [
          Text(
            '내 판매 페이지',
            style: AppTextStyles.body12SemiBold.copyWith(
              color: AppColors.gray800,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              url,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: AppTextStyles.body12Regular.copyWith(
                color: AppColors.primary500,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.primary500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SubButton(label: '복사', onTap: onCopyTap),
        ],
      ),
    );
  }
}

class SellerManagementMenuSection extends StatelessWidget {
  const SellerManagementMenuSection({
    super.key,
    required this.section,
    required this.onMenuTap,
  });

  final SellerManagementSection section;
  final ValueChanged<SellerManagementMenu> onMenuTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _Division(),
        const SizedBox(height: 28),
        SizedBox(
          width: MediaQuery.sizeOf(context).width - 40,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                section.title,
                style: AppTextStyles.body12SemiBold.copyWith(
                  color: AppColors.gray400,
                ),
              ),
              const SizedBox(height: 8),
              const Divider(height: 1, thickness: 1, color: AppColors.gray50),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (final menu in section.menus)
          SellerManagementMenuTile(
            label: menu.label,
            onTap: () => onMenuTap(menu),
          ),
      ],
    );
  }
}

class SellerManagementMenuTile extends StatelessWidget {
  const SellerManagementMenuTile({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: MediaQuery.sizeOf(context).width,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title14Medium.copyWith(
                    color: AppColors.gray900,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const AppIcon(
                name: AppIconName.chevronForward,
                size: 20,
                color: AppColors.gray500,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Division extends StatelessWidget {
  const _Division();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: double.infinity,
      height: 8,
      child: ColoredBox(color: AppColors.gray50),
    );
  }
}
