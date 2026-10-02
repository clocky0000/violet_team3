import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary500,
      primary: AppColors.primary500,
      secondary: AppColors.blue500,
      error: AppColors.red500,
      surface: AppColors.surfaceWhite,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.surfaceBackground,
      fontFamily: 'Pretendard',
      textTheme: const TextTheme(
        displaySmall: AppTextStyles.pageHeading48,
        headlineMedium: AppTextStyles.sectionHeading24,
        titleLarge: AppTextStyles.title16SemiBold,
        titleMedium: AppTextStyles.title14SemiBold,
        bodyLarge: AppTextStyles.title14Regular,
        bodyMedium: AppTextStyles.body12Regular,
        labelLarge: AppTextStyles.title14SemiBold,
        labelMedium: AppTextStyles.body12Medium,
        labelSmall: AppTextStyles.caption10Medium,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: AppColors.surfaceBackground,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppColors.coolGray200),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(96, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(96, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}
