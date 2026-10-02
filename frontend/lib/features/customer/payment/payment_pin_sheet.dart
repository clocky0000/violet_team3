import 'dart:async';
import 'package:flutter/material.dart';

/// UI-only payment confirmation. Does not store a PIN or contact a service.
class PaymentPinSheet extends StatefulWidget {
  const PaymentPinSheet({super.key, this.onPay});
  final Future<void> Function()? onPay;

  @override
  State<PaymentPinSheet> createState() => _PaymentPinSheetState();
}

class _PaymentPinSheetState extends State<PaymentPinSheet> {
  int _length = 0;
  bool _complete = false;
  bool _busy = false;
  String? _error;
  Timer? _timer;
  static const _ink = Color(0xFF28282C);
  static const _muted = Color(0xFF92958C);

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _press(String key) {
    if (_complete || _busy) return;
    setState(() {
      if (key == 'clear') {
        _length = 0;
      } else if (key == 'delete') {
        if (_length > 0) _length--;
      } else {
        _length++;
      }
      if (_length == 6) {
        _length = 0;
        _busy = true;
        _submit();
      }
    });
  }

  Future<void> _submit() async {
    try {
      await widget.onPay?.call();
      if (!mounted) return;
      setState(() {
        _complete = true;
        _busy = false;
        _error = null;
      });
      _timer = Timer(const Duration(milliseconds: 1500), () {
        if (mounted) Navigator.of(context).pop(true);
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_complete && !_busy,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 250),
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * (_complete ? .36 : .64),
          child: SafeArea(
            top: false,
            child: _busy
                ? const Center(child: CircularProgressIndicator())
                : _complete
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: Color(0xFFF04B23),
                          size: 38,
                        ),
                        SizedBox(height: 22),
                        Text(
                          '결제가 완료되었어요!',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: _ink,
                          ),
                        ),
                      ],
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.fromLTRB(18, 32, 18, 24),
                    child: Column(
                      children: [
                        if (_error != null)
                          Text(
                            _error!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        const Text(
                          '비밀번호 입력',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: _ink,
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                6,
                                (i) => Container(
                                  key: ValueKey('payment-pin-dot-$i'),
                                  width: 16,
                                  height: 16,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: i < _length
                                        ? _ink
                                        : const Color(0xFFE4E6E1),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() => _length = 0);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  '미리보기에서는 숫자 6자리를 입력하면 진행할 수 있어요.',
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            '비밀번호를 잊어버리셨나요?',
                            style: TextStyle(
                              color: _muted,
                              fontSize: 13,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Column(
                            children: [
                              for (final row in [
                                ['1', '6', '5'],
                                ['8', '2', '9'],
                                ['0', '7', '4'],
                                ['clear', '3', 'delete'],
                              ])
                                Expanded(
                                  child: Row(
                                    children: [
                                      for (final key in row)
                                        Expanded(
                                          child: TextButton(
                                            key: ValueKey(
                                              'payment-pin-key-$key',
                                            ),
                                            onPressed: () => _press(key),
                                            child: key == 'delete'
                                                ? const Icon(
                                                    Icons.backspace_outlined,
                                                    color: _muted,
                                                    size: 26,
                                                  )
                                                : Text(
                                                    key == 'clear'
                                                        ? '전체삭제'
                                                        : key,
                                                    style: TextStyle(
                                                      fontSize: key == 'clear'
                                                          ? 14
                                                          : 26,
                                                      color: key == 'clear'
                                                          ? _muted
                                                          : _ink,
                                                    ),
                                                  ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
