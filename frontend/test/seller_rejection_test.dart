import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/features/seller/application_detail/seller_application_detail_components.dart';

void main() {
  testWidgets(
    'reason required, other requires nonblank message, selection can change',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      String? reason;
      String? message;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SellerApplicationRejectionSheet(
              onClose: () {},
              onConfirm: (r, m) {
                reason = r;
                message = m;
              },
            ),
          ),
        ),
      );
      TextButton confirm() =>
          tester.widget(find.byKey(const Key('rejection-confirm')));
      expect(confirm().onPressed, isNull);
      Future<void> select(int i) async {
        final sheetBefore = tester.getRect(
          find.byKey(const Key('rejection-sheet-surface')),
        );
        final buttonBefore = tester.getRect(
          find.byKey(const Key('rejection-confirm')),
        );
        await tester.tap(find.byKey(const Key('rejection-reason-select')));
        await tester.pump();
        expect(
          tester.getRect(find.byKey(const Key('rejection-sheet-surface'))),
          sheetBefore,
        );
        expect(
          tester.getRect(find.byKey(const Key('rejection-confirm'))),
          buttonBefore,
        );
        await tester.ensureVisible(find.byKey(ValueKey('rejection-reason-$i')));
        await tester.tap(find.byKey(ValueKey('rejection-reason-$i')));
        await tester.pump();
      }

      await select(0);
      expect(confirm().onPressed, isNotNull);
      await select(2);
      expect(confirm().onPressed, isNull);
      await tester.enterText(find.byKey(const Key('rejection-message')), '   ');
      await tester.pump();
      expect(confirm().onPressed, isNull);
      await tester.enterText(
        find.byKey(const Key('rejection-message')),
        '  다른 일정으로 부탁드립니다.  ',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('rejection-confirm')));
      await tester.pump();
      expect(reason, '기타 (전달 메시지 입력 필수)');
      expect(message, '다른 일정으로 부탁드립니다.');
      expect(confirm().onPressed, isNotNull);
      expect(tester.takeException(), isNull);
    },
  );
}
