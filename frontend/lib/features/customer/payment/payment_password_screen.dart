import 'dart:math';

import 'package:flutter/material.dart';

/// Temporary UI-only PIN entry. Never persists or sends the entered digits.
class PaymentPasswordScreen extends StatefulWidget {
  const PaymentPasswordScreen({super.key, this.onRegistered});
  final VoidCallback? onRegistered;
  @override
  State<PaymentPasswordScreen> createState() => _PaymentPasswordScreenState();
}

class _PaymentPasswordScreenState extends State<PaymentPasswordScreen> {
  static const _ink = Color(0xFF28282C);
  final Random _random = Random.secure();
  late final List<String> _digits = List.generate(10, (index) => '$index')
    ..shuffle(_random);
  String _pin = '';
  String _confirmation = '';
  bool _confirming = false;
  bool _complete = false;
  String? _error;

  void _press(String digit) {
    if (_complete) return;
    setState(() {
      _error = null;
      if (!_confirming) {
        _pin += digit;
        if (_pin.length == 6) {
          _confirming = true;
          final previous = _digits.join();
          do {
            _digits.shuffle(_random);
          } while (_digits.join() == previous);
        }
      } else {
        _confirmation += digit;
        if (_confirmation.length == 6) {
          if (_confirmation == _pin) {
            _pin = '';
            _confirmation = '';
            _complete = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) widget.onRegistered?.call();
            });
          } else {
            _confirmation = '';
            _error = '비밀번호가 일치하지 않아요. 다시 입력해주세요.';
          }
        }
      }
    });
  }

  void _back() {
    if (_confirming && !_complete) {
      setState(() {
        _confirming = false;
        _pin = '';
        _confirmation = '';
        _error = null;
      });
    } else {
      Navigator.of(context).pop(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final length = _confirming ? _confirmation.length : _pin.length;
    return PopScope(
      canPop: !_confirming || _complete,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: double.infinity,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: _back,
                        tooltip: '뒤로',
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: _ink,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _complete
                          ? '비밀번호 등록 완료'
                          : _confirming
                          ? '비밀번호 확인'
                          : '비밀번호 등록',
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _complete
                          ? '비밀번호 등록이 완료되었어요.'
                          : _confirming
                          ? '입력한 비밀번호를 다시 입력해 주세요.'
                          : '결제시 사용할 비밀번호를 입력해 주세요.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF777A6D),
                        fontSize: 13,
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!_complete)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  for (var i = 0; i < 6; i++)
                                    Container(
                                      key: ValueKey('pin-dot-$i'),
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                      width: 16,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: i < length
                                            ? _ink
                                            : const Color(0xFFE4E6E1),
                                      ),
                                    ),
                                ],
                              ),
                            if (_error != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: Text(
                                  _error!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFFF45C3A),
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(flex: 1),
                    if (!_complete)
                      Flexible(
                        flex: 4,
                        child: Column(
                          children: [
                            for (final row in [
                              _digits.sublist(0, 3),
                              _digits.sublist(3, 6),
                              _digits.sublist(6, 9),
                              ['', _digits[9], 'delete'],
                            ])
                              Expanded(
                                child: Row(
                                  children: [
                                    for (final key in row)
                                      Expanded(
                                        child: key.isEmpty
                                            ? const SizedBox()
                                            : TextButton(
                                                key: ValueKey('pin-key-$key'),
                                                onPressed: () {
                                                  if (key != 'delete') {
                                                    _press(key);
                                                    return;
                                                  }
                                                  setState(() {
                                                    _error = null;
                                                    if (_confirming &&
                                                        _confirmation
                                                            .isNotEmpty) {
                                                      _confirmation =
                                                          _confirmation
                                                              .substring(
                                                                0,
                                                                _confirmation
                                                                        .length -
                                                                    1,
                                                              );
                                                    }
                                                    if (!_confirming &&
                                                        _pin.isNotEmpty) {
                                                      _pin = _pin.substring(
                                                        0,
                                                        _pin.length - 1,
                                                      );
                                                    }
                                                  });
                                                },
                                                child: key == 'delete'
                                                    ? const Icon(
                                                        Icons
                                                            .backspace_outlined,
                                                        color: Color(
                                                          0xFF92958C,
                                                        ),
                                                        size: 26,
                                                      )
                                                    : Text(
                                                        key,
                                                        style: const TextStyle(
                                                          fontSize: 24,
                                                          color: _ink,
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
      ),
    );
  }
}
