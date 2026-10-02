import 'package:flutter/material.dart';
import '../api/api_utils.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'application_badge.dart';

enum ApplicationListCardState { normal, cancel }

class ApplicationListCard extends StatelessWidget {
  const ApplicationListCard.time({
    super.key,
    this.date = '8월 17일',
    this.time = '20:15',
    this.durationMinutes = 30,
    this.method = '전화',
    this.state = ApplicationListCardState.normal,
    this.width = 335,
    this.onTap,
  }) : type = ApplicationType.time,
       questionCount = null;

  const ApplicationListCard.question({
    super.key,
    this.date = '8월 17일',
    this.questionCount = 3,
    this.state = ApplicationListCardState.normal,
    this.width = 335,
    this.onTap,
  }) : type = ApplicationType.question,
       time = null,
       durationMinutes = null,
       method = null;

  final ApplicationType type;
  final String date;
  final String? time;
  final int? durationMinutes;
  final String? method;
  final int? questionCount;
  final ApplicationListCardState state;
  final double width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cancelling = state == ApplicationListCardState.cancel;
    final content = Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.baseWhite,
        border: Border.all(color: AppColors.coolGray200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ApplicationBadge(type: type, compact: true),
          const SizedBox(height: 8),
          Text(
            _description,
            style: AppTextStyles.title14Medium.copyWith(
              color: AppColors.gray800,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.coolGray50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    cancelling ? '취소 요청' : '승인 대기',
                    style: AppTextStyles.body12Medium.copyWith(
                      color: cancelling ? AppColors.red500 : AppColors.gray600,
                    ),
                  ),
                ),
                Text(
                  cancelling ? '요청 내용 확인하기' : '신청 내용 확인하기',
                  style: AppTextStyles.body12SemiBold.copyWith(
                    color: AppColors.primary500,
                  ),
                ),
                const SizedBox(width: 2),
                SvgPicture.asset(
                  'assets/icons/application_detail_chevron.svg',
                  width: 16,
                  height: 16,
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (onTap == null) {
      return content;
    }

    return GestureDetector(onTap: onTap, child: content);
  }

  String get _description {
    return switch (type) {
      ApplicationType.time =>
        '$date ${formatHourMinute(time)} · ${durationMinutes ?? 0}분 · ${method ?? ''}',
      ApplicationType.question => '$date · 질문 ${questionCount ?? 0}개',
    };
  }
}
