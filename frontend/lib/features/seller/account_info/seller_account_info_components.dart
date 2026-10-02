import 'package:flutter/material.dart';
import '../../../core/formatters/phone_number_formatter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/nav_bar_top.dart';
import '../../../core/widgets/sub_button.dart';
import '../seller_components.dart';
import 'seller_account_info_api.dart';

class SellerAccountInfoContent extends StatelessWidget {
  const SellerAccountInfoContent({
    super.key,
    required this.accountInfo,
    required this.onBack,
    required this.onPhoneChangeTap,
    required this.onLogoutTap,
    required this.onWithdrawTap,
  });

  final SellerAccountInfo accountInfo;
  final VoidCallback onBack;
  final VoidCallback onPhoneChangeTap;
  final VoidCallback onLogoutTap;
  final VoidCallback onWithdrawTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            const SellerMockStatusBar(),
            NavBarTop(title: '계정 정보', onBack: onBack),
            const SizedBox(height: 28),
            SellerAccountInfoCard(
              accountInfo: accountInfo,
              onPhoneChangeTap: onPhoneChangeTap,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: MediaQuery.sizeOf(context).width - 40,
              child: Divider(height: 1, thickness: 1, color: AppColors.gray50),
            ),
            const SizedBox(height: 20),
            const SellerPasswordChangeButton(),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 78,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SellerAccountActionButton(label: '로그아웃', onTap: onLogoutTap),
              const SizedBox(width: 8),
              SellerAccountActionButton(label: '회원탈퇴', onTap: onWithdrawTap),
            ],
          ),
        ),
      ],
    );
  }
}

class SellerAccountInfoCard extends StatelessWidget {
  const SellerAccountInfoCard({
    super.key,
    required this.accountInfo,
    required this.onPhoneChangeTap,
  });

  final SellerAccountInfo accountInfo;
  final VoidCallback onPhoneChangeTap;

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
          _AccountInfoRow(
            label: '휴대폰 번호',
            value: formatPhoneNumber(accountInfo.phoneNumber),
            trailing: SubButton(label: '변경', onTap: onPhoneChangeTap),
          ),
          const SizedBox(height: 10),
          _AccountInfoRow(label: '가입 일자', value: accountInfo.joinedDate),
        ],
      ),
    );
  }
}

class _AccountInfoRow extends StatelessWidget {
  const _AccountInfoRow({
    required this.label,
    required this.value,
    this.trailing,
  });

  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(
            label,
            style: AppTextStyles.title14Regular.copyWith(
              color: AppColors.gray700,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                value,
                maxLines: 1,
                textAlign: TextAlign.right,
                style: AppTextStyles.title14Medium.copyWith(
                  color: AppColors.gray900,
                ),
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
        ],
      ),
    );
  }
}

class SellerPasswordChangeButton extends StatelessWidget {
  const SellerPasswordChangeButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: MediaQuery.sizeOf(context).width - 40,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.coolGray200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '비밀번호 변경',
        style: AppTextStyles.body12Medium.copyWith(color: AppColors.gray600),
      ),
    );

    if (onTap == null) {
      return content;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: content,
    );
  }
}

class SellerAccountActionButton extends StatelessWidget {
  const SellerAccountActionButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.baseWhite,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.coolGray500),
        ),
        child: Text(
          label,
          style: AppTextStyles.body12Medium.copyWith(color: AppColors.gray600),
        ),
      ),
    );
  }
}

class SellerAccountChangeSheet extends StatelessWidget {
  const SellerAccountChangeSheet({
    super.key,
    required this.title,
    required this.primaryLabel,
    required this.canSubmit,
    required this.onClose,
    required this.onSubmit,
    required this.children,
    this.loading = false,
    this.message,
  });

  final String title;
  final String primaryLabel;
  final bool canSubmit;
  final bool loading;
  final String? message;
  final VoidCallback onClose;
  final VoidCallback onSubmit;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: loading ? null : onClose,
            child: ColoredBox(color: AppColors.black.withValues(alpha: 0.36)),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
            decoration: const BoxDecoration(
              color: AppColors.baseWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AppTextStyles.title18SemiBold.copyWith(
                          color: AppColors.gray900,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: loading ? null : onClose,
                      child: const Icon(Icons.close, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ...children,
                if (message != null && message!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    message!,
                    style: AppTextStyles.body12Regular.copyWith(
                      color: AppColors.red500,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                AppButton(
                  label: loading ? '처리 중' : primaryLabel,
                  width: double.infinity,
                  state: canSubmit && !loading
                      ? AppButtonState.normal
                      : AppButtonState.disabled,
                  onPressed: canSubmit && !loading ? onSubmit : null,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SellerAccountTextField extends StatelessWidget {
  const SellerAccountTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    this.keyboardType,
    this.obscureText = false,
  });

  final String label;
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.title14SemiBold.copyWith(
            color: AppColors.gray800,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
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
