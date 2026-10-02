import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/features/customer/customer_api.dart';
import 'package:sellune/features/customer/customer_components.dart';
import 'package:sellune/features/customer/reservation_detail/reservation_detail_components.dart';

void main() {
  testWidgets('expanded notice fits long body with bottom padding', (tester) async {
    final body = List.filled(20, '긴 공지 내용입니다.').join('\n');
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(
      child: CustomerContentSheet(selectedTab: 0,
        notices: [ReaderNotice(title: '공지', body: body)], expandedNoticeIndex: 0,
        channels: const [], tarotProducts: const [], selectedTarotIndex: null,
        onTabChanged: (_) {}, onNoticeTap: (_) {}, onChannelTap: (_) {}, onTarotProductTap: (_) {},
      ),
    ))));
    expect(tester.takeException(), isNull);
    final bodyFinder = find.text(body);
    expect(tester.getSize(bodyFinder).height, greaterThan(140));
    final padding = find.ancestor(of: bodyFinder, matching: find.byType(Padding)).first;
    expect(tester.widget<Padding>(padding).padding, const EdgeInsets.all(16));
  });
  for (final amount in ['', '15,000원']) {
    testWidgets('cancel message does not interpolate amount $amount', (tester) async {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: ReservationCancelCompleteSheet(
        refundAmount: amount, onConfirm: () {},
      ))));
      expect(find.text('결제 금액은 환불 처리됩니다.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
