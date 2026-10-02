import 'payment_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'payment_pin_sheet.dart';

/// Local payment prototype; no bank, SMS, ARS or payment requests are made.
class PaymentAccountScreen extends StatefulWidget {
  const PaymentAccountScreen({
    super.key,
    required this.name,
    required this.birth,
    required this.reservation,
    this.onPay,
  });
  final String name;
  final String birth;
  final Future<void> Function()? onPay;
  final Map<String, Object?> reservation;
  @override
  State<PaymentAccountScreen> createState() => _PaymentAccountScreenState();
}

class _PaymentAccountScreenState extends State<PaymentAccountScreen> {
  static const _ink = Color(0xFF28282C);
  static const _muted = Color(0xFF777A6D);
  static const _fill = Color(0xFFF1F2EF);
  final _account = TextEditingController();
  final _code = TextEditingController();
  String? _bank;
  int _step = 0;
  bool _registered = false;
  bool _noticeOpen = false;

  @override
  void dispose() {
    _account.dispose();
    _code.dispose();
    super.dispose();
  }

  Widget _button(String text, VoidCallback? action) => SizedBox(
    width: double.infinity,
    height: 52,
    child: TextButton(
      onPressed: action,
      style: TextButton.styleFrom(
        backgroundColor: action == null ? const Color(0xFFE4E6E1) : _ink,
        foregroundColor: Colors.white,
        disabledForegroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(text, style: const TextStyle(fontSize: 18)),
    ),
  );

  Widget _field(TextEditingController c, String hint, String key, int limit) =>
      TextField(
        key: ValueKey(key),
        controller: c,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(limit),
        ],
        onChanged: (_) => setState(() {}),
        style: const TextStyle(fontSize: 18, color: _ink),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFFC3C6BD)),
          contentPadding: const EdgeInsets.all(16),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
        ),
      );

  Future<void> _moreBanks() async {
    final bank = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  '은행 선택',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
              ),
              for (final bank in [
                '카카오뱅크',
                '농협',
                '국민은행',
                '신한은행',
                '우리은행',
                '하나은행',
                '기업은행',
                '토스뱅크',
              ])
                ListTile(
                  title: Text(bank),
                  onTap: () => Navigator.of(context).pop(bank),
                ),
            ],
          ),
        ),
      ),
    );
    if (mounted && bank != null) setState(() => _bank = bank);
  }

  Future<void> _finishArs() async {
    if (_noticeOpen) return;
    _noticeOpen = true;
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 36, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '자동이체 등록 문자가 가더라도\n놀라지 마세요!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '해당 문자는 은행에서 보내는 계좌 등록 안내일 뿐,\n고객님 요청 없이 자동출금이나 이체가 되지는 않습니다.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, height: 1.6, color: _muted),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: _fill,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '자동이체 등록 완료',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: _ink,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      '[Web발신]\n[00은행] 000님의 출금계좌(1234)에\n자동이체가 등록되었습니다.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.6,
                        color: _muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _button('확인', () => Navigator.of(context).pop(true)),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    _noticeOpen = false;
    if (confirmed == true) setState(() => _registered = true);
  }

  Future<void> _pay() async {
    if (_noticeOpen) return;
    _noticeOpen = true;
    final complete = await showModalBottomSheet<bool>(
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
    _noticeOpen = false;
    if (complete == true) Navigator.of(context).pop(true);
  }

  Widget _bankChoice(String bank) => OutlinedButton(
    onPressed: () => setState(() => _bank = bank),
    style: OutlinedButton.styleFrom(
      foregroundColor: _bank == bank ? _ink : const Color(0xFF92958C),
      side: BorderSide(
        color: _bank == bank ? _ink : const Color(0xFFC3C6BD),
        width: _bank == bank ? 2 : 1,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    ),
    child: Text(bank, style: const TextStyle(fontSize: 16)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: double.infinity,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      tooltip: '뒤로',
                      onPressed: () {
                        if (_step > 0 && !_registered) {
                          setState(() {
                            _step--;
                            _code.clear();
                          });
                        } else {
                          Navigator.of(context).pop(false);
                        }
                      },
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        size: 20,
                        color: _ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _registered ? '결제' : '계좌 등록',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_registered) ...[
                    PaymentSummary(reservation: widget.reservation),
                    const SizedBox(height: 28),
                    const Text(
                      '결제 계좌',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _accountSummary(),
                    const SizedBox(height: 28),
                    _button('결제하기', _pay),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: _ink),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var i = 0; i < 3; i++)
                                Container(
                                  width: 8,
                                  height: 8,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: i <= _step
                                        ? _ink
                                        : const Color(0xFFE4E6E1),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (_step == 0) ...[
                            Text(
                              '${widget.name}(${widget.birth})님 명의의 계좌만 등록할 수 있어요.',
                              style: const TextStyle(
                                fontSize: 13,
                                color: _muted,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _field(
                              _account,
                              '계좌번호',
                              'payment-account-number',
                              20,
                            ),
                            if (_account.text.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        children: [
                                          _bankChoice('카카오뱅크'),
                                          const SizedBox(width: 8),
                                          _bankChoice('농협'),
                                          if (_bank != null &&
                                              ![
                                                '카카오뱅크',
                                                '농협',
                                              ].contains(_bank)) ...[
                                            const SizedBox(width: 8),
                                            _bankChoice(_bank!),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _moreBanks,
                                    child: const Text(
                                      '더보기',
                                      style: TextStyle(color: _muted),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 16),
                            _button(
                              '등록',
                              _account.text.isNotEmpty && _bank != null
                                  ? () {
                                      FocusScope.of(context).unfocus();
                                      setState(() => _step = 1);
                                    }
                                  : null,
                            ),
                          ] else if (_step == 1) ...[
                            const Text(
                              '입금내역에 표시된 ‘P’ 뒤의 숫자 3자리를 입력해주세요.',
                              style: TextStyle(fontSize: 13, color: _muted),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: _fill,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          '입금자명',
                                          style: TextStyle(color: _muted),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            const Text(
                                              'P',
                                              style: TextStyle(
                                                fontSize: 24,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: _field(
                                                _code,
                                                '',
                                                'payment-deposit-code',
                                                3,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 24),
                                  const Column(
                                    children: [
                                      Text(
                                        '입금',
                                        style: TextStyle(color: _muted),
                                      ),
                                      SizedBox(height: 12),
                                      Text(
                                        '1원',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            _button(
                              '확인',
                              _code.text.length == 3
                                  ? () {
                                      FocusScope.of(context).unfocus();
                                      setState(() => _step = 2);
                                    }
                                  : null,
                            ),
                          ] else ...[
                            const Text(
                              'ARS 인증',
                              style: TextStyle(fontSize: 16, color: _ink),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              '인증 전화 안내 음성을 듣고 아래의 숫자를 눌러주세요.',
                              style: TextStyle(fontSize: 13, color: _muted),
                            ),
                            const SizedBox(height: 28),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (final digit in ['3', '2'])
                                  Container(
                                    width: 82,
                                    height: 82,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: _fill,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      digit,
                                      style: const TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                        color: _ink,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: () =>
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        '화면 미리보기에서는 실제 인증 전화가 오지 않습니다. 인증완료를 눌러 진행해주세요.',
                                      ),
                                    ),
                                  ),
                              child: const Text(
                                '전화가 오지 않나요?',
                                style: TextStyle(
                                  color: Color(0xFF92958C),
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _button('인증완료', _finishArs),
                          ],
                          const SizedBox(height: 4),
                        ],
                      ),
                    ),
                    if (_step > 0) ...[
                      const SizedBox(height: 8),
                      _accountSummary(),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _accountSummary() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      border: Border.all(color: const Color(0xFFC3C6BD)),
      borderRadius: BorderRadius.circular(3),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            '$_bank  ${_account.text}',
            style: const TextStyle(color: _muted, fontSize: 14),
          ),
        ),
        if (_step == 1 || _registered)
          TextButton(
            onPressed: () => setState(() {
              _registered = false;
              _step = 0;
              _code.clear();
            }),
            child: const Text('수정', style: TextStyle(color: _muted)),
          )
        else
          const Icon(Icons.check_circle, color: Color(0xFF37BE80)),
      ],
    ),
  );
}
