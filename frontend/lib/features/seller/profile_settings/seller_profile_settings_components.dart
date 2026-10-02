import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/nav_bar_top.dart';
import '../../../core/widgets/profile_input.dart';
import '../../../core/widgets/reservation_input.dart';
import '../seller_components.dart';
import 'seller_profile_settings_api.dart';

class SellerProfileSettingsContent extends StatelessWidget {
  const SellerProfileSettingsContent({
    super.key,
    required this.data,
    required this.nameController,
    required this.introController,
    required this.summaryFirstController,
    required this.summarySecondController,
    required this.canSave,
    required this.onBack,
    required this.onChanged,
    required this.onImageEditTap,
    required this.onSaveTap,
  });

  final SellerProfileSettingsData data;
  final TextEditingController nameController;
  final TextEditingController introController;
  final TextEditingController summaryFirstController;
  final TextEditingController summarySecondController;
  final bool canSave;
  final VoidCallback onBack;
  final ValueChanged<String> onChanged;
  final VoidCallback onImageEditTap;
  final VoidCallback onSaveTap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SellerMockStatusBar(),
          NavBarTop(title: '프로필 · 소개 설정', onBack: onBack),
          const SizedBox(height: 28),
          SellerProfileImageEditor(
            imagePath: data.profileImagePath,
            onTap: onImageEditTap,
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: MediaQuery.sizeOf(context).width - 40,
            child: Column(
              children: [
                ProfileInput(
                  reserveMessageSpace: false,
                  width: double.infinity,
                  label: '활동명',
                  helperText: '고객 페이지에 표시될 이름을 입력해주세요.',
                  placeholder: data.namePlaceholder,
                  state: _inputState(nameController),
                  primaryController: nameController,
                  onPrimaryChanged: onChanged,
                ),
                const SizedBox(height: 20),
                ProfileInput(
                  reserveMessageSpace: false,
                  width: double.infinity,
                  label: '프로필 소개',
                  helperText: '어떤 상담을 전문으로 하는지 간단하게 소개해주세요.',
                  placeholder: data.introPlaceholder,
                  state: _inputState(introController),
                  primaryController: introController,
                  onPrimaryChanged: onChanged,
                ),
                const SizedBox(height: 20),
                ProfileInput(
                  reserveMessageSpace: false,
                  width: double.infinity,
                  count: ProfileInputCount.two,
                  label: '요약 정보',
                  helperText: '고객에게 보여줄 핵심 정보를 2개 입력해주세요.',
                  primaryPlaceholder: data.summaryFirstPlaceholder,
                  placeholder: data.summarySecondPlaceholder,
                  state:
                      summaryFirstController.text.isEmpty &&
                          summarySecondController.text.isEmpty
                      ? ReservationInputState.empty
                      : ReservationInputState.filled,
                  primaryController: summaryFirstController,
                  secondaryController: summarySecondController,
                  onPrimaryChanged: onChanged,
                  onSecondaryChanged: onChanged,
                ),
                const SizedBox(height: 20),
                const SellerProfileExampleBox(),
                const SizedBox(height: 50),
                AppButton(
                  width: MediaQuery.sizeOf(context).width - 40,
                  label: '저장',
                  state: canSave
                      ? AppButtonState.normal
                      : AppButtonState.disabled,
                  onPressed: canSave ? onSaveTap : null,
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ReservationInputState _inputState(TextEditingController controller) {
    return controller.text.isEmpty
        ? ReservationInputState.empty
        : ReservationInputState.filled;
  }
}

class SellerProfileImageEditor extends StatelessWidget {
  const SellerProfileImageEditor({
    super.key,
    required this.imagePath,
    required this.onTap,
  });

  final String imagePath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 116,
      height: 116,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 116,
            height: 116,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary500, width: 3),
            ),
            child: ClipOval(
              child: imagePath.startsWith('http')
                  ? Image.network(imagePath, fit: BoxFit.cover)
                  : Image.asset(imagePath, fit: BoxFit.cover),
            ),
          ),
          Positioned(
            right: 2,
            bottom: 10,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary500,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.baseWhite, width: 3),
                ),
                child: const AppIcon(
                  name: AppIconName.edit,
                  size: 18,
                  color: AppColors.baseWhite,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SellerProfileExampleBox extends StatelessWidget {
  const SellerProfileExampleBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width - 40,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.coolGray50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '이런 내용을 입력할 수 있어요.',
            style: AppTextStyles.body12SemiBold.copyWith(
              color: AppColors.gray800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '상담 경력 3년 / 누적 상담 1,200+ / 재회 상담 전문 / 직설 리딩 /\n공감 중심 / 현실 조언 / 전화·카톡 상담 / 당일 상담 가능',
            style: AppTextStyles.body12Regular.copyWith(
              color: AppColors.gray500,
            ),
          ),
        ],
      ),
    );
  }
}
