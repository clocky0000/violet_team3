import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/core/api/api_utils.dart';
import 'package:sellune/core/widgets/dropdown_filter.dart';
import 'package:sellune/features/seller/seller_api.dart';
import 'package:sellune/features/seller/seller_components.dart';

void main() {
  for (final view in SellerScheduleViewType.values) {
    testWidgets(
      'confirmed questions remain visible in $view, including fifth and sixth',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: SellerQuestionListSection(
                  questions: [
                    for (var i = 1; i <= 6; i++)
                      SellerQuestionApplication(
                        number: i,
                        customerName: '확정$i',
                        questionCount: 1,
                        status: normalizeSellerStatus('예약확정'),
                      ),
                    const SellerQuestionApplication(
                      number: 7,
                      customerName: '완료건',
                      questionCount: 1,
                      status: 'complete',
                    ),
                    const SellerQuestionApplication(
                      number: 8,
                      customerName: '취소건',
                      questionCount: 1,
                      status: 'cancelRequested',
                    ),
                  ],
                  viewType: view,
                  filterStatus: DropdownFilterStatus.waiting,
                  dropdownOpen: false,
                  onFilterTap: () {},
                  onFilterChanged: (_) {},
                  onQuestionTap: (_) {},
                ),
              ),
            ),
          ),
        );
        for (var i = 1; i <= 6; i++) {
          expect(find.text('확정$i'), findsOneWidget);
        }
        expect(find.text('완료건'), findsNothing);
        expect(find.text('취소건'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
