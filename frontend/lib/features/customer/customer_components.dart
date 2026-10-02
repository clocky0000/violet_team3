import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/assets/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/caution_panel.dart';
import '../../core/widgets/main_badge.dart';
import '../../core/widgets/quick_link.dart';
import '../../core/widgets/tarot_list_card.dart';
import 'customer_api.dart';

class CustomerProfileHero extends StatelessWidget {
  const CustomerProfileHero({super.key, required this.profile});

  final ReaderProfile profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 294,
      width: double.infinity,
      color: AppColors.primary900,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          const Positioned.fill(child: _StarField()),
          const Positioned(top: 32, left: 20, right: 20, child: _HeroFrame()),
          Positioned(
            top: 54,
            left: 20,
            right: 20,
            child: _ReaderProfile(profile: profile),
          ),
        ],
      ),
    );
  }
}

class CustomerContentSheet extends StatelessWidget {
  const CustomerContentSheet({
    super.key,
    required this.selectedTab,
    required this.notices,
    required this.expandedNoticeIndex,
    required this.channels,
    required this.tarotProducts,
    required this.selectedTarotIndex,
    required this.onTabChanged,
    required this.onNoticeTap,
    required this.onChannelTap,
    required this.onTarotProductTap,
  });

  final int selectedTab;
  final List<ReaderNotice> notices;
  final int? expandedNoticeIndex;
  final List<ReaderChannel> channels;
  final List<TarotProduct> tarotProducts;
  final int? selectedTarotIndex;
  final ValueChanged<int> onTabChanged;
  final ValueChanged<int> onNoticeTap;
  final ValueChanged<ReaderChannel> onChannelTap;
  final ValueChanged<int> onTarotProductTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.baseWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Column(
        children: [
          _CustomerTapMenu(selectedIndex: selectedTab, onChanged: onTabChanged),
          const SizedBox(height: 28),
          if (selectedTab == 0) ...[
            _NoticeSection(
              notices: notices,
              expandedNoticeIndex: expandedNoticeIndex,
              onNoticeTap: onNoticeTap,
            ),
            const SizedBox(height: 28),
            const _Division(),
            const SizedBox(height: 28),
            _ChannelSection(channels: channels, onChannelTap: onChannelTap),
            const SizedBox(height: 32),
            const _HomeIndicator(),
          ] else
            _ReservationSection(
              products: tarotProducts,
              selectedIndex: selectedTarotIndex,
              onProductTap: onTarotProductTap,
            ),
        ],
      ),
    );
  }
}

class CustomerBottomActionBar extends StatelessWidget {
  const CustomerBottomActionBar({
    super.key,
    required this.enabled,
    this.twoButtons = false,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
  });

  final bool enabled;
  final bool twoButtons;
  final VoidCallback? onPrimaryPressed;
  final VoidCallback? onSecondaryPressed;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.baseWhite,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: twoButtons
            ? Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: '예약 취소',
                      type: AppButtonType.neutral,
                      size: AppButtonSize.small,
                      width: double.infinity,
                      onPressed: onSecondaryPressed,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AppButton(
                      label: '시간 변경',
                      size: AppButtonSize.small,
                      width: double.infinity,
                      onPressed: onPrimaryPressed,
                    ),
                  ),
                ],
              )
            : AppButton(
                label: '예약하기',
                width: double.infinity,
                state: enabled
                    ? AppButtonState.normal
                    : AppButtonState.disabled,
                onPressed: enabled ? onPrimaryPressed : null,
              ),
      ),
    );
  }
}

class _CustomerTapMenu extends StatelessWidget {
  const _CustomerTapMenu({
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _CustomerTapMenuItem(
            label: '공지',
            selected: selectedIndex == 0,
            onTap: () => onChanged(0),
          ),
          _CustomerTapMenuItem(
            label: '예약',
            selected: selectedIndex == 1,
            onTap: () => onChanged(1),
          ),
        ],
      ),
    );
  }
}

class _CustomerTapMenuItem extends StatelessWidget {
  const _CustomerTapMenuItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 20, 10, 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? AppColors.primary500 : AppColors.gray50,
                width: selected ? 1.5 : 1,
              ),
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.title14SemiBold.copyWith(
              color: selected ? AppColors.primary500 : AppColors.gray300,
            ),
          ),
        ),
      ),
    );
  }
}

class _NoticeSection extends StatelessWidget {
  const _NoticeSection({
    required this.notices,
    required this.expandedNoticeIndex,
    required this.onNoticeTap,
  });

  final List<ReaderNotice> notices;
  final int? expandedNoticeIndex;
  final ValueChanged<int> onNoticeTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          for (var index = 0; index < notices.length; index++) ...[
            _CustomerNoticeTile(
              notice: notices[index],
              expanded: expandedNoticeIndex == index,
              onTap: () => onNoticeTap(index),
            ),
            if (index != notices.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _CustomerNoticeTile extends StatelessWidget {
  const _CustomerNoticeTile({
    required this.notice,
    required this.expanded,
    required this.onTap,
  });

  final ReaderNotice notice;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedSize(
        alignment: Alignment.topCenter,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        child: Container(
          decoration: BoxDecoration(
            color: expanded ? AppColors.baseWhite : AppColors.coolGray200,
            borderRadius: BorderRadius.circular(8),
            border: expanded ? Border.all(color: AppColors.coolGray500) : null,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Container(
                height: 51,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                color: expanded ? AppColors.coolGray500 : Colors.transparent,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        notice.title,
                        style: AppTextStyles.body12Medium.copyWith(
                          color: AppColors.gray900,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: AppColors.gray500,
                      ),
                    ),
                  ],
                ),
              ),
              if (expanded)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      notice.body,
                      style: AppTextStyles.body12Regular.copyWith(
                        color: AppColors.gray800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChannelSection extends StatelessWidget {
  const _ChannelSection({required this.channels, required this.onChannelTap});

  final List<ReaderChannel> channels;
  final ValueChanged<ReaderChannel> onChannelTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            '셀러 채널',
            style: AppTextStyles.title14SemiBold.copyWith(
              color: AppColors.gray900,
            ),
          ),
        ),
        const SizedBox(height: 4),
        for (var index = 0; index < channels.length; index++) ...[
          Padding(
            padding: const EdgeInsets.all(20),
            child: QuickLink(
              type: channels[index].type == ReaderChannelType.instagram
                  ? QuickLinkType.instagram
                  : QuickLinkType.kakao,
              label: channels[index].label,
              onTap: () => onChannelTap(channels[index]),
            ),
          ),
          if (index != channels.length - 1)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Divider(height: 1, thickness: 1, color: AppColors.gray50),
            ),
        ],
      ],
    );
  }
}

class _ReservationSection extends StatelessWidget {
  const _ReservationSection({
    required this.products,
    required this.selectedIndex,
    required this.onProductTap,
  });

  final List<TarotProduct> products;
  final int? selectedIndex;
  final ValueChanged<int> onProductTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 92),
      child: Column(
        children: [
          const CautionPanel(
            width: double.infinity,
            title: '상담 전 꼭 확인해주세요!',
            body: '예약 시간 5분 이상 지각 시, 상담이 취소될 수 있습니다.',
          ),
          const SizedBox(height: 28),
          for (var index = 0; index < products.length; index++) ...[
            TarotListCard(
              width: double.infinity,
              title: products[index].title,
              price: products[index].price,
              description: products[index].description,
              selected: selectedIndex == index,
              onTap: () => onProductTap(index),
            ),
            if (index != products.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _ReaderProfile extends StatelessWidget {
  const _ReaderProfile({required this.profile});

  final ReaderProfile profile;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          _ProfileImageFrame(imageUrl: profile.profileImageUrl),
          const SizedBox(height: 8),
          Text(
            profile.displayName,
            textAlign: TextAlign.center,
            style: AppTextStyles.brandDisplay20.copyWith(
              color: AppColors.baseWhite,
              shadows: const [Shadow(color: Color(0x47FFFFFF), blurRadius: 12)],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            profile.profileIntro,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption10Regular.copyWith(
              color: AppColors.gray300,
            ),
          ),
          const SizedBox(height: 8),
          if (profile.tags.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ReaderBadge(label: _tagAt(0), width: 74),
                if (profile.tags.length > 1) ...[
                  const SizedBox(width: 4),
                  _ReaderBadge(label: _tagAt(1), width: 84),
                ],
              ],
            ),
        ],
      ),
    );
  }

  String _tagAt(int index) {
    return profile.tags.elementAtOrNull(index) ?? '';
  }
}

class _ReaderBadge extends StatelessWidget {
  const _ReaderBadge({required this.label, required this.width});

  final String label;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 24,
      decoration: BoxDecoration(
        color: AppColors.primary800,
        borderRadius: BorderRadius.circular(4),
      ),
      child: MainBadge(label: label, width: width, color: AppColors.gray300),
    );
  }
}

class _ProfileImageFrame extends StatelessWidget {
  const _ProfileImageFrame({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 105,
      height: 112,
      child: Stack(alignment: Alignment.center, children: [
        SvgPicture.asset(AppAssets.imageProfileFrame, width: 105, height: 112),
        SizedBox(width: 80, height: 80, child: ClipOval(
          child: imageUrl.startsWith('http')
            ? Image.network(imageUrl, fit: BoxFit.cover,
                errorBuilder: (_, error, stackTrace) => Image.asset(AppAssets.imageDefaultProfile, fit: BoxFit.cover))
            : Image.asset(AppAssets.imageDefaultProfile, fit: BoxFit.cover),
        )),
      ]),
    );
  }
}

class _HeroFrame extends StatelessWidget {
  const _HeroFrame();

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      AppAssets.imageHeroFrameDecoration,
      width: double.infinity,
      height: 232,
      fit: BoxFit.fill,
    );
  }
}

class _StarField extends StatelessWidget {
  const _StarField();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _StarFieldPainter());
  }
}

class _StarFieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.baseWhite.withAlpha(76);
    final random = math.Random(12);

    for (var i = 0; i < 130; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextBool() ? 0.55 : 0.9;
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Division extends StatelessWidget {
  const _Division();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 8,
      width: double.infinity,
      child: ColoredBox(color: AppColors.gray50),
    );
  }
}

class _HomeIndicator extends StatelessWidget {
  const _HomeIndicator();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
