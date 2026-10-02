import 'package:flutter/services.dart';

String formatPhoneNumber(String value) {
  final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.length != 11) return value.trim();
  return '${digits.substring(0, 3)}-${digits.substring(3, 7)}-${digits.substring(7)}';
}

class PhoneNumberFormatter extends TextInputFormatter {
  const PhoneNumberFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;
    var caret = newValue.selection.extentOffset.clamp(0, text.length);
    // Backspacing a separator also removes the preceding digit.
    if (oldValue.selection.isCollapsed && newValue.selection.isCollapsed &&
        oldValue.text.length == text.length + 1 && caret < oldValue.text.length &&
        oldValue.text[caret] == '-' && caret > 0 &&
        oldValue.selection.extentOffset == caret + 1) {
      text = text.replaceRange(caret - 1, caret, '');
      caret--;
    }
    var digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 11) digits = digits.substring(0, 11);
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 3 || i == 7) buffer.write('-');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();
    int offsetFor(int offset) {
      final count = text.substring(0, offset.clamp(0, text.length))
          .replaceAll(RegExp(r'[^0-9]'), '').length.clamp(0, digits.length);
      return (count + (count > 3 ? 1 : 0) + (count > 7 ? 1 : 0)).clamp(0, formatted.length);
    }
    return TextEditingValue(text: formatted, selection: newValue.selection.isCollapsed
      ? TextSelection.collapsed(offset: offsetFor(caret))
      : TextSelection(baseOffset: offsetFor(newValue.selection.baseOffset), extentOffset: offsetFor(newValue.selection.extentOffset)));
  }
}
