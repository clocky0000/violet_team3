import 'package:flutter/material.dart';

import '../../../core/router.dart';
import '../../../core/theme/app_colors.dart';
import 'seller_login_api.dart';
import 'seller_login_components.dart';

class SellerLoginScreen extends StatefulWidget {
  const SellerLoginScreen({super.key});

  @override
  State<SellerLoginScreen> createState() => _SellerLoginScreenState();
}

class _SellerLoginScreenState extends State<SellerLoginScreen> {
  final SellerLoginApi _api = SellerLoginApi();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  var _autoLogin = true;
  var _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.baseWhite,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: double.infinity),
          child: ColoredBox(
            color: AppColors.baseWhite,
            child: SellerLoginContent(
              autoLogin: _autoLogin,
              phoneController: _phoneController,
              passwordController: _passwordController,
              onAutoLoginTap: () {
                setState(() => _autoLogin = !_autoLogin);
              },
              onLoginTap: _handleLogin,
              onFindPasswordTap: () {},
              onSignUpTap: () {
                Navigator.of(context).pushNamed(AppRoutes.sellerSignup);
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogin() async {
    if (_isSubmitting) {
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      final success = await _api.login(
        phoneNumber: _phoneController.text.trim(),
        password: _passwordController.text,
        autoLogin: _autoLogin,
      );
      if (!mounted || !success) {
        return;
      }
      Navigator.of(context).pushReplacementNamed(AppRoutes.sellerDashboard);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
