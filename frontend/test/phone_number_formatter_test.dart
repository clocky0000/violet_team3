import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/core/formatters/phone_number_formatter.dart';

void main() {
  const formatter = PhoneNumberFormatter();
  TextEditingValue value(String text, [int? cursor]) => TextEditingValue(
    text: text, selection: TextSelection.collapsed(offset: cursor ?? text.length));
  test('formats numeric typing and pasted phone numbers', () {
    for (final input in ['01012345678', '010-1234-5678', '010 1234 5678']) {
      final result = formatter.formatEditUpdate(TextEditingValue.empty, value(input));
      expect(result.text, '010-1234-5678');
      expect(result.selection.extentOffset, 13);
    }
    expect(formatter.formatEditUpdate(value('010'), value('0101')).text, '010-1');
    expect(formatter.formatEditUpdate(TextEditingValue.empty, value('010123456789')).text, '010-1234-5678');
  });
  test('backspace across separator removes a digit instead of trapping cursor', () {
    final result = formatter.formatEditUpdate(value('010-1234', 4), value('0101234', 3));
    expect(result.text, '011-234');
    expect(result.selection.extentOffset, 2);
  });
  test('middle edit preserves caret and full deletion clears field', () {
    final result = formatter.formatEditUpdate(value('010-1234-5678', 6), value('010-1934-5678', 6));
    expect(result.text, '010-1934-5678');
    expect(result.selection.extentOffset, 6);
    expect(formatter.formatEditUpdate(value('010-1234-5678'), value('')).text, '');
  });
  test('API formatting preserves formatted input and does not truncate invalid values', () {
    expect(formatPhoneNumber('01012345678'), '010-1234-5678');
    expect(formatPhoneNumber('010-1234-5678'), '010-1234-5678');
    expect(formatPhoneNumber('010123456789'), '010123456789');
  });
}
