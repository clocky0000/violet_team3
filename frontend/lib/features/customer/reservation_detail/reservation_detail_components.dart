import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/booking_info_card.dart';
import '../../../core/widgets/caution_panel.dart';
import '../../../core/widgets/nav_bar_top.dart';
import 'reservation_detail_api.dart';

class ReservationDetailHeader extends StatelessWidget {
  const ReservationDetailHeader({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return NavBarTop(title: '예약 정보 확인', onBack: onBack);
  }
}

class ReservationDetailContent extends StatelessWidget {
  const ReservationDetailContent({
    super.key,
    required this.detail,
    this.refundInfo,
  });

  final ReservationDetail detail;
  final ReservationRefundInfo? refundInfo;

  @override
  Widget build(BuildContext context) {
    final isCanceled = detail.status == ReservationDetailStatus.canceled;
    final isCancelRequested =
        detail.status == ReservationDetailStatus.cancelRequested;

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 28, 0, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ApprovalIntro(
                  status: detail.status,
                  refundAmount: detail.product.price,
                ),
                if (!isCanceled) ...[
                  const SizedBox(height: 40),
                  ReservationStepProgress(status: detail.status),
                  if (isCancelRequested) ...[
                    const SizedBox(height: 20),
                    const CautionPanel(
                      width: double.infinity,
                      title: '취소 요청 확인 중',
                      body: '상담사가 예약 취소 요청을 확인하고 있어요.\n결과가 나오면 안내해드릴게요.',
                      tone: CautionPanelTone.primary,
                    ),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 28),
          const _Division(),
          const SizedBox(height: 28),
          _InfoSection(
            title: '상담 상품 정보',
            child: BookingInfoCard.price(
              width: double.infinity,
              rows: [
                BookingInfoRow(title: '상담 종류', value: detail.product.type),
                BookingInfoRow(title: '상담 시간', value: detail.product.duration),
              ],
              totalLabel: '결제 금액',
              totalValue: detail.product.price,
            ),
          ),
          if (refundInfo != null && refundInfo!.hasPayment) ...[
            const SizedBox(height: 28),
            const _Division(),
            const SizedBox(height: 28),
            _RefundInfoSection(refundInfo: refundInfo!),
          ],
          const SizedBox(height: 28),
          const _Division(),
          const SizedBox(height: 28),
          _InfoSection(
            title: '예약 일정',
            child: BookingInfoCard(
              width: double.infinity,
              textSize: BookingInfoCardTextSize.title14,
              rows: [
                BookingInfoRow(title: '날짜', value: detail.schedule.date),
                if (!detail.product.type.contains('질문'))
                  BookingInfoRow(title: '시간', value: detail.schedule.time),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const _Division(),
          const SizedBox(height: 28),
          _InfoSection(
            title: '예약자 정보',
            child: BookingInfoCard(
              width: double.infinity,
              textSize: BookingInfoCardTextSize.title14,
              rows: [
                BookingInfoRow(title: '예약자명', value: detail.customer.name),
                BookingInfoRow(
                  title: '상담 방식',
                  value: detail.customer.contactMethod,
                ),
                BookingInfoRow(
                  title: '상담 연락처',
                  value: detail.customer.consultationContact,
                ),
                BookingInfoRow(
                  title: '예약 안내 연락처',
                  value: detail.customer.guideContact,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RefundInfoSection extends StatelessWidget {
  const _RefundInfoSection({required this.refundInfo});

  final ReservationRefundInfo refundInfo;

  @override
  Widget build(BuildContext context) {
    return _InfoSection(
      title: '결제/환불 정보',
      child: Column(
        children: [
          BookingInfoCard(
            width: double.infinity,
            textSize: BookingInfoCardTextSize.title14,
            rows: [
              BookingInfoRow(title: '결제 상태', value: refundInfo.paymentStatus),
              BookingInfoRow(
                title: '결제 금액',
                value: _formatWon(refundInfo.originalAmount),
              ),
              BookingInfoRow(
                title: '환불 완료',
                value: _formatWon(refundInfo.refundedAmount),
              ),
              BookingInfoRow(
                title: '환불 가능',
                value: _formatWon(refundInfo.refundableAmount),
              ),
            ],
          ),
          if (refundInfo.refunds.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final refund in refundInfo.refunds) ...[
              _RefundItemCard(refund: refund),
              if (refund != refundInfo.refunds.last) const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }
}

class _RefundItemCard extends StatelessWidget {
  const _RefundItemCard({required this.refund});

  final ReservationRefundItem refund;

  @override
  Widget build(BuildContext context) {
    final time = refund.completedAt.isNotEmpty
        ? refund.completedAt
        : refund.requestedAt;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.coolGray50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _formatWon(refund.amount),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title14SemiBold.copyWith(
                    color: AppColors.gray900,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                refund.status,
                style: AppTextStyles.body12Medium.copyWith(
                  color: refund.status == '실패'
                      ? AppColors.red500
                      : AppColors.primary500,
                ),
              ),
            ],
          ),
          if (refund.reason.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              refund.reason,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body12Regular.copyWith(
                color: AppColors.gray700,
              ),
            ),
          ],
          if (time.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              time,
              style: AppTextStyles.body12Regular.copyWith(
                color: AppColors.gray500,
              ),
            ),
          ],
          if (refund.failureMessage.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              refund.failureMessage,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body12Regular.copyWith(
                color: AppColors.red500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

String _formatWon(int amount) {
  final text = amount.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );
  return '$text원';
}

class ReservationStepProgress extends StatelessWidget {
  const ReservationStepProgress({super.key, required this.status});

  final ReservationDetailStatus status;

  @override
  Widget build(BuildContext context) {
    final isConfirmed = status == ReservationDetailStatus.confirmed;
    final isCancelRequested = status == ReservationDetailStatus.cancelRequested;

    return SizedBox(
      height: 62,
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          children: [
            Positioned(
              left: 33,
              right: 33,
              top: 11,
              child: Container(height: 2, color: AppColors.coolGray200),
            ),
            Positioned(
              left: 33,
              right: isConfirmed || isCancelRequested
                  ? 33
                  : constraints.maxWidth / 2,
              top: 11,
              child: Container(height: 2, color: AppColors.primary500),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _StepItem(
                  number: '1',
                  label: '결제 완료',
                  state: _StepState.done,
                ),
                _StepItem(
                  number: '2',
                  label: '승인 대기',
                  state: isConfirmed || isCancelRequested
                      ? _StepState.done
                      : _StepState.active,
                ),
                _StepItem(
                  number: '3',
                  label: '예약 확정',
                  state: isConfirmed || isCancelRequested
                      ? _StepState.active
                      : _StepState.waiting,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ReservationDetailBottomBar extends StatelessWidget {
  const ReservationDetailBottomBar({
    super.key,
    required this.status,
    required this.onCancelTap,
    required this.onTimeChangeTap,
    required this.onRefundRequestTap,
  });

  final ReservationDetailStatus status;
  final VoidCallback onCancelTap;
  final VoidCallback onTimeChangeTap;
  final VoidCallback onRefundRequestTap;

  @override
  Widget build(BuildContext context) {
    if (status == ReservationDetailStatus.canceled) {
      return const SizedBox.shrink();
    }

    if (status == ReservationDetailStatus.cancelRequested) {
      return ColoredBox(
        color: AppColors.baseWhite,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
          child: AppButton(
            label: '예약 취소 요청',
            width: double.infinity,
            state: AppButtonState.disabled,
          ),
        ),
      );
    }

    if (status == ReservationDetailStatus.confirmed) {
      return ColoredBox(
        color: AppColors.baseWhite,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  label: '예약 취소 요청',
                  type: AppButtonType.secondary,
                  size: AppButtonSize.small,
                  width: double.infinity,
                  onPressed: onRefundRequestTap,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  label: '시간 변경 요청',
                  size: AppButtonSize.small,
                  width: double.infinity,
                  onPressed: onTimeChangeTap,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ColoredBox(
      color: AppColors.baseWhite,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        child: Row(
          children: [
            Expanded(
              child: AppButton(
                label: '예약 취소',
                type: AppButtonType.neutral,
                size: AppButtonSize.small,
                width: double.infinity,
                onPressed: onCancelTap,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppButton(
                label: '시간 변경',
                size: AppButtonSize.small,
                width: double.infinity,
                onPressed: onTimeChangeTap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReservationScheduleChangeBottomBar extends StatelessWidget {
  const ReservationScheduleChangeBottomBar({
    super.key,
    required this.enabled,
    required this.onCancelTap,
    this.onCompleteTap,
  });

  final bool enabled;
  final VoidCallback onCancelTap;
  final VoidCallback? onCompleteTap;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.baseWhite,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        child: Row(
          children: [
            Expanded(
              child: AppButton(
                label: '취소',
                type: AppButtonType.neutral,
                size: AppButtonSize.small,
                width: double.infinity,
                onPressed: onCancelTap,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppButton(
                label: '변경 완료',
                size: AppButtonSize.small,
                width: double.infinity,
                state: enabled
                    ? AppButtonState.normal
                    : AppButtonState.disabled,
                onPressed: enabled ? onCompleteTap : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReservationCancelCompleteSheet extends StatelessWidget {
  const ReservationCancelCompleteSheet({
    super.key,
    required this.refundAmount,
    required this.onConfirm,
  });

  final String refundAmount;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onConfirm,
            child: ColoredBox(color: AppColors.black.withValues(alpha: 0.5)),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.baseWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppIcon(name: AppIconName.check, size: 60),
                  const SizedBox(height: 8),
                  Text(
                    '예약이 취소되었어요.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.title18SemiBold.copyWith(
                      color: AppColors.primary900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '결제 금액은 환불 처리됩니다.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body12Regular.copyWith(
                      color: AppColors.gray600,
                    ),
                  ),
                  const SizedBox(height: 28),
                  AppButton(
                    label: '확인',
                    size: AppButtonSize.small,
                    width: double.infinity,
                    onPressed: onConfirm,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ReservationTimeChangeCompleteSheet extends StatelessWidget {
  const ReservationTimeChangeCompleteSheet({
    super.key,
    required this.onConfirm,
  });

  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onConfirm,
            child: ColoredBox(color: AppColors.black.withValues(alpha: 0.5)),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.baseWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppIcon(name: AppIconName.check, size: 60),
                  const SizedBox(height: 8),
                  Text(
                    '예약 시간이 변경되었어요.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.title18SemiBold.copyWith(
                      color: AppColors.primary900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '변경된 일정으로 상담사의 승인을 기다려주세요.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body12Regular.copyWith(
                      color: AppColors.gray600,
                    ),
                  ),
                  const SizedBox(height: 28),
                  AppButton(
                    label: '확인',
                    size: AppButtonSize.small,
                    width: double.infinity,
                    onPressed: onConfirm,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ReservationCancelRequestCompleteSheet extends StatelessWidget {
  const ReservationCancelRequestCompleteSheet({
    super.key,
    required this.onConfirm,
  });

  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onConfirm,
            child: ColoredBox(color: AppColors.black.withValues(alpha: 0.5)),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.baseWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppIcon(name: AppIconName.check, size: 60),
                  const SizedBox(height: 8),
                  Text(
                    '예약 취소 요청을 보냈어요.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.title18SemiBold.copyWith(
                      color: AppColors.primary900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '상담사가 요청을 확인한 후 결과를 안내해드려요.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body12Regular.copyWith(
                      color: AppColors.gray600,
                    ),
                  ),
                  const SizedBox(height: 28),
                  AppButton(
                    label: '확인',
                    size: AppButtonSize.small,
                    width: double.infinity,
                    onPressed: onConfirm,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReservationSheetTextField extends StatelessWidget {
  const _ReservationSheetTextField({
    required this.label,
    required this.hintText,
    required this.controller,
    required this.onChanged,
    this.maxLines = 1,
  });

  final String label;
  final String hintText;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: AppTextStyles.title14SemiBold.copyWith(
              color: AppColors.gray800,
            ),
          ),
          const SizedBox(height: 8),
        ],
        TextField(
          controller: controller,
          maxLines: maxLines,
          minLines: maxLines,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AppTextStyles.body12Regular.copyWith(
              color: AppColors.gray300,
            ),
            filled: true,
            fillColor: AppColors.baseWhite,
            contentPadding: const EdgeInsets.all(16),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.gray200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.primary500),
            ),
          ),
          style: AppTextStyles.body12Regular.copyWith(color: AppColors.gray900),
        ),
      ],
    );
  }
}

class ReservationWarningSheet extends StatelessWidget {
  const ReservationWarningSheet({
    super.key,
    required this.type,
    required this.onClose,
    required this.onConfirm,
  });

  final ReservationWarningType type;
  final VoidCallback onClose;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onClose,
            child: ColoredBox(color: AppColors.black.withValues(alpha: 0.5)),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.baseWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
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
                    type.title,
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
                      Expanded(
                        child: AppButton(
                          label: '닫기',
                          type: AppButtonType.neutral,
                          size: AppButtonSize.small,
                          width: double.infinity,
                          onPressed: onClose,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _WarningConfirmButton(
                          label: type.confirmLabel,
                          color: type.confirmColor,
                          textColor: type.confirmTextColor,
                          onTap: onConfirm,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ReservationTimeChangeConfirmSheet extends StatelessWidget {
  const ReservationTimeChangeConfirmSheet({
    super.key,
    required this.onClose,
    required this.onConfirm,
  });

  final VoidCallback onClose;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onClose,
            child: ColoredBox(color: AppColors.black.withValues(alpha: 0.5)),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.baseWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 40, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppIcon(
                    name: AppIconName.attention,
                    size: 80,
                    color: AppColors.primary500,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '예약 시간을 변경하시겠어요?',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.title18SemiBold.copyWith(
                      color: AppColors.primary900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '기존 예약 시간에서 다른 일정으로 선택 가능합니다.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body12Regular.copyWith(
                      color: AppColors.gray600,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: '닫기',
                          type: AppButtonType.neutral,
                          size: AppButtonSize.small,
                          width: double.infinity,
                          onPressed: onClose,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppButton(
                          label: '시간 변경',
                          size: AppButtonSize.small,
                          width: double.infinity,
                          onPressed: onConfirm,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ReservationCancelRequestSheet extends StatelessWidget {
  const ReservationCancelRequestSheet({
    super.key,
    required this.reasonController,
    required this.onClose,
    required this.onChanged,
    required this.onSubmit,
  });

  final TextEditingController reasonController;
  final VoidCallback onClose;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onClose,
            child: ColoredBox(color: AppColors.black.withValues(alpha: 0.5)),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.baseWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '예약 취소 요청 사유',
                    style: AppTextStyles.title16SemiBold.copyWith(
                      color: AppColors.gray800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _ReservationSheetTextField(
                    label: '',
                    hintText: '예) 예약 확정 후 시간 변경을 원해서',
                    controller: reasonController,
                    onChanged: onChanged,
                    maxLines: 4,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: '닫기',
                          type: AppButtonType.neutral,
                          size: AppButtonSize.small,
                          width: double.infinity,
                          onPressed: onClose,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppButton(
                          label: '예약 취소 요청',
                          size: AppButtonSize.small,
                          width: double.infinity,
                          onPressed: onSubmit,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

enum ReservationWarningType {
  cancel,
  timeChange;

  String get title {
    return switch (this) {
      ReservationWarningType.cancel => '예약을 취소하시겠어요?',
      ReservationWarningType.timeChange => '예약 시간을 변경하시겠어요?',
    };
  }

  String get description {
    return switch (this) {
      ReservationWarningType.cancel => '승인 대기 중인 예약은 취소 시 전액 환불됩니다.',
      ReservationWarningType.timeChange => '기존 예약 시간에서 다른 일정으로 선택 가능합니다.',
    };
  }

  String get confirmLabel {
    return switch (this) {
      ReservationWarningType.cancel => '예약 취소',
      ReservationWarningType.timeChange => '시간 변경',
    };
  }

  Color get iconColor {
    return switch (this) {
      ReservationWarningType.cancel => AppColors.red500,
      ReservationWarningType.timeChange => AppColors.primary500,
    };
  }

  Color get confirmColor {
    return switch (this) {
      ReservationWarningType.cancel => AppColors.red500,
      ReservationWarningType.timeChange => AppColors.primary500,
    };
  }

  Color get confirmTextColor {
    return switch (this) {
      ReservationWarningType.cancel => AppColors.primary50,
      ReservationWarningType.timeChange => AppColors.baseWhite,
    };
  }
}

class _ApprovalIntro extends StatelessWidget {
  const _ApprovalIntro({required this.status, required this.refundAmount});

  final ReservationDetailStatus status;
  final String refundAmount;

  @override
  Widget build(BuildContext context) {
    final isCanceled = status == ReservationDetailStatus.canceled;
    final isConfirmed =
        status == ReservationDetailStatus.confirmed ||
        status == ReservationDetailStatus.cancelRequested;

    return SizedBox(
      width: isConfirmed ? double.infinity : 202,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isCanceled
                ? '예약 취소 완료'
                : isConfirmed
                ? '예약 확정 단계'
                : '예약 승인 단계',
            style: AppTextStyles.title18SemiBold.copyWith(
              color: AppColors.primary500,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isCanceled
                ? '예약이 정상적으로 취소되었어요.\n결제 금액은 환불 처리됩니다.'
                : isConfirmed
                ? '상담 예약이 확정되었어요.\n예약 확정 후에는 환불 요청을 통해 취소를 요청할 수 있어요.'
                : '상담사가 예약을 확인한 후 승인하면,\n카카오톡으로 예약 확정 안내를 보내드려요.',
            style: AppTextStyles.body12Regular.copyWith(
              color: AppColors.gray700,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.title16SemiBold.copyWith(
              color: AppColors.gray900,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

enum _StepState { done, active, waiting }

class _StepItem extends StatelessWidget {
  const _StepItem({
    required this.number,
    required this.label,
    required this.state,
  });

  final String number;
  final String label;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final isActive = state == _StepState.active;
    final isWaiting = state == _StepState.waiting;
    final circleColor = isWaiting
        ? AppColors.coolGray200
        : AppColors.primary500;
    final labelColor = isActive ? AppColors.primary500 : AppColors.gray600;
    final labelStyle = isActive
        ? AppTextStyles.body12SemiBold
        : AppTextStyles.body12Medium;

    return SizedBox(
      width: 66,
      child: Column(
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: circleColor,
              shape: BoxShape.circle,
            ),
            child: isActive
                ? Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.baseWhite,
                      shape: BoxShape.circle,
                    ),
                  )
                : Text(
                    number,
                    style: AppTextStyles.body12Medium.copyWith(
                      color: AppColors.baseWhite,
                    ),
                  ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: labelStyle.copyWith(color: labelColor),
          ),
        ],
      ),
    );
  }
}

class _WarningConfirmButton extends StatelessWidget {
  const _WarningConfirmButton({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: AppTextStyles.title16SemiBold.copyWith(color: textColor),
        ),
      ),
    );
  }
}

class _Division extends StatelessWidget {
  const _Division();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.gray50,
      child: SizedBox(width: double.infinity, height: 8),
    );
  }
}
