import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'payment_verification_code.dart';

class PaymentIdentityForm extends StatefulWidget {
  const PaymentIdentityForm({super.key, this.onVerified});
  final void Function(String name, String birth)? onVerified;
  @override
  State<PaymentIdentityForm> createState() => _PaymentIdentityFormState();
}

class _PaymentIdentityFormState extends State<PaymentIdentityForm> {
  static const _ink = Color(0xFF28282C);
  static const _muted = Color(0xFFC3C6BD);
  final _name = TextEditingController();
  final _birth = TextEditingController();
  final _digit = TextEditingController();
  final _phone = TextEditingController();
  String? _carrier;
  bool _codeRequested = false;
  bool _verified = false;

  bool get _hasName => _name.text.trim().isNotEmpty;
  bool get _hasBirth =>
      _birth.text.length == 6 && RegExp(r'^[1-8]$').hasMatch(_digit.text);
  bool get _ready =>
      _hasName &&
      _hasBirth &&
      _carrier != null &&
      RegExp(r'^01[0-9]{8,9}$').hasMatch(_phone.text.replaceAll('-', ''));

  @override
  void dispose() {
    for (final c in [_name, _birth, _digit, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _input(
    String key,
    TextEditingController controller,
    String hint, {
    int? digits,
  }) => TextField(
    key: ValueKey(key),
    controller: controller,
    textAlign: digits == 1 ? TextAlign.center : TextAlign.start,
    keyboardType: digits == null ? TextInputType.name : TextInputType.number,
    maxLength: digits,
    maxLengthEnforcement: MaxLengthEnforcement.enforced,
    inputFormatters: digits == null
        ? null
        : [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(
              digits,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
            ),
          ],
    onChanged: (_) => setState(() {}),
    style: const TextStyle(fontSize: 16, color: _ink),
    decoration: InputDecoration(
      counterText: '',
      hintText: hint,
      hintStyle: const TextStyle(color: _muted, fontSize: 14),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      contentPadding: EdgeInsets.symmetric(
        horizontal: digits == 1 ? 4 : 14,
        vertical: 20,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (_verified) return const Text('본인 인증이 완료되었어요.');
    if (_codeRequested) {
      return PaymentVerificationCode(
        onVerified: () {
          setState(() => _verified = true);
          widget.onVerified?.call(_name.text.trim(), _birth.text);
        },
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: _muted),
            borderRadius: BorderRadius.circular(4),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            children: [
              _input('identity-name', _name, '이름'),
              if (_hasName) ...[
                const Divider(height: 1, color: _muted),
                Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: _input(
                        'identity-birth',
                        _birth,
                        '생년월일 6자리',
                        digits: 6,
                      ),
                    ),
                    const Text(
                      '−',
                      style: TextStyle(color: Color(0xFF92958C), fontSize: 18),
                    ),
                    SizedBox(
                      width: 32,
                      child: _input('identity-digit', _digit, '1', digits: 1),
                    ),
                    const Expanded(
                      flex: 4,
                      child: Text(
                        '• • • • • •',
                        style: TextStyle(
                          color: Color(0xFF92958C),
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (_hasName && _hasBirth) ...[
                const Divider(height: 1, color: _muted),
                Row(
                  children: [
                    SizedBox(
                      width: 98,
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          key: const Key('identity-carrier'),
                          value: _carrier,
                          isExpanded: true,
                          padding: const EdgeInsets.only(left: 14),
                          hint: const Text(
                            '통신사',
                            style: TextStyle(color: _muted, fontSize: 14),
                          ),
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: Color(0xFF92958C),
                            size: 20,
                          ),
                          items:
                              [
                                    'SKT',
                                    'KT',
                                    'LG U+',
                                    'SKT 알뜰폰',
                                    'KT 알뜰폰',
                                    'LG U+ 알뜰폰',
                                  ]
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(
                                        c,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (value) =>
                              setState(() => _carrier = value),
                        ),
                      ),
                    ),
                    Expanded(
                      child: _input(
                        'identity-phone',
                        _phone,
                        '전화번호',
                        digits: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 52,
          child: TextButton(
            onPressed: _ready
                ? () {
                    FocusScope.of(context).unfocus();
                    setState(() => _codeRequested = true);
                  }
                : null,
            style: TextButton.styleFrom(
              backgroundColor: _ready ? _ink : const Color(0xFFE4E6E1),
              foregroundColor: Colors.white,
              disabledForegroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              '인증번호 요청',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}
