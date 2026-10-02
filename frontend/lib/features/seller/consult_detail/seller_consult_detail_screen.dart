import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../seller_api.dart';
import 'seller_consult_detail_api.dart';
import 'seller_consult_detail_components.dart';

class SellerConsultDetailScreen extends StatefulWidget {
  const SellerConsultDetailScreen({super.key, this.booking});

  final SellerScheduleBooking? booking;

  @override
  State<SellerConsultDetailScreen> createState() =>
      _SellerConsultDetailScreenState();
}

class _SellerConsultDetailScreenState extends State<SellerConsultDetailScreen> {
  final SellerConsultDetailApi _api = SellerConsultDetailApi();

  late final Future<SellerConsultDetail> _detail = _api.fetchDetail(
    widget.booking,
  );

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
              child: FutureBuilder<SellerConsultDetail>(
                future: _detail,
                builder: (context, snapshot) {
                  final detail = snapshot.data;
                  final hasError = snapshot.hasError;

                  return Column(
                    children: [
                      SellerConsultDetailHeader(
                        onBack: () => Navigator.of(context).pop(),
                      ),
                      if (hasError)
                        const Expanded(
                          child: Center(child: Text('상담 정보를 불러오지 못했습니다.')),
                        )
                      else if (detail == null)
                        const Expanded(
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else
                        Expanded(
                          child: SingleChildScrollView(
                            child: SellerConsultDetailContent(detail: detail),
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
}
