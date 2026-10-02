import '../seller_contact_clipboard.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/caution_panel.dart';
import '../../../core/widgets/nav_bar_top.dart';
import '../../../core/widgets/sub_button.dart';
import '../seller_components.dart';
import 'seller_question_detail_api.dart';

class SellerQuestionDetailHeader extends StatelessWidget {
  const SellerQuestionDetailHeader({super.key, required this.onBack});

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

class SellerQuestionDetailContent extends StatelessWidget {
  const SellerQuestionDetailContent({super.key, required this.detail});

  final SellerQuestionDetail detail;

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
          topPadding: 28,
          bottomPadding: 28,
          child: _QuestionSection(questions: detail.questions),
        ),
        const _Division(),
        _Section(
          bottomPadding: 112,
          child: Column(
            children: [
              _ContactRow(value: detail.contactValue),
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

class SellerQuestionDetailBottomBar extends StatelessWidget {
  const SellerQuestionDetailBottomBar({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.baseWhite,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        child: AppButton(
          label: '진행 완료',
          width: double.infinity,
          onPressed: onComplete,
        ),
      ),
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

  final SellerQuestionDetail detail;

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
          _InfoRow(label: '상담 종류', value: '질문제 ・ 질문 ${detail.questionCount}개'),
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

class _QuestionSection extends StatelessWidget {
  const _QuestionSection({required this.questions});

  final List<String> questions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '질문',
          style: AppTextStyles.title16SemiBold.copyWith(
            color: AppColors.gray900,
          ),
        ),
        const SizedBox(height: 20),
        for (var index = 0; index < questions.length; index++) ...[
          _QuestionLine(number: index + 1, text: questions[index]),
          if (index != questions.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _QuestionLine extends StatelessWidget {
  const _QuestionLine({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primary200,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            '$number',
            style: AppTextStyles.caption10SemiBold.copyWith(
              color: AppColors.primary500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.title14Medium.copyWith(
              color: AppColors.gray800,
            ),
          ),
        ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            '답변 받을 카카오톡',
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
