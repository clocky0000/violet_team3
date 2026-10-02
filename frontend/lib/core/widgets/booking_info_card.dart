import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum BookingInfoCardTextSize { body12, title14 }

class BookingInfoRow {
  const BookingInfoRow({required this.title, required this.value});

  final String title;
  final String value;
}

class BookingInfoCard extends StatelessWidget {
  const BookingInfoCard({
    super.key,
    this.rows = const [BookingInfoRow(title: 'Title', value: 'Text')],
    this.textSize = BookingInfoCardTextSize.body12,
    this.width = 335,
  }) : totalLabel = null,
       totalValue = null;

  const BookingInfoCard.price({
    super.key,
    this.rows = const [
      BookingInfoRow(title: 'Title', value: 'Text'),
      BookingInfoRow(title: 'Title', value: 'Text'),
    ],
    this.totalLabel = 'Title',
    this.totalValue = 'Text',
    this.width = 335,
  }) : textSize = BookingInfoCardTextSize.title14;

  final List<BookingInfoRow> rows;
  final BookingInfoCardTextSize textSize;
  final String? totalLabel;
  final String? totalValue;
  final double width;

  bool get _isPrice => totalLabel != null && totalValue != null;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.coolGray50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in rows) ...[
            _InfoLine(row: row, textSize: textSize),
            if (row != rows.last) const SizedBox(height: 10),
          ],
          if (_isPrice) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(height: 1, color: AppColors.gray200),
            ),
            const SizedBox(height: 10),
            _TotalLine(label: totalLabel!, value: totalValue!),
          ],
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.row, required this.textSize});

  final BookingInfoRow row;
  final BookingInfoCardTextSize textSize;

  @override
  Widget build(BuildContext context) {
    final titleStyle = switch (textSize) {
      BookingInfoCardTextSize.body12 => AppTextStyles.body12Regular,
      BookingInfoCardTextSize.title14 => AppTextStyles.title14Regular,
    };
    final valueStyle = switch (textSize) {
      BookingInfoCardTextSize.body12 => AppTextStyles.body12Medium,
      BookingInfoCardTextSize.title14 => AppTextStyles.title14Medium,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              row.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: titleStyle.copyWith(color: AppColors.gray700),
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              row.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: valueStyle.copyWith(color: AppColors.gray900),
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalLine extends StatelessWidget {
  const _TotalLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.title16SemiBold.copyWith(
                color: AppColors.gray900,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: AppTextStyles.title16SemiBold.copyWith(
                color: AppColors.primary500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
