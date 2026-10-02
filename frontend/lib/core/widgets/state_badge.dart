import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum ReservationStatus { complete, confirmed, waiting, cancelRequested }

class StateBadge extends StatelessWidget {
  const StateBadge({super.key, this.status = ReservationStatus.complete});

  final ReservationStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        _label,
        textAlign: TextAlign.center,
        style: AppTextStyles.caption10Medium.copyWith(color: _textColor),
      ),
    );
  }

  String get _label {
    return switch (status) {
      ReservationStatus.complete => '진행 완료',
      ReservationStatus.confirmed => '예약 확정',
      ReservationStatus.waiting => '승인 대기',
      ReservationStatus.cancelRequested => '취소 요청',
    };
  }

  Color get _backgroundColor {
    return switch (status) {
      ReservationStatus.complete => AppColors.coolGray500,
      ReservationStatus.confirmed => AppColors.pink200,
      ReservationStatus.waiting => AppColors.blue200,
      ReservationStatus.cancelRequested => AppColors.red200,
    };
  }

  Color get _textColor {
    return switch (status) {
      ReservationStatus.complete => AppColors.gray500,
      ReservationStatus.confirmed => AppColors.primary500,
      ReservationStatus.waiting => AppColors.blue500,
      ReservationStatus.cancelRequested => AppColors.red500,
    };
  }
}
