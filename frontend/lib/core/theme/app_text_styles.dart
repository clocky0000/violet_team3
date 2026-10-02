import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTextStyles {
  const AppTextStyles._();

  static const _pretendard = 'Pretendard';
  static const _diphylleia = 'Diphylleia';
  static const _lineHeight = 1.6;

  static const pageHeading48 = TextStyle(
    fontFamily: _pretendard,
    fontSize: 48,
    fontWeight: FontWeight.w600,
    height: 58 / 48,
    letterSpacing: 0,
    color: AppColors.textPrimaryBlack,
  );

  static const sectionHeading24 = TextStyle(
    fontFamily: _pretendard,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 28 / 24,
    letterSpacing: 0,
    color: AppColors.textPrimaryBlack,
  );

  static const brandDisplay20 = TextStyle(
    fontFamily: _diphylleia,
    fontSize: 20,
    fontWeight: FontWeight.w400,
    height: _lineHeight,
    letterSpacing: 0,
    color: AppColors.gray900,
  );

  static const title18SemiBold = TextStyle(
    fontFamily: _pretendard,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: _lineHeight,
    letterSpacing: 0,
    color: AppColors.gray900,
  );

  static const title16SemiBold = TextStyle(
    fontFamily: _pretendard,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: _lineHeight,
    letterSpacing: 0,
    color: AppColors.gray900,
  );

  static const title14Regular = TextStyle(
    fontFamily: _pretendard,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: _lineHeight,
    letterSpacing: 0,
    color: AppColors.gray900,
  );

  static const title14Medium = TextStyle(
    fontFamily: _pretendard,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: _lineHeight,
    letterSpacing: 0,
    color: AppColors.gray900,
  );

  static const title14SemiBold = TextStyle(
    fontFamily: _pretendard,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: _lineHeight,
    letterSpacing: 0,
    color: AppColors.gray900,
  );

  static const body12Regular = TextStyle(
    fontFamily: _pretendard,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: _lineHeight,
    letterSpacing: 0,
    color: AppColors.gray900,
  );

  static const body12Medium = TextStyle(
    fontFamily: _pretendard,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: _lineHeight,
    letterSpacing: 0,
    color: AppColors.gray900,
  );

  static const body12SemiBold = TextStyle(
    fontFamily: _pretendard,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: _lineHeight,
    letterSpacing: 0,
    color: AppColors.gray900,
  );

  static const caption10Regular = TextStyle(
    fontFamily: _pretendard,
    fontSize: 10,
    fontWeight: FontWeight.w400,
    height: _lineHeight,
    letterSpacing: 0,
    color: AppColors.gray900,
  );

  static const caption10Medium = TextStyle(
    fontFamily: _pretendard,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    height: _lineHeight,
    letterSpacing: 0,
    color: AppColors.gray900,
  );

  static const caption10SemiBold = TextStyle(
    fontFamily: _pretendard,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    height: _lineHeight,
    letterSpacing: 0,
    color: AppColors.gray900,
  );
}
