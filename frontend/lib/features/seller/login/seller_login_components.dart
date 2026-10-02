import '../../../core/formatters/phone_number_formatter.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_checkbox.dart';
import '../../../core/widgets/app_logo.dart';

class SellerLoginContent extends StatelessWidget {
  const SellerLoginContent({
    super.key,
    required this.autoLogin,
    required this.phoneController,
    required this.passwordController,
    required this.onAutoLoginTap,
    required this.onLoginTap,
    required this.onFindPasswordTap,
    required this.onSignUpTap,
  });

  final bool autoLogin;
  final TextEditingController phoneController;
  final TextEditingController passwordController;
  final VoidCallback onAutoLoginTap;
  final VoidCallback onLoginTap;
  final VoidCallback onFindPasswordTap;
  final VoidCallback onSignUpTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.sizeOf(context).width,
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 50),
            const AppLogo(
              variant: AppLogoVariant.logo1,
              width: 172,
              height: 137,
            ),
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  SellerLoginInput(
                    label: '전화번호',
                    hintText: '010-0000-0000',
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 10),
                  SellerLoginInput(
                    label: '비밀번호',
                    hintText: '비밀번호를 입력해주세요.',
                    controller: passwordController,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => onLoginTap(),
                  ),
                  const SizedBox(height: 10),
                  AppButton(
                    label: '로그인',
                    width: double.infinity,
                    onPressed: onLoginTap,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: onAutoLoginTap,
                        child: Row(
                          children: [
                            AppCheckBox(
                              state: autoLogin
                                  ? AppCheckBoxState.selected
                                  : AppCheckBoxState.normal,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '자동 로그인',
                              style: AppTextStyles.body12Medium.copyWith(
                                color: AppColors.gray800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: onFindPasswordTap,
                        child: Text(
                          '비밀번호 찾기',
                          style: AppTextStyles.body12Regular.copyWith(
                            color: AppColors.gray500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: AppColors.gray200),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'SELLUNE이 처음이신가요?',
                        style: AppTextStyles.body12Regular.copyWith(
                          color: AppColors.gray500,
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: onSignUpTap,
                        child: Text(
                          '회원가입',
                          style: AppTextStyles.body12Medium.copyWith(
                            color: AppColors.primary500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 128),

            const SizedBox(height: 7),
          ],
        ),
      ),
    );
  }
}

class SellerLoginInput extends StatelessWidget {
  const SellerLoginInput({
    super.key,
    required this.label,
    required this.hintText,
    required this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.textInputAction,
    this.onSubmitted,
  });

  final String label;
  final String hintText;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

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
          textInputAction: textInputAction,
          onSubmitted: onSubmitted,
          inputFormatters: keyboardType == TextInputType.phone
              ? [const PhoneNumberFormatter()]
              : null,
          obscureText: obscureText,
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
