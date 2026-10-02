import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<void> copySellerContact(BuildContext context, String value) async {
  if (value.trim().isEmpty) return;
  String message;
  try {
    await Clipboard.setData(ClipboardData(text: value));
    message = '상담 연락처가 복사되었습니다.';
  } catch (_) {
    message = '복사하지 못했습니다. 다시 시도해주세요.';
  }
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
}
