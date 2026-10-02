import 'payment_summary.dart';
import 'package:flutter/material.dart';
import 'payment_pin_sheet.dart';
import 'payment_verification_code.dart';

class RegisteredPaymentScreen extends StatefulWidget {
  const RegisteredPaymentScreen({
    super.key,
    required this.reservation,
    this.onPay,
    required this.onChangeAccount,
  });
  final Future<void> Function()? onPay;
  final Map<String, Object?> reservation;
  final VoidCallback onChangeAccount;
  @override
  State<RegisteredPaymentScreen> createState() =>
      _RegisteredPaymentScreenState();
}

class _RegisteredPaymentScreenState extends State<RegisteredPaymentScreen> {
  bool _busy = false;
  bool _receipt = true;
  static const _ink = Color(0xFF28282C);
  String get _phone {
    final digits = '${widget.reservation['notifyPhone'] ?? ''}'.replaceAll(
      RegExp(r'\D'),
      '',
    );
    return digits.length >= 7
        ? '${digits.substring(0, 3)}-****-${digits.substring(digits.length - 4)}'
        : '010-****-5678';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _pay();
    });
  }

  Future<void> _pay() async {
    if (_busy) return;
    setState(() => _busy = true);
    final verified = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 36, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock, color: Color(0xFFC3C6BD), size: 22),
                const SizedBox(height: 14),
                const Text(
                  '본인 확인',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '$_phone로 전송된 인증번호를 입력해 주세요.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF777A6D),
                  ),
                ),
                const SizedBox(height: 24),
                PaymentVerificationCode(
                  onVerified: () => Navigator.of(sheetContext).pop(true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (verified != true) {
      setState(() => _busy = false);
      return;
    }
    final completed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      useSafeArea: true,
      backgroundColor: Colors.white,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => PaymentPinSheet(onPay: widget.onPay),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (completed == true) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: double.infinity,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            tooltip: '뒤로',
                            icon: const Icon(
                              Icons.arrow_back_ios_new,
                              size: 20,
                              color: _ink,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        PaymentSummary(reservation: widget.reservation),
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
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFC6C8C1)),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  '카카오뱅크 9343',
                                  style: TextStyle(fontSize: 16, color: _ink),
                                ),
                              ),
                              TextButton(
                                onPressed: _busy
                                    ? null
                                    : widget.onChangeAccount,
                                child: const Text(
                                  '변경',
                                  style: TextStyle(color: Color(0xFF92958C)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Checkbox(
                              value: _receipt,
                              activeColor: _ink,
                              onChanged: (value) =>
                                  setState(() => _receipt = value!),
                            ),
                            const Text(
                              '현금영수증 발급',
                              style: TextStyle(fontSize: 14, color: _ink),
                            ),
                            const Spacer(),
                            Flexible(
                              child: Text(
                                _phone,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF92958C),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 52,
                          child: TextButton(
                            onPressed: _busy ? null : _pay,
                            style: TextButton.styleFrom(
                              backgroundColor: _ink,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              '결제하기',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
