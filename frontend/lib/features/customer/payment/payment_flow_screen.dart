import 'dart:async';
import 'package:flutter/material.dart';
import 'payment_identity_form.dart';
import 'registered_payment_screen.dart';
import 'payment_password_screen.dart';
import 'payment_account_screen.dart';

/// Payment UI preview. Information lives only for this route's lifetime.
class PaymentFlowScreen extends StatefulWidget {
  const PaymentFlowScreen({
    super.key,
    required this.reservation,
    this.onPay,
    this.hasRegisteredAccount = false,
  });
  final Future<void> Function()? onPay;
  final Map<String, Object?> reservation;
  final bool hasRegisteredAccount;

  @override
  State<PaymentFlowScreen> createState() => _PaymentFlowScreenState();
}

class _PaymentFlowScreenState extends State<PaymentFlowScreen> {
  static const _ink = Color(0xFF28282C);
  static const _placeholder = Color(0xFFF1F2EF);
  Timer? _timer;
  bool _loading = true;
  bool _useRegisteredAccount = false;
  bool _termsOpen = true;
  bool _agreed = false;
  bool _passwordStep = false;
  bool _accountStep = false;
  String _verifiedName = '';
  String _verifiedBirth = '';

  @override
  void initState() {
    super.initState();
    _useRegisteredAccount = widget.hasRegisteredAccount;
    _timer = Timer(const Duration(seconds: 1), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _showTermsDetail() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (sheetContext) => FractionallySizedBox(
        heightFactor: 0.94,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 36, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '서비스 이용약관 동의',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 28),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _placeholder,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const SingleChildScrollView(
                      child: Text(
                        '나중에 추가 예정',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.6,
                          color: Color(0xFF777A6D),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _button('확인', onTap: () => Navigator.of(sheetContext).pop()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _skeleton(double width, double height) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: _placeholder,
      borderRadius: BorderRadius.circular(4),
    ),
  );

  Widget _button(String label, {VoidCallback? onTap}) => SizedBox(
    width: double.infinity,
    height: 52,
    child: TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        backgroundColor: onTap == null ? const Color(0xFFE4E6E1) : _ink,
        foregroundColor: Colors.white,
        disabledForegroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (!_loading && _useRegisteredAccount) {
      return RegisteredPaymentScreen(
        reservation: widget.reservation,
        onPay: widget.onPay,
        onChangeAccount: () => setState(() => _useRegisteredAccount = false),
      );
    }
    if (_accountStep) {
      return PaymentAccountScreen(
        name: _verifiedName,
        birth: _verifiedBirth,
        reservation: widget.reservation,
        onPay: widget.onPay,
      );
    }
    if (_passwordStep) {
      return PaymentPasswordScreen(
        onRegistered: () => setState(() => _accountStep = true),
      );
    }
    return Scaffold(
      backgroundColor: Colors.white,
      body: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: double.infinity,
          child: SafeArea(
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 44,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            alignment: Alignment.centerLeft,
                            onPressed: () => Navigator.of(context).pop(false),
                            icon: const Icon(
                              Icons.arrow_back_ios_new,
                              size: 20,
                              color: _ink,
                            ),
                            tooltip: '뒤로',
                          ),
                        ),
                      ),
                      if (_loading) ...[
                        const SizedBox(height: 20),
                        _skeleton(164, 24),
                        const SizedBox(height: 12),
                        _skeleton(128, 36),
                        const SizedBox(height: 32),
                        const Text(
                          '결제 계좌',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: _ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          height: 52,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFC6C8C1)),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            children: [
                              _skeleton(20, 20),
                              const SizedBox(width: 8),
                              _skeleton(92, 14),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _placeholder,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  '변경',
                                  style: TextStyle(color: Color(0xFF92958C)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            const Icon(Icons.check_box, color: _ink, size: 24),
                            const SizedBox(width: 8),
                            const Text(
                              '현금영수증 발급',
                              style: TextStyle(fontSize: 14, color: _ink),
                            ),
                            const SizedBox(width: 16),
                            Expanded(child: _skeleton(100, 24)),
                            const Icon(
                              Icons.chevron_right,
                              color: Color(0xFF92958C),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Container(
                          height: 52,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _ink,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            '결제하기',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ] else ...[
                        const Center(
                          child: Text(
                            '본인 인증',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: _ink,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Expanded(
                          child: SingleChildScrollView(
                            child: PaymentIdentityForm(
                              onVerified: (name, birth) => setState(() {
                                _verifiedName = name;
                                _verifiedBirth = birth;
                                _passwordStep = true;
                              }),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!_loading && _termsOpen) ...[
                  const Positioned.fill(
                    child: ColoredBox(color: Color(0x66000000)),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(20, 36, 20, 32),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            '약관동의',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: _ink,
                            ),
                          ),
                          const SizedBox(height: 24),
                          InkWell(
                            onTap: () => setState(() => _agreed = !_agreed),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9F9F7),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check_box,
                                    color: _agreed
                                        ? _ink
                                        : const Color(0xFFE4E6E1),
                                    size: 24,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    '필수항목 모두 동의',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: _agreed
                                          ? _ink
                                          : const Color(0xFF92958C),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          for (var i = 0; i < 2; i++)
                            InkWell(
                              onTap: _showTermsDetail,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 6,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '[필수] 서비스 이용약관 동의',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF92958C),
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right,
                                      color: Color(0xFF92958C),
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          const SizedBox(height: 20),
                          _button(
                            '동의하고 계속하기',
                            onTap: _agreed
                                ? () => setState(() => _termsOpen = false)
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
