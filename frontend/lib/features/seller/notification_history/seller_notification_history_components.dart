import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import 'seller_notification_history_api.dart';

class SellerNotificationHistorySection extends StatelessWidget {
  const SellerNotificationHistorySection({
    super.key,
    required this.notifications,
    this.bottomPadding = 28,
  });

  final List<SellerNotificationHistory> notifications;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    if (notifications.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        const _Division(),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 28, 20, bottomPadding),
          child: SizedBox(
            width: MediaQuery.sizeOf(context).width - 40,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '알림 발송 이력',
                  style: AppTextStyles.title18SemiBold.copyWith(
                    color: AppColors.gray900,
                  ),
                ),
                const SizedBox(height: 16),
                for (final notification in notifications) ...[
                  _NotificationCard(notification: notification),
                  if (notification != notifications.last)
                    const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification});

  final SellerNotificationHistory notification;

  @override
  Widget build(BuildContext context) {
    final caption = [
      notification.channel,
      notification.recipientPhone,
      if (notification.sentAt.isNotEmpty) notification.sentAt,
      if (notification.sentAt.isEmpty) notification.requestedAt,
    ].where((value) => value.isNotEmpty).join(' ・ ');
    final failure = notification.failureMessage;

    return Container(
      width: double.infinity,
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
                  notification.type,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title14SemiBold.copyWith(
                    color: AppColors.gray900,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _StatusPill(status: notification.status),
            ],
          ),
          if (caption.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body12Regular.copyWith(
                color: AppColors.gray500,
              ),
            ),
          ],
          if (failure.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              failure,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body12Regular.copyWith(
                color: AppColors.red500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final isFailed = status == '실패';
    final background = isFailed ? AppColors.gray200 : AppColors.primary100;
    final foreground = isFailed ? AppColors.red500 : AppColors.primary500;

    return Container(
      constraints: const BoxConstraints(minWidth: 52),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.isEmpty ? '대기' : status,
        textAlign: TextAlign.center,
        style: AppTextStyles.body12Medium.copyWith(color: foreground),
      ),
    );
  }
}

class _Division extends StatelessWidget {
  const _Division();

  @override
  Widget build(BuildContext context) {
    return Container(height: 8, color: AppColors.coolGray50);
  }
}
