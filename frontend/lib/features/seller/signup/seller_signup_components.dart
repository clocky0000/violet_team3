import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_checkbox.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/booking_progress_bar.dart';
import '../../../core/widgets/nav_bar_top.dart';

class SellerSignupHeader extends StatelessWidget {
  const SellerSignupHeader({
    super.key,
    required this.step,
    required this.onBack,
  });

  final int step;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        NavBarTop(title: '회원가입', onBack: onBack),
        BookingProgressBar(currentStep: step, totalSteps: 3),
      ],
    );
  }
}

class SellerSignupPhoneContent extends StatelessWidget {
  const SellerSignupPhoneContent({
    super.key,
    required this.carriers,
    required this.selectedCarrier,
    required this.privacyAgreed,
    required this.onCarrierTap,
    required this.onPhoneChanged,
    required this.onPrivacyTap,
  });

  final List<String> carriers;
  final String? selectedCarrier;
  final bool privacyAgreed;
  final ValueChanged<String> onCarrierTap;
  final ValueChanged<String> onPhoneChanged;
  final VoidCallback onPrivacyTap;

  @override
  Widget build(BuildContext context) {
    return _SignupContentFrame(
      title: '전화번호 입력',
      description: '로그인 아이디로 사용할 전화번호를 입력해주세요.\n본인 확인을 위해 인증을 진행합니다.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '휴대폰 번호',
            style: AppTextStyles.title14SemiBold.copyWith(
              color: AppColors.gray800,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final carrier in carriers) ...[
                Expanded(
                  child: _CarrierButton(
                    label: carrier,
                    selected: selectedCarrier == carrier,
                    onTap: () => onCarrierTap(carrier),
                  ),
                ),
                if (carrier != carriers.last) const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 10),
          _SignupTextField(
            hintText: '010-0000-0000',
            keyboardType: TextInputType.phone,
            onChanged: onPhoneChanged,
          ),
          const SizedBox(height: 34),
          const _FullWidthDivision(),
          const SizedBox(height: 28),
          Text(
            '개인정보 수집·이용 동의',
            style: AppTextStyles.title14SemiBold.copyWith(
              color: AppColors.gray800,
            ),
          ),
          const SizedBox(height: 10),
          _AgreeCard(checked: privacyAgreed, onTap: onPrivacyTap),
        ],
      ),
    );
  }
}

class SellerSignupCodeContent extends StatelessWidget {
  const SellerSignupCodeContent({
    super.key,
    required this.hasError,
    required this.onCodeChanged,
  });

  final bool hasError;
  final ValueChanged<String> onCodeChanged;

  @override
  Widget build(BuildContext context) {
    return _SignupContentFrame(
      title: '인증번호 확인',
      description: '입력하신 휴대폰 번호로 전송된 인증번호를 입력해주세요.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '인증번호 입력',
            style: AppTextStyles.title14SemiBold.copyWith(
              color: AppColors.gray800,
            ),
          ),
          const SizedBox(height: 10),
          _SignupTextField(
            hintText: '인증번호 6자리',
            keyboardType: TextInputType.number,
            error: hasError,
            suffix: Text(
              '01:30',
              style: AppTextStyles.body12Regular.copyWith(
                color: AppColors.gray400,
              ),
            ),
            onChanged: onCodeChanged,
          ),
          SizedBox(height: hasError ? 4 : 23),
          if (hasError)
            Text(
              '인증번호가 일치하지 않습니다.',
              style: AppTextStyles.body12Regular.copyWith(
                color: AppColors.red500,
              ),
            ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                '인증번호가 오지 않았나요?',
                style: AppTextStyles.body12Regular.copyWith(
                  color: AppColors.gray500,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '재전송',
                style: AppTextStyles.body12Medium.copyWith(
                  color: AppColors.primary500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SellerSignupPasswordContent extends StatelessWidget {
  const SellerSignupPasswordContent({
    super.key,
    required this.passwordVisible,
    required this.hasError,
    required this.onPasswordChanged,
    required this.onVisibilityTap,
  });

  final bool passwordVisible;
  final bool hasError;
  final ValueChanged<String> onPasswordChanged;
  final VoidCallback onVisibilityTap;

  @override
  Widget build(BuildContext context) {
    return _SignupContentFrame(
      title: '비밀번호 설정',
      description: '로그인 시 사용할 비밀번호를 입력해주세요.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '비밀번호 입력',
            style: AppTextStyles.title14SemiBold.copyWith(
              color: AppColors.gray800,
            ),
          ),
          const SizedBox(height: 10),
          _SignupTextField(
            hintText: '비밀번호를 입력해주세요.',
            keyboardType: TextInputType.visiblePassword,
            obscureText: !passwordVisible,
            error: hasError,
            suffix: AppIcon(
              name: passwordVisible
                  ? AppIconName.visibilityOn
                  : AppIconName.visibilityOff,
              size: 20,
              onTap: onVisibilityTap,
            ),
            onChanged: onPasswordChanged,
          ),
          const SizedBox(height: 4),
          Text(
            '영문과 숫자를 포함해 8~16자리로 입력해주세요.',
            style: AppTextStyles.body12Regular.copyWith(
              color: hasError ? AppColors.red500 : AppColors.gray500,
            ),
          ),
        ],
      ),
    );
  }
}

class SellerSignupBottomBar extends StatelessWidget {
  const SellerSignupBottomBar({
    super.key,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.baseWhite,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        child: AppButton(
          label: label,
          width: double.infinity,
          state: enabled ? AppButtonState.normal : AppButtonState.disabled,
          onPressed: onTap,
        ),
      ),
    );
  }
}

class _SignupContentFrame extends StatelessWidget {
  const _SignupContentFrame({
    required this.title,
    required this.description,
    required this.child,
  });

  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 120),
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
          const SizedBox(height: 24),
          const Divider(height: 1, color: AppColors.gray200),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class _CarrierButton extends StatelessWidget {
  const _CarrierButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary900 : AppColors.coolGray200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: AppTextStyles.body12Medium.copyWith(
            color: selected ? AppColors.baseWhite : AppColors.gray600,
          ),
        ),
      ),
    );
  }
}

class _SignupTextField extends StatelessWidget {
  const _SignupTextField({
    required this.hintText,
    required this.onChanged,
    this.keyboardType,
    this.obscureText = false,
    this.error = false,
    this.suffix,
  });

  final String hintText;
  final TextInputType? keyboardType;
  final ValueChanged<String> onChanged;
  final bool obscureText;
  final bool error;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    final borderColor = error ? AppColors.red500 : AppColors.gray200;

    return TextField(
      keyboardType: keyboardType,
      obscureText: obscureText,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hintText,
        suffixIcon: suffix == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(widthFactor: 1, child: suffix),
              ),
        hintStyle: AppTextStyles.body12Regular.copyWith(
          color: AppColors.gray300,
        ),
        filled: true,
        fillColor: AppColors.baseWhite,
        contentPadding: const EdgeInsets.all(16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: error ? AppColors.red500 : AppColors.primary500,
          ),
        ),
      ),
      style: AppTextStyles.body12Regular.copyWith(color: AppColors.gray900),
    );
  }
}

class _AgreeCard extends StatelessWidget {
  const _AgreeCard({required this.checked, required this.onTap});

  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 51,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.coolGray50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            AppCheckBox(
              state: checked
                  ? AppCheckBoxState.selected
                  : AppCheckBoxState.normal,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '개인정보 수집·이용에 동의합니다.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body12Medium.copyWith(
                  color: AppColors.gray800,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down,
              size: 16,
              color: AppColors.gray500,
            ),
          ],
        ),
      ),
    );
  }
}

class _FullWidthDivision extends StatelessWidget {
  const _FullWidthDivision();

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(-20, 0),
      child: ColoredBox(
        color: AppColors.gray50,
        child: SizedBox(width: MediaQuery.sizeOf(context).width, height: 8),
      ),
    );
  }
}
