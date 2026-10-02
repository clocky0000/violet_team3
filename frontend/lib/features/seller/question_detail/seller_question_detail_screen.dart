import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../seller_api.dart';
import 'seller_question_detail_api.dart';
import 'seller_question_detail_components.dart';

class SellerQuestionDetailScreen extends StatefulWidget {
  const SellerQuestionDetailScreen({super.key, this.application});

  final SellerQuestionApplication? application;

  @override
  State<SellerQuestionDetailScreen> createState() =>
      _SellerQuestionDetailScreenState();
}

class _SellerQuestionDetailScreenState
    extends State<SellerQuestionDetailScreen> {
  final SellerQuestionDetailApi _api = SellerQuestionDetailApi();

  late final Future<SellerQuestionDetail> _detail = _api.fetchDetail(
    widget.application,
  );
  var _isSubmitting = false;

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
              child: FutureBuilder<SellerQuestionDetail>(
                future: _detail,
                builder: (context, snapshot) {
                  final detail = snapshot.data;
                  final hasError = snapshot.hasError;

                  return Stack(
                    children: [
                      Column(
                        children: [
                          SellerQuestionDetailHeader(
                            onBack: () => Navigator.of(context).pop(),
                          ),
                          if (hasError)
                            const Expanded(
                              child: Center(child: Text('질문제 정보를 불러오지 못했습니다.')),
                            )
                          else if (detail == null)
                            const Expanded(
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else
                            Expanded(
                              child: SingleChildScrollView(
                                child: SellerQuestionDetailContent(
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
                        child: SellerQuestionDetailBottomBar(
                          onComplete: _complete,
                        ),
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

  Future<void> _complete() async {
    final reservationId = widget.application?.reservationId;
    if (_isSubmitting || reservationId == null || reservationId <= 0) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      await _api.complete(reservationId);
      if (mounted) {
        Navigator.of(context).pop();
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
