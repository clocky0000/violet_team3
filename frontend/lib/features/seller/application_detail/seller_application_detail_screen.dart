import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../applications/seller_applications_api.dart';
import 'seller_application_detail_api.dart';
import 'seller_application_detail_components.dart';

class SellerApplicationDetailScreen extends StatefulWidget {
  const SellerApplicationDetailScreen({super.key, this.application});

  final SellerApplication? application;

  @override
  State<SellerApplicationDetailScreen> createState() =>
      _SellerApplicationDetailScreenState();
}

class _SellerApplicationDetailScreenState
    extends State<SellerApplicationDetailScreen> {
  final SellerApplicationDetailApi _api = SellerApplicationDetailApi();

  late final Future<SellerApplicationDetail> _detail = _api.fetchDetail(
    widget.application,
  );
  var _isSubmitting = false;
  SellerApplicationDecisionAction? _pendingAction;
  var _approvalCompleted = false;
  var _rejectionCompleted = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.baseWhite,
      body: Center(
        child: SizedBox(
          width: double.infinity,
          child: SizedBox.expand(
            child: ColoredBox(
              color: AppColors.baseWhite,
              child: FutureBuilder<SellerApplicationDetail>(
                future: _detail,
                builder: (context, snapshot) {
                  final detail = snapshot.data;
                  final hasError = snapshot.hasError;

                  return Stack(
                    children: [
                      Column(
                        children: [
                          SellerApplicationDetailHeader(
                            onBack: () => Navigator.of(context).pop(),
                          ),
                          if (hasError)
                            const Expanded(
                              child: Center(
                                child: Text('예약 신청 정보를 불러오지 못했습니다.'),
                              ),
                            )
                          else if (detail == null)
                            const Expanded(
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else
                            Expanded(
                              child: SingleChildScrollView(
                                child: SellerApplicationDetailContent(
                                  detail: detail,
                                ),
                              ),
                            ),
                        ],
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: SellerApplicationDecisionBar(
                          onReject: () => setState(
                            () => _pendingAction =
                                SellerApplicationDecisionAction.reject,
                          ),
                          onApprove: () => setState(
                            () => _pendingAction =
                                SellerApplicationDecisionAction.approve,
                          ),
                        ),
                      ),
                      if (_pendingAction ==
                          SellerApplicationDecisionAction.approve)
                        SellerApplicationWarningSheet(
                          action: _pendingAction!,
                          onClose: () => setState(() => _pendingAction = null),
                          onConfirm: _decide,
                        ),
                      if (_pendingAction ==
                          SellerApplicationDecisionAction.reject)
                        SellerApplicationRejectionSheet(
                          onClose: () => setState(() => _pendingAction = null),
                          onConfirm: (reason, message) => _decide(
                            reasonCode: reason.startsWith('해당')
                                ? 'TIME_UNAVAILABLE'
                                : reason.startsWith('상담')
                                ? 'CANNOT_PROCEED'
                                : 'OTHER',
                            message: message,
                          ),
                        ),
                      if (_rejectionCompleted)
                        SellerApplicationApprovalCompleteSheet(
                          rejected: true,
                          onConfirm: () => Navigator.of(context).pop(),
                        ),
                      if (_approvalCompleted)
                        SellerApplicationApprovalCompleteSheet(
                          onConfirm: () => Navigator.of(context).pop(),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _decide({
    String reasonCode = 'OTHER',
    String message = '',
  }) async {
    final reservationId = widget.application?.reservationId;
    if (_isSubmitting) return;
    if (reservationId == null || reservationId <= 0) {
      Navigator.of(context).pop();
      return;
    }
    final approved = _pendingAction == SellerApplicationDecisionAction.approve;
    setState(() => _isSubmitting = true);
    try {
      if (approved) {
        await _api.approve(reservationId);
      } else {
        await _api.reject(
          reservationId,
          reasonCode: reasonCode,
          message: message,
        );
      }
      if (mounted && approved) {
        setState(() {
          _pendingAction = null;
          _approvalCompleted = true;
        });
      } else if (mounted) {
        setState(() {
          _pendingAction = null;
          _rejectionCompleted = true;
        });
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}
