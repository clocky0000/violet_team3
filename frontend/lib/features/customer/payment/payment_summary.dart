import 'package:flutter/material.dart';

/// The same reservation summary for first-time and returning payments.
class PaymentSummary extends StatelessWidget {
  const PaymentSummary({super.key, required this.reservation});
  final Map<String, Object?> reservation;

  @override
  Widget build(BuildContext context) {
    final schedule = [reservation['date'], reservation['time']]
        .where((value) => value != null && value.toString().trim().isNotEmpty)
        .join(' ');
    final name = reservation['sellerName']?.toString().trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name == null || name.isEmpty ? '예약 상담사' : name,
          style: const TextStyle(fontSize: 18, color: Color(0xFF777A6D)),
        ),
        const SizedBox(height: 12),
        Text(
          '${reservation['price'] ?? ''}',
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Color(0xFF28282C),
          ),
        ),
        if (schedule.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            schedule,
            style: const TextStyle(fontSize: 14, color: Color(0xFF777A6D)),
          ),
        ],
      ],
    );
  }
}
