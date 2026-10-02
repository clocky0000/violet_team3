import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Local prototype only: any six digits advance without server verification.
class PaymentVerificationCode extends StatefulWidget {
  const PaymentVerificationCode({super.key, required this.onVerified});
  final VoidCallback onVerified;
  @override
  State<PaymentVerificationCode> createState() =>
      _PaymentVerificationCodeState();
}

class _PaymentVerificationCodeState extends State<PaymentVerificationCode> {
  final _code = TextEditingController();
  Timer? _timer;
  Timer? _verificationTimer;
  int _seconds = 180;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds <= 1) timer.cancel();
      setState(() => _seconds = (_seconds - 1).clamp(0, 180));
    });
  }

  void _resend() {
    setState(() {
      _seconds = 180;
      _code.clear();
    });
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _verificationTimer?.cancel();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF28282C)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: const Key('payment-verification-code'),
              controller: _code,
              readOnly: _completed,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              decoration: const InputDecoration(
                hintText: '인증번호',
                hintStyle: TextStyle(color: Color(0xFFC3C6BD)),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 20,
                ),
              ),
              onChanged: (value) {
                if (value.length == 6 && !_completed) {
                  setState(() => _completed = true);
                  _timer?.cancel();
                  FocusScope.of(context).unfocus();
                  _verificationTimer = Timer(const Duration(seconds: 1), () {
                    if (mounted) widget.onVerified();
                  });
                }
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: _completed
                  ? const Color(0xFFFFEAE5)
                  : const Color(0xFFF1F2EF),
              borderRadius: BorderRadius.circular(4),
            ),
            child: _completed
                ? SizedBox(
                    key: const Key('verification-processing'),
                    width: 38,
                    height: 18,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var i = 0; i < 4; i++)
                          Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(
                                0xFFF45C3A,
                              ).withValues(alpha: 0.5 + i / 6),
                            ),
                          ),
                      ],
                    ),
                  )
                : Text(
                    '${(_seconds ~/ 60).toString().padLeft(2, '0')}:${(_seconds % 60).toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      color: Color(0xFF777A6D),
                      fontSize: 13,
                    ),
                  ),
          ),
          TextButton(
            onPressed: _completed ? null : _resend,
            child: const Text(
              '재전송',
              style: TextStyle(color: Color(0xFF92958C), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
