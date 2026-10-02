import '../../../core/api/api_client.dart';
import '../seller_contact_clipboard.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../applications/seller_applications_api.dart';
import '../seller_api.dart';
import 'seller_cancel_request_detail_api.dart';
import 'seller_cancel_request_detail_components.dart';

class SellerCancelRequestDetailScreen extends StatefulWidget {
  const SellerCancelRequestDetailScreen({super.key, this.request});

  final Object? request;

  @override
  State<SellerCancelRequestDetailScreen> createState() =>
      _SellerCancelRequestDetailScreenState();
}

class _SellerCancelRequestDetailScreenState
    extends State<SellerCancelRequestDetailScreen> {
  final SellerCancelRequestDetailApi _api = SellerCancelRequestDetailApi();

  late final Future<SellerCancelRequestDetail> _detail = _api.fetchDetail(
    widget.request,
  );

  SellerCancelRequestAction? _pendingAction;
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pendingAction == null
          ? AppColors.baseWhite
          : AppColors.black.withValues(alpha: 0.5),
      body: Center(
        child: SizedBox(
          width: double.infinity,
          child: SizedBox.expand(
            child: ColoredBox(
              color: AppColors.baseWhite,
              child: FutureBuilder<SellerCancelRequestDetail>(
                future: _detail,
                builder: (context, snapshot) {
                  final detail = snapshot.data;
                  final hasError = snapshot.hasError;

                  return AbsorbPointer(
                    absorbing: _submitting,
                    child: Stack(
                      children: [
                        Column(
                          children: [
                            SellerCancelRequestDetailHeader(
                              onBack: () => Navigator.of(context).pop(),
                            ),
                            if (hasError)
                              const Expanded(
                                child: Center(
                                  child: Text('취소 요청 정보를 불러오지 못했습니다.'),
                                ),
                              )
                            else if (detail == null)
                              const Expanded(
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else
                              Expanded(
                                child: SingleChildScrollView(
                                  child: SellerCancelRequestDetailContent(
                                    detail: detail,
                                    onCopyContact: () =>
                                        _copyContact(detail.contactValue),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: SellerCancelRequestDecisionBar(
                            onReject: () => setState(
                              () => _pendingAction =
                                  SellerCancelRequestAction.reject,
                            ),
                            onApprove: () => setState(
                              () => _pendingAction =
                                  SellerCancelRequestAction.approve,
                            ),
                          ),
                        ),
                        if (_pendingAction != null)
                          SellerCancelRequestWarningSheet(
                            action: _pendingAction!,
                            onClose: () =>
                                setState(() => _pendingAction = null),
                            onConfirm: _decideCancellation,
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _decideCancellation() async {
    if (_submitting || _pendingAction == null) return;
    final changeRequestId = _changeRequestId(widget.request);
    setState(() => _submitting = true);
    try {
      if (changeRequestId == null || changeRequestId <= 0) {
        throw const ApiException('취소 요청 ID가 없습니다. 목록을 새로고침해 주세요.');
      }
      await _api.decideCancellation(
        changeRequestId,
        approve: _pendingAction == SellerCancelRequestAction.approve,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() => _pendingAction = null);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _copyContact(String value) => copySellerContact(context, value);

  int? _changeRequestId(Object? request) {
    return switch (request) {
      SellerApplication(:final changeRequestId) => changeRequestId,
      SellerScheduleBooking(:final changeRequestId) => changeRequestId,
      SellerQuestionApplication(:final changeRequestId) => changeRequestId,
      _ => null,
    };
  }
}
