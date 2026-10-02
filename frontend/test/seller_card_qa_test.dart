import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/core/widgets/question_list_card.dart';
import 'package:sellune/core/widgets/number_badge.dart';
import 'package:sellune/core/widgets/application_list_card.dart';

void main() {
  for (final width in [280.0, 335.0, 390.0]) {
    testWidgets('question columns and two-digit badges fit $width', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                for (final (i, name) in ['김', '라임', '복숭아', '아주긴닉네임입니다'].indexed)
                  QuestionListCard(
                    number: i + 1,
                    name: name,
                    questionCount: 12,
                    width: width,
                    state: i == 3
                        ? QuestionListCardState.cancel
                        : QuestionListCardState.normal,
                  ),
              ],
            ),
          ),
        ),
      );
      final positions = tester.getTopLeft(find.text('질문 12개').first).dx;
      for (final count in find.text('질문 12개').evaluate()) {
        expect(tester.getTopLeft(find.byWidget(count.widget)).dx, positions);
        final paragraph = count.renderObject! as RenderParagraph;
        expect(paragraph.didExceedMaxLines, isFalse);
      }
      for (var i = 1; i <= 4; i++) {
        final number = find.text('0$i');
        final paragraph = tester.renderObject<RenderParagraph>(number);
        expect(paragraph.didExceedMaxLines, isFalse);
        expect(
          tester.getCenter(number),
          tester.getCenter(find.byType(NumberBadge).at(i - 1)),
        );
      }
      expect(
        tester
            .renderObject<RenderParagraph>(find.text('아주긴닉네임입니다'))
            .didExceedMaxLines,
        isTrue,
      );
      expect(tester.takeException(), isNull);
    });
  }
  for (final time in ['10:00:00', '10:00:59.123', '10:00']) {
    testWidgets('application card displays minutes for $time', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ApplicationListCard.time(
              date: '9월 15일',
              time: time,
              durationMinutes: 30,
              method: '전화',
            ),
          ),
        ),
      );
      expect(find.text('9월 15일 10:00 · 30분 · 전화'), findsOneWidget);
    });
  }
}
