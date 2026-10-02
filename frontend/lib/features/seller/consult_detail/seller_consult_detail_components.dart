import '../seller_contact_clipboard.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/caution_panel.dart';
import '../../../core/widgets/nav_bar_top.dart';
import '../../../core/widgets/sub_button.dart';
import '../seller_components.dart';
import 'seller_consult_detail_api.dart';

class SellerConsultDetailHeader extends StatelessWidget {
  const SellerConsultDetailHeader({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SellerMockStatusBar(),
        NavBarTop(title: '상담 상세 페이지', onBack: onBack),
      ],
    );
  }
}

class SellerConsultDetailContent extends StatelessWidget {
  const SellerConsultDetailContent({super.key, required this.detail});

  final SellerConsultDetail detail;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Section(
          topPadding: 28,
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
          bottomPadding: 38,
          child: Column(
            children: [
              _ContactRow(
                title: detail.contactTitle,
                value: detail.contactValue,
              ),
              const SizedBox(height: 28),
              const CautionPanel(
                width: double.infinity,
                arrowSize: 12,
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

class _Section extends StatelessWidget {
  const _Section({
    required this.child,
    this.topPadding = 28,
    this.bottomPadding = 28,
  });

  final Widget child;
  final double topPadding;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, topPadding, 20, bottomPadding),
      child: SizedBox(
        width: MediaQuery.sizeOf(context).width - 40,
        child: child,
      ),
    );
  }
}

class _SectionTitleRow extends StatelessWidget {
  const _SectionTitleRow({required this.title, required this.trailing});

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTextStyles.title16SemiBold.copyWith(
            color: AppColors.gray900,
          ),
        ),
        Text(
          trailing,
          style: AppTextStyles.body12Regular.copyWith(color: AppColors.gray400),
        ),
      ],
    );
  }
}

class _DetailInfoCard extends StatelessWidget {
  const _DetailInfoCard({required this.detail});

  final SellerConsultDetail detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width - 40,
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
          _InfoRow(
            label: '상담 종류',
            value: '시간제 ・ ${detail.durationMinutes}분 ・ ${detail.method}',
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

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
              color: AppColors.gray600,
            ),
          ),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: AppTextStyles.title14Medium.copyWith(
                color: AppColors.gray800,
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
        Container(
          width: MediaQuery.sizeOf(context).width - 40,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            answer,
            textAlign: justify ? TextAlign.justify : TextAlign.start,
            style: AppTextStyles.title14Regular.copyWith(
              color: AppColors.gray700,
            ),
          ),
        ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.title16SemiBold.copyWith(
              color: AppColors.gray900,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 128),
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.title14Medium.copyWith(
                  color: AppColors.primary500,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.primary500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            SubButton(
              label: '복사',
              onTap: () => copySellerContact(context, value),
            ),
          ],
        ),
      ],
    );
  }
}

class _Division extends StatelessWidget {
  const _Division();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width,
      height: 8,
      color: AppColors.gray50,
    );
  }
}
