import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/caution_panel.dart';
import '../../../core/widgets/nav_bar_top.dart';
import '../../../core/widgets/sub_button.dart';
import '../seller_components.dart';
import 'seller_cancel_request_detail_api.dart';

enum SellerCancelRequestAction { reject, approve }

const double _decisionBarHeight = 80;

class SellerCancelRequestDetailHeader extends StatelessWidget {
  const SellerCancelRequestDetailHeader({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SellerMockStatusBar(),
        NavBarTop(title: '예약 취소 요청', onBack: onBack),
      ],
    );
  }
}

class SellerCancelRequestDetailContent extends StatelessWidget {
  const SellerCancelRequestDetailContent({
    super.key,
    required this.detail,
    required this.onCopyContact,
  });

  final SellerCancelRequestDetail detail;
  final VoidCallback onCopyContact;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Section(
          child: Column(
            children: [
              _SectionTitleRow(
                title: '예약 취소 요청 사유',
                trailing: detail.requestedAt,
                large: true,
              ),
              const SizedBox(height: 20),
              _AnswerCard(answer: detail.cancelReason, justify: true),
            ],
          ),
        ),
        const _Division(),
        _Section(
          child: Column(
            children: [
              _SectionTitleRow(title: '상담 예약 정보', trailing: detail.receivedAt),
              const SizedBox(height: 10),
              _DetailInfoCard(detail: detail),
            ],
          ),
        ),
        const _Division(),
        _Section(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '사전 질문 답변',
                style: AppTextStyles.title18SemiBold.copyWith(
                  color: AppColors.gray900,
                ),
              ),
              const SizedBox(height: 20),
              _QuestionAnswerBlock(
                question: 'Q. 어떤 주제로 타로를 보고 싶은가요?',
                answer: detail.topicAnswer,
              ),
              const SizedBox(height: 20),
              _QuestionAnswerBlock(
                question: 'Q. 현재 상황에 대해 설명해주세요.',
                answer: detail.situationAnswer,
                justify: true,
              ),
            ],
          ),
        ),
        const _Division(),
        _Section(
          bottomPadding: _decisionBarHeight + 28,
          child: Column(
            children: [
              _ContactRow(
                title: detail.contactTitle,
                value: detail.contactValue,
                onCopy: onCopyContact,
              ),
              const SizedBox(height: 28),
              const CautionPanel(
                title: '상담 연락처로 연결되지 않나요?',
                body: '예약 시 등록한 대체 연락처를 확인해보세요.',
                tone: CautionPanelTone.primary,
                trailing: true,
                bodyMaxLines: 1,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class SellerCancelRequestDecisionBar extends StatelessWidget {
  const SellerCancelRequestDecisionBar({
    super.key,
    required this.onReject,
    required this.onApprove,
  });

  final VoidCallback onReject;
  final VoidCallback onApprove;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.baseWhite,
        border: Border(top: BorderSide(color: AppColors.gray50)),
        boxShadow: [AppShadows.selected],
      ),
      child: SizedBox(
        height: _decisionBarHeight,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: '요청 거절',
                      type: AppButtonType.neutral,
                      size: AppButtonSize.small,
                      width: double.infinity,
                      onPressed: onReject,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AppButton(
                      label: '취소 승인',
                      size: AppButtonSize.small,
                      width: double.infinity,
                      onPressed: onApprove,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SellerCancelRequestWarningSheet extends StatelessWidget {
  const SellerCancelRequestWarningSheet({
    super.key,
    required this.action,
    required this.onClose,
    required this.onConfirm,
  });

  final SellerCancelRequestAction action;
  final VoidCallback onClose;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final approving = action == SellerCancelRequestAction.approve;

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
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
            decoration: const BoxDecoration(
              color: AppColors.baseWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _WarningIcon(critical: approving),
                const SizedBox(height: 8),
                Text(
                  approving ? '예약 취소 요청을 승인하시겠어요?' : '예약 취소 요청을 거절하시겠어요?',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.title18SemiBold.copyWith(
                    color: AppColors.primary900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  approving
                      ? '승인하면 예약이 취소되고 결제 금액이 환불됩니다.'
                      : '거절 시 고객에게 예약 취소 요청 거절 안내 메세지가 갑니다.',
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
                        label: approving ? '취소 승인' : '요청 거절',
                        critical: approving,
                        onTap: onConfirm,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WarningIcon extends StatelessWidget {
  const _WarningIcon({required this.critical});

  final bool critical;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60,
      height: 60,
      child: SvgPicture.asset(
        AppAssets.iconAttention60,
        colorFilter: ColorFilter.mode(
          critical ? AppColors.red500 : AppColors.primary500,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}

class _WarningConfirmButton extends StatelessWidget {
  const _WarningConfirmButton({
    required this.label,
    required this.critical,
    required this.onTap,
  });

  final String label;
  final bool critical;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 60,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: critical ? AppColors.red500 : AppColors.primary500,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: AppTextStyles.title16SemiBold.copyWith(
            color: AppColors.baseWhite,
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.child, this.bottomPadding = 28});

  final Widget child;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 28, 20, bottomPadding),
      child: SizedBox(width: double.infinity, child: child),
    );
  }
}

class _SectionTitleRow extends StatelessWidget {
  const _SectionTitleRow({
    required this.title,
    required this.trailing,
    this.large = false,
  });

  final String title;
  final String trailing;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                (large
                        ? AppTextStyles.title18SemiBold
                        : AppTextStyles.title16SemiBold)
                    .copyWith(color: AppColors.gray900),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          trailing,
          maxLines: 1,
          style: AppTextStyles.body12Regular.copyWith(color: AppColors.gray400),
        ),
      ],
    );
  }
}

class _DetailInfoCard extends StatelessWidget {
  const _DetailInfoCard({required this.detail});

  final SellerCancelRequestDetail detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.coolGray50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          _InfoRow(label: '예약자명', value: detail.customerName),
          const SizedBox(height: 10),
          _InfoRow(label: '상담 일정', value: detail.schedule),
          const SizedBox(height: 10),
          _InfoRow(label: '상담 종류', value: detail.kind),
          const SizedBox(height: 10),
          _InfoRow(label: '금액', value: detail.amount, strong: true),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.strong = false,
  });

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.title14Regular.copyWith(
              color: strong ? AppColors.gray700 : AppColors.gray600,
            ),
          ),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: AppTextStyles.title14Medium.copyWith(
                color: strong ? AppColors.gray900 : AppColors.gray800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionAnswerBlock extends StatelessWidget {
  const _QuestionAnswerBlock({
    required this.question,
    required this.answer,
    this.justify = false,
  });

  final String question;
  final String answer;
  final bool justify;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question,
          style: AppTextStyles.title14SemiBold.copyWith(
            color: AppColors.gray800,
          ),
        ),
        const SizedBox(height: 10),
        _AnswerCard(answer: answer, justify: justify),
      ],
    );
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({required this.answer, this.justify = false});

  final String answer;
  final bool justify;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        answer,
        textAlign: justify ? TextAlign.justify : TextAlign.start,
        style: AppTextStyles.title14Regular.copyWith(color: AppColors.gray700),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.title,
    required this.value,
    required this.onCopy,
  });

  final String title;
  final String value;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: AppTextStyles.title16SemiBold.copyWith(
            color: AppColors.gray900,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: AppTextStyles.title14Medium.copyWith(
              color: AppColors.primary500,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.primary500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SubButton(label: '복사', onTap: onCopy),
      ],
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
