import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class BookingPreQuestion {
  const BookingPreQuestion({
    required this.id,
    required this.no,
    required this.text,
    required this.required,
  });
  final int id;
  final int no;
  final String text;
  final bool required;
  static List<BookingPreQuestion> fromProduct(Map<String, dynamic> product) {
    final raw = product['questions'];
    if (raw is! List) return [];
    final questions = raw.whereType<Map<String, dynamic>>().toList()
      ..sort(
        (a, b) => ((a['displayOrder'] as num?)?.toInt() ?? 0).compareTo(
          (b['displayOrder'] as num?)?.toInt() ?? 0,
        ),
      );
    return [
      for (var i = 0; i < questions.length; i++)
        BookingPreQuestion(
          id: (questions[i]['id'] as num).toInt(),
          no: i + 1,
          text: questions[i]['text']?.toString() ?? '',
          required: questions[i]['required'] == true,
        ),
    ];
  }
}

bool preQuestionsValid(
  List<BookingPreQuestion> questions,
  Map<int, String> answers,
) => questions.every(
  (q) => !q.required || (answers[q.id]?.trim().isNotEmpty ?? false),
);

List<Map<String, dynamic>> preQuestionPayload(
  List<BookingPreQuestion> questions,
  Map<int, String> answers,
) => [
  for (final q in questions)
    if (answers[q.id]?.trim().isNotEmpty ?? false)
      {'no': q.no, 'questionId': q.id, 'answer': answers[q.id]!.trim()},
];

class BookingPreQuestionFields extends StatelessWidget {
  const BookingPreQuestionFields({
    super.key,
    required this.questions,
    required this.answers,
    required this.onChanged,
    required this.showErrors,
  });
  final List<BookingPreQuestion> questions;
  final Map<int, String> answers;
  final void Function(int, String) onChanged;
  final bool showErrors;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < questions.length; i++) ...[
        if (i > 0) const SizedBox(height: 20),
        Text(
          '${questions[i].text}${questions[i].required ? ' (필수)' : ' (선택)'}',
          style: AppTextStyles.title14SemiBold,
        ),
        const SizedBox(height: 10),
        TextFormField(
          key: ValueKey('pre-question-${questions[i].id}'),
          initialValue: answers[questions[i].id] ?? '',
          onChanged: (value) => onChanged(questions[i].id, value),
          minLines: 3,
          maxLines: 5,
          maxLength: 2000,
          style: AppTextStyles.body12Regular,
          decoration: InputDecoration(
            hintText: '답변을 입력해주세요.',
            contentPadding: const EdgeInsets.all(16),
            counterText: '',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.gray200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.gray200),
            ),
            errorText:
                showErrors &&
                    questions[i].required &&
                    (answers[questions[i].id]?.trim().isEmpty ?? true)
                ? '필수 사전 질문에 답변해주세요.'
                : null,
          ),
        ),
      ],
    ],
  );
}
