import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'app_button.dart';
import 'caution_panel.dart';

Future<bool> showPaymentNoticeSheet(BuildContext context) async {
  return await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: AppColors.baseWhite,
        barrierColor: Colors.black.withValues(alpha: 0.5),
        constraints: const BoxConstraints(maxWidth: double.infinity),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        ),
        clipBehavior: Clip.antiAlias,
        builder: (_) => const PaymentNoticeSheet(),
      ) ??
      false;
}

class PaymentNoticeSheet extends StatelessWidget {
  const PaymentNoticeSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final emphasis = AppTextStyles.body12SemiBold.copyWith(
      color: AppColors.primary500,
    );

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '결제 전 확인해주세요',
              style: AppTextStyles.title18SemiBold.copyWith(
                color: AppColors.primary900,
              ),
            ),
            const SizedBox(height: 4),
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: '첫 결제 시 본인 인증과 계좌 등록이 필요해요.\n다음 예약부터 '),
                  TextSpan(text: '계좌 등록 과정 없이', style: emphasis),
                  const TextSpan(
                    text: ' 더 빠르게 결제할 수 있어요.\n승인 대기 중 취소하면 결제 금액이 ',
                  ),
                  TextSpan(text: '전액 자동 환불', style: emphasis),
                  const TextSpan(text: '돼요.'),
                ],
              ),
              style: AppTextStyles.body12Regular.copyWith(
                color: AppColors.gray600,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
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
                          '첫 결제 시',
                          style: AppTextStyles.body12SemiBold.copyWith(
                            color: AppColors.gray900,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary500,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '최초 1회',
                          style: AppTextStyles.caption10Regular.copyWith(
                            color: AppColors.baseWhite,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: '본인 인증 → '),
                        TextSpan(text: '계좌 등록', style: emphasis),
                        const TextSpan(text: ' → 결제'),
                      ],
                    ),
                    style: AppTextStyles.body12Regular.copyWith(
                      color: AppColors.gray700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const CautionPanel(
              title: '다음 예약부터',
              body: '본인 인증 → 결제',
              showIcon: false,
              width: double.infinity,
            ),
            const SizedBox(height: 16),
            Text(
              '🔮 결제를 완료하면 오늘의 타로 카드 1장을 무료로 뽑을 수 있어요.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body12Medium.copyWith(
                color: AppColors.primary500,
              ),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: '취소',
                    type: AppButtonType.neutral,
                    size: AppButtonSize.small,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    label: '계속 결제하기',
                    size: AppButtonSize.small,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
