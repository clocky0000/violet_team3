import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/nav_bar_top.dart';
import '../../../core/widgets/reservation_input.dart';
import '../seller_components.dart';

class SellerPolicySettingsContent extends StatelessWidget {
  const SellerPolicySettingsContent({
    super.key,
    required this.noticeController,
    required this.policyController,
    required this.canSave,
    required this.noticeState,
    required this.policyState,
    required this.onBack,
    required this.onChanged,
    required this.onSave,
  });

  final TextEditingController noticeController;
  final TextEditingController policyController;
  final bool canSave;
  final ReservationInputState noticeState;
  final ReservationInputState policyState;
  final VoidCallback onBack;
  final ValueChanged<String> onChanged;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SellerMockStatusBar(),
        NavBarTop(title: '예약 안내 및 정책', onBack: onBack),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 36),
            child: Column(
              children: [
                const SizedBox(height: 28),
                SellerPolicySettingsSection(
                  title: '예약 전 안내',
                  description: '예약 페이지 상단에 노출될 예약 안내를 작성해주세요.',
                  inputLabel: '안내 내용',
                  placeholder: '예) 예약 시간 5분 이상 지각 시 상담이 취소될 수 있습니다.',
                  controller: noticeController,
                  inputState: noticeState,
                  onChanged: onChanged,
                ),
                const SizedBox(height: 28),
                const _Division(),
                const SizedBox(height: 28),
                SellerPolicySettingsSection(
                  title: '취소/환불 정책',
                  description: '예약 전 동의 단계에 보여질 예약 취소 및 환불 기준을 입력해주세요.',
                  inputLabel: '정책 내용',
                  placeholder:
                      '예) 상담 시작 3시간 전까지 취소 시 전액 환불됩니다.\n상담 시작 3시간 이내 취소 및 노쇼의 경우 환불이 어렵습니다.',
                  controller: policyController,
                  inputState: policyState,
                  onChanged: onChanged,
                ),
                const SizedBox(height: 64),
                AppButton(
                  width: MediaQuery.sizeOf(context).width - 40,
                  label: '저장하기',
                  state: canSave
                      ? AppButtonState.normal
                      : AppButtonState.disabled,
                  onPressed: canSave ? onSave : null,
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SellerPolicySettingsSection extends StatelessWidget {
  const SellerPolicySettingsSection({
    super.key,
    required this.title,
    required this.description,
    required this.inputLabel,
    required this.placeholder,
    required this.controller,
    required this.inputState,
    required this.onChanged,
  });

  final String title;
  final String description;
  final String inputLabel;
  final String placeholder;
  final TextEditingController controller;
  final ReservationInputState inputState;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.sizeOf(context).width - 40,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.title18SemiBold.copyWith(
              color: AppColors.gray900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: AppTextStyles.body12Regular.copyWith(
              color: AppColors.gray600,
            ),
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, thickness: 1, color: AppColors.gray50),
          const SizedBox(height: 20),
          ReservationInput(
            width: double.infinity,
            label: inputLabel,
            placeholder: placeholder,
            height: ReservationInputHeight.high,
            state: inputState,
            controller: controller,
            onChanged: onChanged,
          ),
        ],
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
