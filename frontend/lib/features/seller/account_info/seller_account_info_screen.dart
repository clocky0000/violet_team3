import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'seller_account_info_api.dart';
import 'seller_account_info_components.dart';

class SellerAccountInfoScreen extends StatefulWidget {
  const SellerAccountInfoScreen({super.key});

  @override
  State<SellerAccountInfoScreen> createState() =>
      _SellerAccountInfoScreenState();
}

class _SellerAccountInfoScreenState extends State<SellerAccountInfoScreen> {
  final SellerAccountInfoApi _api = SellerAccountInfoApi();
  final TextEditingController _newPhoneController = TextEditingController();
  final TextEditingController _phoneCodeController = TextEditingController();
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();

  late Future<SellerAccountInfo> _accountInfo = _api.fetchAccountInfo();
  _AccountChangeSheet _sheet = _AccountChangeSheet.none;
  var _phoneCodeRequested = false;
  var _loading = false;
  String? _message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _hasModalOverlay
          ? AppColors.black.withValues(alpha: 0.36)
          : AppColors.baseWhite,
      body: FutureBuilder<SellerAccountInfo>(
        future: _accountInfo,
        builder: (context, snapshot) {
          final accountInfo =
              snapshot.data ??
              const SellerAccountInfo(phoneNumber: '', joinedDate: '');

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: double.infinity),
              child: SizedBox.expand(
                child: ColoredBox(
                  color: AppColors.baseWhite,
                  child: Stack(
                    children: [
                      SellerAccountInfoContent(
                        accountInfo: accountInfo,
                        onBack: () => Navigator.of(context).pop(),
                        onPhoneChangeTap: _openPhoneSheet,
                        onLogoutTap: () {},
                        onWithdrawTap: () {},
                      ),
                      if (_sheet == _AccountChangeSheet.phone)
                        SellerAccountChangeSheet(
                          title: '휴대폰 번호 변경',
                          primaryLabel: _phoneCodeRequested
                              ? '변경 완료'
                              : '인증번호 받기',
                          canSubmit: _canSubmitPhone,
                          loading: _loading,
                          message: _message,
                          onClose: _closeSheet,
                          onSubmit: _phoneCodeRequested
                              ? _verifyPhoneChange
                              : _requestPhoneChange,
                          children: [
                            SellerAccountTextField(
                              label: '새 휴대폰 번호',
                              controller: _newPhoneController,
                              hintText: '010-0000-0000',
                              keyboardType: TextInputType.phone,
                              onChanged: (_) => setState(() => _message = null),
                            ),
                            if (_phoneCodeRequested) ...[
                              const SizedBox(height: 16),
                              SellerAccountTextField(
                                label: '인증번호',
                                controller: _phoneCodeController,
                                hintText: '인증번호 6자리',
                                keyboardType: TextInputType.number,
                                onChanged: (_) =>
                                    setState(() => _message = null),
                              ),
                            ],
                          ],
                        ),
                      if (_sheet == _AccountChangeSheet.password)
                        SellerAccountChangeSheet(
                          title: '비밀번호 변경',
                          primaryLabel: '변경 완료',
                          canSubmit: _canSubmitPassword,
                          loading: _loading,
                          message: _message,
                          onClose: _closeSheet,
                          onSubmit: _changePassword,
                          children: [
                            SellerAccountTextField(
                              label: '현재 비밀번호',
                              controller: _currentPasswordController,
                              hintText: '현재 비밀번호를 입력해주세요.',
                              obscureText: true,
                              onChanged: (_) => setState(() => _message = null),
                            ),
                            const SizedBox(height: 16),
                            SellerAccountTextField(
                              label: '새 비밀번호',
                              controller: _newPasswordController,
                              hintText: '영문과 숫자 포함 8~16자리',
                              obscureText: true,
                              onChanged: (_) => setState(() => _message = null),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _newPhoneController.dispose();
    _phoneCodeController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  bool get _canSubmitPhone {
    final phoneFilled = _newPhoneController.text.trim().isNotEmpty;
    if (!_phoneCodeRequested) {
      return phoneFilled;
    }
    return phoneFilled && _phoneCodeController.text.trim().isNotEmpty;
  }

  bool get _canSubmitPassword {
    return _currentPasswordController.text.isNotEmpty &&
        _newPasswordController.text.isNotEmpty;
  }

  void _openPhoneSheet() {
    setState(() {
      _sheet = _AccountChangeSheet.phone;
      _phoneCodeRequested = false;
      _message = null;
      _newPhoneController.clear();
      _phoneCodeController.clear();
    });
  }

  void _closeSheet() {
    if (_loading) {
      return;
    }
    setState(() {
      _sheet = _AccountChangeSheet.none;
      _message = null;
    });
  }

  bool get _hasModalOverlay {
    return _sheet != _AccountChangeSheet.none;
  }

  Future<void> _requestPhoneChange() async {
    await _runChange(() async {
      await _api.requestPhoneChange(_newPhoneController.text.trim());
      if (!mounted) {
        return;
      }
      setState(() {
        _phoneCodeRequested = true;
        _message = null;
      });
    });
  }

  Future<void> _verifyPhoneChange() async {
    await _runChange(() async {
      final updated = await _api.verifyPhoneChange(
        newPhone: _newPhoneController.text.trim(),
        code: _phoneCodeController.text.trim(),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _accountInfo = Future.value(updated);
        _sheet = _AccountChangeSheet.none;
        _message = null;
      });
    });
  }

  Future<void> _changePassword() async {
    final newPassword = _newPasswordController.text;
    if (!RegExp(
      r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{8,16}$',
    ).hasMatch(newPassword)) {
      setState(() => _message = '영문과 숫자를 포함해 8~16자리로 입력해주세요.');
      return;
    }

    await _runChange(() async {
      await _api.changePassword(
        currentPassword: _currentPasswordController.text,
        newPassword: newPassword,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _sheet = _AccountChangeSheet.none;
        _message = null;
      });
    });
  }

  Future<void> _runChange(Future<void> Function() action) async {
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      await action();
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _message = error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }
}

enum _AccountChangeSheet { none, phone, password }
