import 'seller_duration_sheet.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/add_question_button.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/booking_progress_bar.dart';
import '../../../core/widgets/contact_method_button.dart';
import '../../../core/widgets/nav_bar_top.dart';
import '../../../core/widgets/reservation_input.dart';
import '../../../core/widgets/toggle_button.dart';
import '../../../core/widgets/type_list_card.dart';
import '../seller_components.dart';
import 'seller_product_management_api.dart';

class SellerProductManagementHome extends StatelessWidget {
  const SellerProductManagementHome({
    super.key,
    required this.products,
    required this.onBack,
    required this.onAddTap,
    required this.onEditTap,
    required this.onDeleteTap,
    required this.onSellingChanged,
    this.warningSheet,
  });

  final List<SellerConsultProduct> products;
  final VoidCallback onBack;
  final VoidCallback onAddTap;
  final ValueChanged<int> onEditTap;
  final ValueChanged<int> onDeleteTap;
  final ValueChanged<int> onSellingChanged;
  final Widget? warningSheet;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 110),
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              children: [
                const SellerMockStatusBar(),
                NavBarTop(title: '상담 상품 관리', onBack: onBack),
                const SizedBox(height: 28),
                SizedBox(
                  width: MediaQuery.sizeOf(context).width - 40,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '등록된 상담 상품',
                        style: AppTextStyles.title16SemiBold.copyWith(
                          color: AppColors.gray800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (products.isEmpty)
                        const SellerEmptyProductCard()
                      else
                        for (
                          var index = 0;
                          index < products.length;
                          index++
                        ) ...[
                          SellerProductSummaryCard(
                            product: products[index],
                            onEditTap: () => onEditTap(index),
                            onDeleteTap: () => onDeleteTap(index),
                            onSellingChanged: () => onSellingChanged(index),
                          ),
                          if (index != products.length - 1)
                            const SizedBox(height: 10),
                        ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 42,
          child: AppButton(
            width: MediaQuery.sizeOf(context).width - 40,
            label: '상담 상품 등록하기',
            icon: true,
            iconSize: 14,
            onPressed: onAddTap,
          ),
        ),
        if (warningSheet != null) Positioned.fill(child: warningSheet!),
      ],
    );
  }
}

class SellerEmptyProductCard extends StatelessWidget {
  const SellerEmptyProductCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width - 40,
      height: 70,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.coolGray50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 16, color: AppColors.gray600),
          const SizedBox(width: 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '아직 등록된 상담 상품이 없어요.',
                style: AppTextStyles.body12SemiBold.copyWith(
                  color: AppColors.gray800,
                ),
              ),
              Text(
                '고객에게 보여질 상담 상품을 등록해보세요.',
                style: AppTextStyles.body12Regular.copyWith(
                  color: AppColors.gray500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SellerProductSummaryCard extends StatelessWidget {
  const SellerProductSummaryCard({
    super.key,
    required this.product,
    required this.onEditTap,
    required this.onDeleteTap,
    required this.onSellingChanged,
  });

  final SellerConsultProduct product;
  final VoidCallback onEditTap;
  final VoidCallback onDeleteTap;
  final VoidCallback onSellingChanged;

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
            product.type == SellerProductType.time ? '시간제 상담' : '질문제 상담',
            style: AppTextStyles.title14SemiBold.copyWith(
              color: AppColors.gray800,
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, thickness: 1, color: AppColors.coolGray200),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                product.isSelling ? '판매중' : '판매중지',
                style: AppTextStyles.body12Regular.copyWith(
                  color: product.isSelling
                      ? AppColors.primary500
                      : AppColors.gray500,
                ),
              ),
              const SizedBox(width: 8),
              ToggleButton(
                value: product.isSelling,
                onChanged: (_) => onSellingChanged(),
              ),
              const Spacer(),
              _ProductSmallButton(
                label: '삭제',
                neutral: true,
                onTap: onDeleteTap,
              ),
              const SizedBox(width: 4),
              _ProductSmallButton(label: '수정', onTap: onEditTap),
            ],
          ),
        ],
      ),
    );
  }
}

enum SellerProductWarningType {
  delete,
  stopSelling;

  String title(String productTitle) {
    return switch (this) {
      SellerProductWarningType.delete => '$productTitle을 삭제할까요?',
      SellerProductWarningType.stopSelling => '$productTitle을 판매 중지할까요?',
    };
  }

  String get description {
    return switch (this) {
      SellerProductWarningType.delete => '삭제한 상품은 복구할 수 없습니다.',
      SellerProductWarningType.stopSelling =>
        '판매를 중지하면 새로운 예약을 받을 수 없습니다.\n기존 예약은 그대로 유지됩니다.',
    };
  }

  String get confirmLabel {
    return switch (this) {
      SellerProductWarningType.delete => '삭제',
      SellerProductWarningType.stopSelling => '판매 중지',
    };
  }

  Color get confirmColor {
    return switch (this) {
      SellerProductWarningType.delete => AppColors.red500,
      SellerProductWarningType.stopSelling => AppColors.primary500,
    };
  }

  Color get iconColor {
    return switch (this) {
      SellerProductWarningType.delete => AppColors.red500,
      SellerProductWarningType.stopSelling => AppColors.primary500,
    };
  }
}

class SellerProductWarningSheet extends StatelessWidget {
  const SellerProductWarningSheet({
    super.key,
    required this.type,
    required this.product,
    required this.onCancel,
    required this.onConfirm,
  });

  final SellerProductWarningType type;
  final SellerConsultProduct product;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final productTitle = product.type == SellerProductType.time
        ? '시간제 상담'
        : '질문제 상담';

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onCancel,
            child: ColoredBox(color: AppColors.black.withValues(alpha: 0.5)),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            width: MediaQuery.sizeOf(context).width,
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
            decoration: const BoxDecoration(
              color: AppColors.baseWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIcon(
                  name: AppIconName.attention,
                  size: 60,
                  color: type.iconColor,
                ),
                const SizedBox(height: 8),
                Text(
                  type.title(productTitle),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.title18SemiBold.copyWith(
                    color: AppColors.primary900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  type.description,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body12Regular.copyWith(
                    color: AppColors.gray600,
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    AppButton(
                      width: (MediaQuery.sizeOf(context).width - 48) / 2,
                      label: '취소',
                      type: AppButtonType.neutral,
                      size: AppButtonSize.small,
                      onPressed: onCancel,
                    ),
                    const SizedBox(width: 8),
                    SellerProductWarningConfirmButton(
                      label: type.confirmLabel,
                      color: type.confirmColor,
                      onTap: onConfirm,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SellerProductWarningConfirmButton extends StatelessWidget {
  const SellerProductWarningConfirmButton({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: (MediaQuery.sizeOf(context).width - 48) / 2,
        height: 60,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: AppTextStyles.title16SemiBold.copyWith(
            color: AppColors.primary50,
          ),
        ),
      ),
    );
  }
}

class _ProductSmallButton extends StatelessWidget {
  const _ProductSmallButton({
    required this.label,
    required this.onTap,
    this.neutral = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool neutral;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: neutral ? AppColors.gray200 : AppColors.primary200,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          style: AppTextStyles.body12Medium.copyWith(
            color: neutral ? AppColors.gray600 : AppColors.primary500,
          ),
        ),
      ),
    );
  }
}

class SellerProductCommonQuestionStep extends StatelessWidget {
  const SellerProductCommonQuestionStep({
    super.key,
    required this.topicEnabled,
    required this.situationEnabled,
    required this.topicControllers,
    required this.extraQuestionControllers,
    required this.onBack,
    required this.onTopicToggle,
    required this.onSituationToggle,
    required this.onAddTopicTap,
    required this.onAddExtraQuestionTap,
    required this.onChanged,
    required this.onRegisterTap,
  });

  final bool topicEnabled;
  final bool situationEnabled;
  final List<TextEditingController> topicControllers;
  final List<TextEditingController> extraQuestionControllers;
  final VoidCallback onBack;
  final ValueChanged<bool> onTopicToggle;
  final ValueChanged<bool> onSituationToggle;
  final VoidCallback onAddTopicTap;
  final VoidCallback onAddExtraQuestionTap;
  final ValueChanged<String> onChanged;
  final VoidCallback onRegisterTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 110),
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              children: [
                const SellerMockStatusBar(),
                NavBarTop(title: '상담 상품 관리', onBack: onBack),
                const BookingProgressBar(currentStep: 4, totalSteps: 4),
                const SizedBox(height: 20),
                SizedBox(
                  width: MediaQuery.sizeOf(context).width - 40,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '사전 질문 설정',
                        style: AppTextStyles.title18SemiBold.copyWith(
                          color: AppColors.gray900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '상담 전 고객에게 미리 확인할 질문을 등록해주세요.',
                        style: AppTextStyles.body12Regular.copyWith(
                          color: AppColors.gray600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.gray50,
                      ),
                      const SizedBox(height: 20),
                      SellerCommonQuestionBlock(
                        title: '상담 주제',
                        helperText: '최대 3개까지 등록 가능하며, “기타" 항목은 자동으로 추가됩니다.',
                        enabled: topicEnabled,
                        controllers: topicControllers,
                        placeholder: '예) 연애운, 재회운, 합격운',
                        onToggle: onTopicToggle,
                        onAddTap: onAddTopicTap,
                        onChanged: onChanged,
                      ),
                      const SizedBox(height: 20),
                      SellerCommonSwitchRow(
                        title: '현재 상황',
                        helperText: '고객이 현재 상황과 고민을 자유롭게 작성해요.',
                        enabled: situationEnabled,
                        onToggle: onSituationToggle,
                      ),
                    ],
                  ),
                ),
                const _FullDivision(),
                SizedBox(
                  width: MediaQuery.sizeOf(context).width - 40,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '추가 질문',
                        style: AppTextStyles.title18SemiBold.copyWith(
                          color: AppColors.gray900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '필요한 질문이 있다면 직접 추가해주세요.',
                        style: AppTextStyles.body12Regular.copyWith(
                          color: AppColors.gray600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      for (
                        var index = 0;
                        index < extraQuestionControllers.length;
                        index++
                      ) ...[
                        ReservationInput(
                          scrollPadding: const EdgeInsets.fromLTRB(
                            20,
                            20,
                            20,
                            150,
                          ),
                          width: double.infinity,
                          label: '',
                          showLabel: false,
                          reserveMessageSpace: false,
                          placeholder: '예) 타로를 통해 알고 싶은 내용',
                          controller: extraQuestionControllers[index],
                          onChanged: onChanged,
                          state: extraQuestionControllers[index].text.isEmpty
                              ? ReservationInputState.empty
                              : ReservationInputState.filled,
                        ),
                        const SizedBox(height: 8),
                      ],
                      AddQuestionButton(
                        label: '추가하기',
                        onTap: onAddExtraQuestionTap,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SellerProductBottomActionBar(label: '등록하기', onPressed: onRegisterTap),
      ],
    );
  }
}

class SellerProductBottomActionBar extends StatelessWidget {
  const SellerProductBottomActionBar({
    super.key,
    required this.label,
    required this.onPressed,
  });
  final String label;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Positioned(
    left: 0,
    right: 0,
    bottom: 0,
    child: ColoredBox(
      key: const Key('seller-product-action-surface'),
      color: AppColors.baseWhite,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: AppButton(
            label: label,
            onPressed: onPressed,
            width: double.infinity,
          ),
        ),
      ),
    ),
  );
}

class SellerCommonQuestionBlock extends StatelessWidget {
  const SellerCommonQuestionBlock({
    super.key,
    required this.title,
    required this.helperText,
    required this.enabled,
    required this.controllers,
    required this.placeholder,
    required this.onToggle,
    required this.onAddTap,
    required this.onChanged,
  });

  final String title;
  final String helperText;
  final bool enabled;
  final List<TextEditingController> controllers;
  final String placeholder;
  final ValueChanged<bool> onToggle;
  final VoidCallback onAddTap;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SellerCommonSwitchRow(
          title: title,
          helperText: helperText,
          enabled: enabled,
          onToggle: onToggle,
        ),
        if (enabled) ...[
          const SizedBox(height: 10),
          for (var index = 0; index < controllers.length; index++) ...[
            ReservationInput(
              scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 150),
              width: double.infinity,
              label: '',
              showLabel: false,
              reserveMessageSpace: false,
              placeholder: placeholder,
              controller: controllers[index],
              onChanged: onChanged,
              state: controllers[index].text.isEmpty
                  ? ReservationInputState.empty
                  : ReservationInputState.filled,
            ),
            const SizedBox(height: 8),
          ],
          AddQuestionButton(
            label: '추가하기',
            state: controllers.length >= 3
                ? AddQuestionButtonState.disabled
                : AddQuestionButtonState.normal,
            onTap: onAddTap,
          ),
        ],
      ],
    );
  }
}

class SellerCommonSwitchRow extends StatelessWidget {
  const SellerCommonSwitchRow({
    super.key,
    required this.title,
    required this.helperText,
    required this.enabled,
    required this.onToggle,
  });

  final String title;
  final String helperText;
  final bool enabled;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: AppTextStyles.title16SemiBold.copyWith(
                  color: AppColors.gray800,
                ),
              ),
              const SizedBox(width: 16),
              ToggleButton(value: enabled, onChanged: onToggle),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            helperText,
            style: AppTextStyles.body12Regular.copyWith(
              color: AppColors.gray500,
            ),
          ),
        ],
      ),
    );
  }
}

class SellerProductTypeStep extends StatelessWidget {
  const SellerProductTypeStep({
    super.key,
    required this.selectedType,
    required this.onBack,
    required this.onTypeChanged,
    required this.onNextTap,
  });

  final SellerProductType selectedType;
  final VoidCallback onBack;
  final ValueChanged<SellerProductType> onTypeChanged;
  final VoidCallback onNextTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            const SellerMockStatusBar(),
            NavBarTop(title: '상담 상품 관리', onBack: onBack),
            const BookingProgressBar(currentStep: 1, totalSteps: 4),
            const SizedBox(height: 20),
            SizedBox(
              width: MediaQuery.sizeOf(context).width - 40,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '상품 유형 선택',
                    style: AppTextStyles.title18SemiBold.copyWith(
                      color: AppColors.gray900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '시간제 상담과 질문제 상담 중 원하는 상품 유형을 선택해주세요.',
                    style: AppTextStyles.body12Regular.copyWith(
                      color: AppColors.gray600,
                    ),
                  ),
                  const SizedBox(height: 22),
                  for (final type in SellerProductType.values) ...[
                    TypeListCard(
                      width: double.infinity,
                      title: type.title,
                      price: '',
                      description: type.description,
                      selected: selectedType == type,
                      onTap: () => onTypeChanged(type),
                    ),
                    if (type != SellerProductType.values.last)
                      const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ],
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 42,
          child: AppButton(
            width: MediaQuery.sizeOf(context).width - 40,
            label: '다음',
            onPressed: onNextTap,
          ),
        ),
      ],
    );
  }
}

class SellerTimeProductOptionStep extends StatelessWidget {
  const SellerTimeProductOptionStep({
    super.key,
    required this.minutes,
    required this.priceControllers,
    required this.descriptionControllers,
    required this.canNext,
    required this.optionIndexForMinute,
    required this.onBack,
    required this.onChanged,
    required this.onNextTap,
  });

  final List<int> minutes;
  final List<TextEditingController> priceControllers;
  final List<TextEditingController> descriptionControllers;
  final bool canNext;
  final int Function(int minutes) optionIndexForMinute;
  final VoidCallback onBack;
  final ValueChanged<String> onChanged;
  final VoidCallback onNextTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 110),
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              children: [
                const SellerMockStatusBar(),
                NavBarTop(title: '상담 상품 관리', onBack: onBack),
                const BookingProgressBar(currentStep: 3, totalSteps: 4),
                const SizedBox(height: 20),
                SizedBox(
                  width: MediaQuery.sizeOf(context).width - 40,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '옵션 정보 입력',
                        style: AppTextStyles.title18SemiBold.copyWith(
                          color: AppColors.gray900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '선택한 상담 시간별 가격과 설명을 입력해주세요.',
                        style: AppTextStyles.body12Regular.copyWith(
                          color: AppColors.gray600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.gray50,
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
                for (var index = 0; index < minutes.length; index++) ...[
                  SellerTimeOptionEditor(
                    minutes: minutes[index],
                    priceController:
                        priceControllers[optionIndexForMinute(minutes[index])],
                    descriptionController:
                        descriptionControllers[optionIndexForMinute(
                          minutes[index],
                        )],
                    onChanged: onChanged,
                  ),
                  if (index != minutes.length - 1) const _FullDivision(),
                ],
              ],
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 42,
          child: AppButton(
            width: MediaQuery.sizeOf(context).width - 40,
            label: '다음',
            state: canNext ? AppButtonState.normal : AppButtonState.disabled,
            onPressed: canNext ? onNextTap : null,
          ),
        ),
      ],
    );
  }
}

class SellerTimeProductInfoStep extends StatelessWidget {
  const SellerTimeProductInfoStep({
    super.key,
    required this.nameController,
    required this.descriptionController,
    required this.selectedMinutes,
    required this.selectedContactMethods,
    required this.canNext,
    required this.onBack,
    required this.onChanged,
    required this.onMinuteToggle,
    required this.onContactMethodToggle,
    required this.onNextTap,
  });

  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final Set<int> selectedMinutes;
  final Set<String> selectedContactMethods;
  final bool canNext;
  final VoidCallback onBack;
  final ValueChanged<String> onChanged;
  final ValueChanged<int> onMinuteToggle;
  final ValueChanged<String> onContactMethodToggle;
  final VoidCallback onNextTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 110),
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              children: [
                const SellerMockStatusBar(),
                NavBarTop(title: '상담 상품 관리', onBack: onBack),
                const BookingProgressBar(currentStep: 2, totalSteps: 4),
                const SizedBox(height: 20),
                SizedBox(
                  width: MediaQuery.sizeOf(context).width - 40,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '시간제 상담 등록',
                        style: AppTextStyles.title18SemiBold.copyWith(
                          color: AppColors.gray900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '시간제 상담에 대한 정보를 입력해주세요.',
                        style: AppTextStyles.body12Regular.copyWith(
                          color: AppColors.gray600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.gray50,
                      ),
                      const SizedBox(height: 20),
                      ReservationInput(
                        scrollPadding: const EdgeInsets.fromLTRB(
                          20,
                          20,
                          20,
                          150,
                        ),
                        width: double.infinity,
                        label: '상품명',
                        placeholder: '예) 시간제 타로',
                        controller: nameController,
                        onChanged: onChanged,
                        state: nameController.text.isEmpty
                            ? ReservationInputState.empty
                            : ReservationInputState.filled,
                      ),
                      const SizedBox(height: 16),
                      ReservationInput(
                        scrollPadding: const EdgeInsets.fromLTRB(
                          20,
                          20,
                          20,
                          150,
                        ),
                        width: double.infinity,
                        label: '상품 설명',
                        placeholder: '예) 원하는 상담 시간에 따라 상품을 선택해주세요.',
                        height: ReservationInputHeight.high,
                        controller: descriptionController,
                        onChanged: onChanged,
                        state: descriptionController.text.isEmpty
                            ? ReservationInputState.empty
                            : ReservationInputState.filled,
                      ),
                    ],
                  ),
                ),
                const _FullDivision(),
                SizedBox(
                  width: MediaQuery.sizeOf(context).width - 40,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '상담 시간',
                        style: AppTextStyles.title18SemiBold.copyWith(
                          color: AppColors.gray900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '원하는 상담 시간을 설정해주세요.',
                        style: AppTextStyles.body12Regular.copyWith(
                          color: AppColors.gray600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Divider(height: 1, color: AppColors.gray50),
                      const SizedBox(height: 20),
                      for (final minutes
                          in (selectedMinutes.toList()..sort())) ...[
                        Container(
                          height: 43,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.coolGray200),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '$minutes분',
                                  style: AppTextStyles.body12Medium.copyWith(
                                    color: AppColors.gray700,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => onMinuteToggle(minutes),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.gray200,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '삭제',
                                    style: AppTextStyles.body12Medium.copyWith(
                                      color: AppColors.gray600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      AddQuestionButton(
                        label: '상담 시간 추가',
                        onTap: () async {
                          final minutes = await showModalBottomSheet<int>(
                            context: context,
                            isScrollControlled: true,
                            useSafeArea: true,
                            backgroundColor: AppColors.baseWhite,
                            constraints: const BoxConstraints(
                              maxWidth: double.infinity,
                            ),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(12),
                              ),
                            ),
                            builder: (_) => SellerDurationSheet(
                              existingMinutes: selectedMinutes,
                            ),
                          );
                          if (context.mounted &&
                              minutes != null &&
                              !selectedMinutes.contains(minutes)) {
                            onMinuteToggle(minutes);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const _FullDivision(),
                _SelectableButtonSection<String>(
                  title: '상담 방식',
                  description: '원하는 상담 방식을 선택해주세요.(복수 선택 가능)',
                  values: const ['전화', '카톡'],
                  selectedValues: selectedContactMethods,
                  labelFor: (method) => method,
                  onToggle: onContactMethodToggle,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 42,
          child: AppButton(
            width: MediaQuery.sizeOf(context).width - 40,
            label: '다음',
            state: canNext ? AppButtonState.normal : AppButtonState.disabled,
            onPressed: canNext ? onNextTap : null,
          ),
        ),
      ],
    );
  }
}

class _SelectableButtonSection<T> extends StatelessWidget {
  const _SelectableButtonSection({
    required this.title,
    required this.description,
    required this.values,
    required this.selectedValues,
    required this.labelFor,
    required this.onToggle,
  });

  final String title;
  final String description;
  final List<T> values;
  final Set<T> selectedValues;
  final String Function(T value) labelFor;
  final ValueChanged<T> onToggle;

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
          Row(
            children: [
              for (var index = 0; index < values.length; index++) ...[
                Expanded(
                  child: ContactMethodButton(
                    label: labelFor(values[index]),
                    width: double.infinity,
                    state: selectedValues.contains(values[index])
                        ? ContactMethodButtonState.selected
                        : ContactMethodButtonState.normal,
                    onTap: () => onToggle(values[index]),
                  ),
                ),
                if (index != values.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class SellerQuestionProductInfoStep extends StatelessWidget {
  const SellerQuestionProductInfoStep({
    super.key,
    required this.nameController,
    required this.descriptionController,
    required this.canNext,
    required this.onBack,
    required this.onChanged,
    required this.onNextTap,
  });

  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final bool canNext;
  final VoidCallback onBack;
  final ValueChanged<String> onChanged;
  final VoidCallback onNextTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            const SellerMockStatusBar(),
            NavBarTop(title: '상담 상품 관리', onBack: onBack),
            const BookingProgressBar(currentStep: 2, totalSteps: 4),
            const SizedBox(height: 20),
            SizedBox(
              width: MediaQuery.sizeOf(context).width - 40,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '질문제 상담 등록',
                    style: AppTextStyles.title18SemiBold.copyWith(
                      color: AppColors.gray900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '질문제 상담에 대한 정보를 입력해주세요.',
                    style: AppTextStyles.body12Regular.copyWith(
                      color: AppColors.gray600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.gray50,
                  ),
                  const SizedBox(height: 20),
                  ReservationInput(
                    scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 150),
                    width: double.infinity,
                    label: '상품명',
                    placeholder: '예) 질문제 타로',
                    controller: nameController,
                    onChanged: onChanged,
                    state: nameController.text.isEmpty
                        ? ReservationInputState.empty
                        : ReservationInputState.filled,
                  ),
                  const SizedBox(height: 16),
                  ReservationInput(
                    scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 150),
                    width: double.infinity,
                    label: '상품 설명',
                    placeholder: '예) 원하는 상담 시간에 따라 상품을 선택해주세요.',
                    height: ReservationInputHeight.high,
                    controller: descriptionController,
                    onChanged: onChanged,
                    state: descriptionController.text.isEmpty
                        ? ReservationInputState.empty
                        : ReservationInputState.filled,
                  ),
                ],
              ),
            ),
          ],
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 42,
          child: AppButton(
            width: MediaQuery.sizeOf(context).width - 40,
            label: '다음',
            state: canNext ? AppButtonState.normal : AppButtonState.disabled,
            onPressed: canNext ? onNextTap : null,
          ),
        ),
      ],
    );
  }
}

class SellerQuestionProductPriceStep extends StatelessWidget {
  const SellerQuestionProductPriceStep({
    super.key,
    required this.priceController,
    required this.maxQuestionController,
    required this.canNext,
    required this.onBack,
    required this.onChanged,
    required this.onNextTap,
  });

  final TextEditingController priceController;
  final TextEditingController maxQuestionController;
  final bool canNext;
  final VoidCallback onBack;
  final ValueChanged<String> onChanged;
  final VoidCallback onNextTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            const SellerMockStatusBar(),
            NavBarTop(title: '상담 상품 관리', onBack: onBack),
            const BookingProgressBar(currentStep: 3, totalSteps: 4),
            const SizedBox(height: 20),
            SizedBox(
              width: MediaQuery.sizeOf(context).width - 40,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '질문 가격 설정',
                    style: AppTextStyles.title18SemiBold.copyWith(
                      color: AppColors.gray900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '질문 개수와 가격을 설정해주세요.',
                    style: AppTextStyles.body12Regular.copyWith(
                      color: AppColors.gray600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.gray50,
                  ),
                  const SizedBox(height: 20),
                  ReservationInput(
                    scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 150),
                    width: double.infinity,
                    label: '질문 1개당 가격',
                    placeholder: '숫자만 입력해주세요.',
                    controller: priceController,
                    onChanged: onChanged,
                    state: priceController.text.isEmpty
                        ? ReservationInputState.empty
                        : ReservationInputState.filled,
                  ),
                  const SizedBox(height: 16),
                  ReservationInput(
                    scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 150),
                    width: double.infinity,
                    label: '최대 질문 개수',
                    placeholder: '숫자만 입력해주세요.',
                    controller: maxQuestionController,
                    onChanged: onChanged,
                    state: maxQuestionController.text.isEmpty
                        ? ReservationInputState.empty
                        : ReservationInputState.filled,
                  ),
                ],
              ),
            ),
          ],
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 42,
          child: AppButton(
            width: MediaQuery.sizeOf(context).width - 40,
            label: '다음',
            state: canNext ? AppButtonState.normal : AppButtonState.disabled,
            onPressed: canNext ? onNextTap : null,
          ),
        ),
      ],
    );
  }
}

class SellerTimeOptionEditor extends StatelessWidget {
  const SellerTimeOptionEditor({
    super.key,
    required this.minutes,
    required this.priceController,
    required this.descriptionController,
    required this.onChanged,
  });

  final int minutes;
  final TextEditingController priceController;
  final TextEditingController descriptionController;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width - 40,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _MinuteBadge(minutes: minutes),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ReservationInput(
              scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 150),
              label: '가격',
              placeholder: '숫자만 입력해주세요.',
              controller: priceController,
              onChanged: onChanged,
              state: priceController.text.isEmpty
                  ? ReservationInputState.empty
                  : ReservationInputState.filled,
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ReservationInput(
              scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 150),
              width: double.infinity,
              label: '옵션 설명',
              placeholder: '예) 질문 1~2개 답변 확인용',
              height: ReservationInputHeight.high,
              controller: descriptionController,
              onChanged: onChanged,
              state: descriptionController.text.isEmpty
                  ? ReservationInputState.empty
                  : ReservationInputState.filled,
            ),
          ),
        ],
      ),
    );
  }
}

class _MinuteBadge extends StatelessWidget {
  const _MinuteBadge({required this.minutes});

  final int minutes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary200,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '$minutes분 상담',
        style: AppTextStyles.caption10SemiBold.copyWith(
          color: AppColors.primary500,
        ),
      ),
    );
  }
}

class _FullDivision extends StatelessWidget {
  const _FullDivision();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 28),
      child: SizedBox(
        width: double.infinity,
        height: 8,
        child: ColoredBox(color: AppColors.gray50),
      ),
    );
  }
}
