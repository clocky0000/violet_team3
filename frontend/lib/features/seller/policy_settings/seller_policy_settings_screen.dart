import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/reservation_input.dart';
import 'seller_policy_settings_api.dart';
import 'seller_policy_settings_components.dart';

class SellerPolicySettingsScreen extends StatefulWidget {
  const SellerPolicySettingsScreen({super.key});

  @override
  State<SellerPolicySettingsScreen> createState() =>
      _SellerPolicySettingsScreenState();
}

class _SellerPolicySettingsScreenState
    extends State<SellerPolicySettingsScreen> {
  final SellerPolicySettingsApi _api = SellerPolicySettingsApi();
  final TextEditingController _noticeController = TextEditingController();
  final TextEditingController _policyController = TextEditingController();

  late final Future<SellerReservationPolicySettings> _initialSettings = _api
      .fetchSettings();

  bool _loaded = false;

  bool get _canSave {
    return _noticeController.text.trim().isNotEmpty &&
        _policyController.text.trim().isNotEmpty;
  }

  ReservationInputState get _noticeState {
    return _noticeController.text.trim().isEmpty
        ? ReservationInputState.empty
        : ReservationInputState.filled;
  }

  ReservationInputState get _policyState {
    return _policyController.text.trim().isEmpty
        ? ReservationInputState.empty
        : ReservationInputState.filled;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.baseWhite,
      body: FutureBuilder<SellerReservationPolicySettings>(
        future: _initialSettings,
        builder: (context, snapshot) {
          if (snapshot.hasData && !_loaded) {
            final settings = snapshot.data!;
            _noticeController.text = settings.reservationNotice;
            _policyController.text = settings.cancelRefundPolicy;
            _loaded = true;
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: double.infinity),
              child: SizedBox.expand(
                child: ColoredBox(
                  color: AppColors.baseWhite,
                  child: SellerPolicySettingsContent(
                    noticeController: _noticeController,
                    policyController: _policyController,
                    canSave: _canSave,
                    noticeState: _noticeState,
                    policyState: _policyState,
                    onBack: () => Navigator.of(context).pop(),
                    onChanged: (_) => setState(() {}),
                    onSave: _save,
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
    _noticeController.dispose();
    _policyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    try {
      await _api.saveSettings(
        SellerReservationPolicySettings(
          reservationNotice: _noticeController.text.trim(),
          cancelRefundPolicy: _policyController.text.trim(),
        ),
      );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }
}
