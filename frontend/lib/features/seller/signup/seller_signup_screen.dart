import 'package:flutter/material.dart';

import '../../../core/router.dart';
import '../../../core/theme/app_colors.dart';
import 'seller_signup_api.dart';
import 'seller_signup_components.dart';

class SellerSignupScreen extends StatefulWidget {
  const SellerSignupScreen({super.key});

  @override
  State<SellerSignupScreen> createState() => _SellerSignupScreenState();
}

class _SellerSignupScreenState extends State<SellerSignupScreen> {
  final SellerSignupApi _api = SellerSignupApi();
  final ScrollController _scrollController = ScrollController();

  static const _carriers = ['SKT', 'KT', 'LG U+', '알뜰폰'];

  var _step = 1;
  String? _carrier;
  var _phoneNumber = '';
  var _privacyAgreed = false;
  var _code = '';
  var _codeHasError = false;
  var _password = '';
  var _passwordVisible = false;
  var _passwordHasError = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.baseWhite,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: double.infinity),
          child: SizedBox.expand(
            child: ColoredBox(
              color: AppColors.baseWhite,
              child: Stack(
                children: [
                  SingleChildScrollView(
                    controller: _scrollController,
                    child: Column(
                      children: [
                        SellerSignupHeader(step: _step, onBack: _handleBack),
                        _buildContent(),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: SellerSignupBottomBar(
                      label: switch (_step) {
                        1 => '인증번호 받기',
                        2 => '다음',
                        _ => '회원가입 완료',
                      },
                      enabled: _canContinue,
                      onTap: _handleNext,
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

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildContent() {
    if (_step == 1) {
      return SellerSignupPhoneContent(
        carriers: _carriers,
        selectedCarrier: _carrier,
        privacyAgreed: _privacyAgreed,
        onCarrierTap: (carrier) {
          setState(() => _carrier = carrier);
        },
        onPhoneChanged: (value) {
          setState(() => _phoneNumber = value);
        },
        onPrivacyTap: () {
          setState(() => _privacyAgreed = !_privacyAgreed);
        },
      );
    }

    if (_step == 2) {
      return SellerSignupCodeContent(
        hasError: _codeHasError,
        onCodeChanged: (value) {
          setState(() {
            _code = value;
            _codeHasError = false;
          });
        },
      );
    }

    return SellerSignupPasswordContent(
      passwordVisible: _passwordVisible,
      hasError: _passwordHasError,
      onPasswordChanged: (value) {
        setState(() {
          _password = value;
          _passwordHasError = false;
        });
      },
      onVisibilityTap: () {
        setState(() => _passwordVisible = !_passwordVisible);
      },
    );
  }

  bool get _canContinue {
    if (_step == 1) {
      return _carrier != null &&
          _phoneNumber.trim().isNotEmpty &&
          _privacyAgreed;
    }

    if (_step == 2) {
      return _code.trim().isNotEmpty;
    }

    return _password.trim().isNotEmpty;
  }

  Future<void> _handleNext() async {
    if (!_canContinue) {
      return;
    }

    if (_step == 1) {
      try {
        await _api.requestVerificationCode(
          carrier: _carrier!,
          phoneNumber: _phoneNumber,
          privacyAgreed: _privacyAgreed,
        );
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(error.toString())));
        }
        return;
      }
      if (!mounted) {
        return;
      }
      setState(() => _step = 2);
      _resetScroll();
      return;
    }

    if (_step == 2) {
      final verified = await _api.verifyCode(code: _code);
      if (!mounted) {
        return;
      }
      if (!verified) {
        setState(() => _codeHasError = true);
        return;
      }
      setState(() => _step = 3);
      _resetScroll();
      return;
    }

    bool completed;
    try {
      completed = await _api.completeSignup(password: _password);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
      return;
    }
    if (!mounted) {
      return;
    }
    if (!completed) {
      setState(() => _passwordHasError = true);
      return;
    }
    Navigator.of(context).pushReplacementNamed(AppRoutes.sellerDashboard);
  }

  void _handleBack() {
    if (_step > 1) {
      setState(() => _step -= 1);
      _resetScroll();
      return;
    }
    Navigator.of(context).pop();
  }

  void _resetScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
  }
}
