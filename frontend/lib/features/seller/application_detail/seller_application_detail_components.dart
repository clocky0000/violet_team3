import '../seller_contact_clipboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/caution_panel.dart';
import '../../../core/widgets/nav_bar_top.dart';
import '../../../core/widgets/sub_button.dart';
import '../seller_components.dart';
import 'seller_application_detail_api.dart';

enum SellerApplicationDecisionAction { reject, approve }

class SellerApplicationDetailHeader extends StatelessWidget {
  const SellerApplicationDetailHeader({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SellerMockStatusBar(),
        NavBarTop(title: '예약 신청 상세 페이지', onBack: onBack),
      ],
    );
  }
}

class SellerApplicationDetailContent extends StatelessWidget {
  const SellerApplicationDetailContent({super.key, required this.detail});

  final SellerApplicationDetail detail;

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
        if (detail.questions.isNotEmpty) ...[
          const _Division(),
          _Section(
            topPadding: 28,
            bottomPadding: 28,
            child: _QuestionSection(questions: detail.questions),
          ),
        ],
        const _Division(),
        _Section(
          bottomPadding: 112,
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

class SellerApplicationDecisionBar extends StatelessWidget {
  const SellerApplicationDecisionBar({
    super.key,
    required this.onReject,
    required this.onApprove,
  });

  final VoidCallback onReject;
  final VoidCallback onApprove;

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
                label: '거절',
                type: AppButtonType.neutral,
                size: AppButtonSize.small,
                width: double.infinity,
                onPressed: onReject,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppButton(
                label: '승인',
                size: AppButtonSize.small,
                width: double.infinity,
                onPressed: onApprove,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SellerApplicationWarningSheet extends StatelessWidget {
  const SellerApplicationWarningSheet({
    super.key,
    required this.action,
    required this.onClose,
    required this.onConfirm,
  });

  final SellerApplicationDecisionAction action;
  final VoidCallback onClose;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final approving = action == SellerApplicationDecisionAction.approve;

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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
                decoration: const BoxDecoration(
                  color: AppColors.baseWhite,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _WarningIcon(critical: !approving),
                    const SizedBox(height: 8),
                    Text(
                      approving ? '예약 신청을 승인하시겠어요?' : '예약 신청을 거절하시겠어요?',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.title18SemiBold.copyWith(
                        color: AppColors.primary900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      approving
                          ? '예약 신청 승인 시 상담 예약이 확정됩니다.'
                          : '예약 신청 거절 시 고객에게 예약 거절 안내 메세지가 갑니다.',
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
                            label: approving ? '예약 승인' : '예약 거절',
                            critical: !approving,
                            onTap: onConfirm,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class SellerApplicationApprovalCompleteSheet extends StatelessWidget {
  const SellerApplicationApprovalCompleteSheet({
    super.key,
    required this.onConfirm,
    this.rejected = false,
  });

  final VoidCallback onConfirm;
  final bool rejected;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: ColoredBox(color: AppColors.black.withValues(alpha: 0.5)),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
                decoration: const BoxDecoration(
                  color: AppColors.baseWhite,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      AppAssets.iconCheck,
                      width: 60,
                      height: 60,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      rejected ? '예약 신청이 거절되었어요.' : '예약 신청이 승인되었어요.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.title18SemiBold.copyWith(
                        color: AppColors.primary900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      rejected
                          ? '예약자에게 예약 거절 안내 메시지가 갑니다.'
                          : '예약자에게 예약 확정 안내 메세지가 갑니다.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body12Regular.copyWith(
                        color: AppColors.gray600,
                      ),
                    ),
                    const SizedBox(height: 28),
                    AppButton(
                      label: '확인',
                      width: double.infinity,
                      onPressed: onConfirm,
                    ),
                  ],
                ),
              ),
            ],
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
      child: SizedBox(width: double.infinity, child: child),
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

  final SellerApplicationDetail detail;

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
          width: double.infinity,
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
      width: double.infinity,
      height: 8,
      color: AppColors.gray50,
    );
  }
}

class SellerApplicationRejectionSheet extends StatefulWidget {
  const SellerApplicationRejectionSheet({
    super.key,
    required this.onClose,
    required this.onConfirm,
  });
  final VoidCallback onClose;
  final void Function(String reason, String message) onConfirm;

  @override
  State<SellerApplicationRejectionSheet> createState() =>
      _SellerApplicationRejectionSheetState();
}

class _SellerApplicationRejectionSheetState
    extends State<SellerApplicationRejectionSheet> {
  static const _reasons = [
    '해당 시간에 상담이 어려워요',
    '상담 진행이 어려워요',
    '기타 (전달 메시지 입력 필수)',
  ];
  final _message = TextEditingController();
  int? _selected;
  bool _open = false;
  bool get _valid =>
      _selected != null && (_selected != 2 || _message.text.trim().isNotEmpty);

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: GestureDetector(
          onTap: widget.onClose,
          child: ColoredBox(color: AppColors.black.withValues(alpha: .5)),
        ),
      ),
      Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          key: const Key('rejection-sheet-surface'),
          decoration: const BoxDecoration(
            color: AppColors.baseWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: _WarningIcon(critical: true)),
                  const SizedBox(height: 8),
                  Text(
                    '예약 신청을 거절하시겠어요?',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.title18SemiBold.copyWith(
                      color: AppColors.primary900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '예약 신청을 거절하면 고객에게 거절 사유와 안내 메시지가 전달됩니다.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body12Regular.copyWith(
                      color: AppColors.gray600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Divider(height: 1, color: AppColors.gray50),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Text('거절 사유', style: AppTextStyles.title14SemiBold),
                      Text(
                        ' *',
                        style: AppTextStyles.title14SemiBold.copyWith(
                          color: AppColors.primary500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    key: const Key('rejection-reason-select'),
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      setState(() => _open = !_open);
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      height: 51,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _open
                              ? AppColors.primary500
                              : AppColors.gray200,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _selected == null
                                  ? '거절 사유를 선택해 주세요'
                                  : _reasons[_selected!],
                              style: AppTextStyles.body12Regular.copyWith(
                                color: _selected == null
                                    ? AppColors.gray300
                                    : AppColors.gray800,
                              ),
                            ),
                          ),
                          RotatedBox(
                            quarterTurns: _open ? 2 : 0,
                            child: SvgPicture.asset(
                              AppAssets.iconArrowDown,
                              width: 20,
                              height: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              '고객에게 전달할 메시지${_selected == 2 ? ' *' : ''}',
                              style: AppTextStyles.title14SemiBold.copyWith(
                                color: AppColors.gray800,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              key: const Key('rejection-message'),
                              controller: _message,
                              onChanged: (_) => setState(() {}),
                              minLines: 3,
                              maxLines: 3,
                              style: AppTextStyles.body12Regular.copyWith(
                                color: AppColors.gray800,
                              ),
                              decoration: InputDecoration(
                                hintText:
                                    '가능한 다른 시간이나 추가 안내사항을 입력해 주세요.\n예) 해당 시간은 어렵지만, 21시 이후에는 상담 가능합니다.',
                                hintStyle: AppTextStyles.body12Regular.copyWith(
                                  color: AppColors.gray300,
                                ),
                                contentPadding: const EdgeInsets.all(16),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                    color: AppColors.gray200,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                    color: AppColors.primary500,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_open)
                        Positioned.fill(
                          top: 4,
                          child: Material(
                            color: AppColors.baseWhite,
                            elevation: 2,
                            shadowColor: Colors.black26,
                            borderRadius: BorderRadius.circular(8),
                            clipBehavior: Clip.antiAlias,
                            child: ListView(
                              key: const Key('rejection-reason-list'),
                              padding: EdgeInsets.zero,
                              primary: false,
                              children: [
                                for (var i = 0; i < _reasons.length; i++)
                                  InkWell(
                                    key: ValueKey('rejection-reason-$i'),
                                    onTap: () => setState(() {
                                      _selected = i;
                                      _open = false;
                                    }),
                                    child: Container(
                                      width: double.infinity,
                                      height: 51,
                                      alignment: Alignment.centerLeft,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      child: Text(
                                        _reasons[i],
                                        style: AppTextStyles.body12Regular
                                            .copyWith(
                                              color: _selected == i
                                                  ? AppColors.primary500
                                                  : AppColors.gray700,
                                            ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          width: (MediaQuery.sizeOf(context).width - 48) / 2,
                          label: '닫기',
                          type: AppButtonType.neutral,
                          size: AppButtonSize.small,
                          onPressed: widget.onClose,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 60,
                          child: TextButton(
                            key: const Key('rejection-confirm'),
                            onPressed: _valid && !_open
                                ? () {
                                    widget.onConfirm(
                                      _reasons[_selected!],
                                      _message.text.trim(),
                                    );
                                  }
                                : null,
                            style: TextButton.styleFrom(
                              backgroundColor: _valid && !_open
                                  ? AppColors.red500
                                  : AppColors.gray300,
                              foregroundColor: AppColors.primary50,
                              disabledForegroundColor: AppColors.primary50,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              '예약 거절',
                              style: AppTextStyles.title16SemiBold.copyWith(
                                color: AppColors.baseWhite,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
