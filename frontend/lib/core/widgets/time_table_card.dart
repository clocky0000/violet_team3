import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'state_badge.dart';
import 'timetable_geometry.dart';

class TimeTableCard extends StatelessWidget {
  const TimeTableCard({
    super.key,
    this.status = ReservationStatus.complete,
    this.name = '라이언',
    this.method = '카톡',
    this.durationMinutes = 15,
    this.width = 286,
  });

  final ReservationStatus status;
  final String name;
  final String method;
  final int durationMinutes;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: _height,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          StateBadge(status: status),
          const SizedBox(width: 12),
          Flexible(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.title14SemiBold.copyWith(
                      color: _nameColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    '$method · $durationMinutes분',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body12Regular.copyWith(
                      color: _detailColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double get _height {
    return TimetableGeometry.duration(
      durationMinutes,
    ).clamp(0, double.infinity);
  }

  Color get _backgroundColor {
    return switch (status) {
      ReservationStatus.complete => AppColors.coolGray200,
      ReservationStatus.confirmed => AppColors.pink50,
      ReservationStatus.waiting => AppColors.blue50,
      ReservationStatus.cancelRequested => AppColors.red50,
    };
  }

  Color get _nameColor {
    return switch (status) {
      ReservationStatus.complete => AppColors.gray400,
      ReservationStatus.confirmed ||
      ReservationStatus.cancelRequested ||
      ReservationStatus.waiting => AppColors.gray800,
    };
  }

  Color get _detailColor {
    return switch (status) {
      ReservationStatus.complete => AppColors.gray400,
      ReservationStatus.confirmed ||
      ReservationStatus.cancelRequested ||
      ReservationStatus.waiting => AppColors.gray500,
    };
  }
}
