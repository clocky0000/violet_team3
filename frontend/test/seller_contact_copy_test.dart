import 'package:sellune/features/seller/consult_detail/seller_consult_detail_api.dart';
import 'package:sellune/features/seller/consult_detail/seller_consult_detail_components.dart';
import 'package:sellune/features/seller/question_detail/seller_question_detail_api.dart';
import 'package:sellune/features/seller/question_detail/seller_question_detail_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/features/seller/application_detail/seller_application_detail_api.dart';
import 'package:sellune/features/seller/application_detail/seller_application_detail_components.dart';

void main() {
  for (final value in [
    'hj',
    'https://open.kakao.com/o/long-contact-link-123456789',
    '010-2222-4444',
  ]) {
    testWidgets('application detail copies the complete contact: $value', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SellerApplicationDetailContent(
                detail: SellerApplicationDetail(
                  customerName: '테스트',
                  receivedAt: '',
                  schedule: '',
                  kind: '질문제',
                  contactTitle: '답변 받을 카카오톡',
                  contactValue: value,
                  topicAnswer: '',
                  situationAnswer: '',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.ensureVisible(find.text('복사'));
      await tester.tap(find.text('복사'));
      await tester.pumpAndSettle();
      expect(copied, value);
      expect(find.text('상담 연락처가 복사되었습니다.'), findsOneWidget);
    });
  }
  for (final question in [false, true]) {
    testWidgets(
      'consultation detail copies full contact (question=$question)',
      (tester) async {
        const value = 'https://open.kakao.com/o/long-contact-link-123456789';
        String? copied;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') {
              copied = (call.arguments as Map)['text'] as String;
            }
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: question
                    ? const SellerQuestionDetailContent(
                        detail: SellerQuestionDetail(
                          customerName: '테스트',
                          receivedAt: '',
                          schedule: '',
                          questionCount: 1,
                          contactValue: value,
                          topicAnswer: '',
                          situationAnswer: '',
                          questions: ['질문'],
                        ),
                      )
                    : const SellerConsultDetailContent(
                        detail: SellerConsultDetail(
                          customerName: '테스트',
                          receivedAt: '',
                          schedule: '',
                          durationMinutes: 30,
                          method: '카톡',
                          contactTitle: '상담 연락처',
                          contactValue: value,
                          topicAnswer: '',
                          situationAnswer: '',
                        ),
                      ),
              ),
            ),
          ),
        );
        await tester.ensureVisible(find.text('복사'));
        await tester.tap(find.text('복사'));
        await tester.pumpAndSettle();
        expect(copied, value);
        expect(find.text('상담 연락처가 복사되었습니다.'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('clipboard failure does not report success', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          throw PlatformException(code: 'denied');
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SellerApplicationDetailContent(
              detail: SellerApplicationDetail(
                customerName: '테스트',
                receivedAt: '',
                schedule: '',
                kind: '질문제',
                contactTitle: '답변 받을 카카오톡',
                contactValue: 'hj',
                topicAnswer: '',
                situationAnswer: '',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.ensureVisible(find.text('복사'));
    await tester.tap(find.text('복사'));
    await tester.pumpAndSettle();
    expect(find.text('상담 연락처가 복사되었습니다.'), findsNothing);
    expect(find.text('복사하지 못했습니다. 다시 시도해주세요.'), findsOneWidget);
  });
}
