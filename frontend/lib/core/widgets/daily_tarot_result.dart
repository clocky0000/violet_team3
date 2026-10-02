import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class DailyTarotResult extends StatelessWidget {
  const DailyTarotResult({super.key, required this.cardIndex, this.fortune});
  final Map<String, dynamic>? fortune;

  final int cardIndex;

  static const _cards = [
    (
      title: '운명의 수레바퀴 · WHEEL OF FORTUNE',
      image: 'assets/images/tarot_wheel_of_fortune.png',
      message: '예상하지 못한 좋은 변화가 찾아올 수 있어요.\n새로운 기회가 보인다면 흐름을 믿고 가볍게 잡아보세요.',
      keywords: '기회 · 변화 · 행운',
    ),
    (
      title: '별 · THE STAR',
      image: 'assets/images/tarot_the_star.png',
      message: '천천히 좋은 흐름이 열리고 있어요.\n지금 품고 있는 기대와 가능성을 믿고 한 걸음 더 나아가보세요.',
      keywords: '희망 · 회복 · 영감',
    ),
    (
      title: '태양 · THE SUN',
      image: 'assets/images/tarot_the_sun.png',
      message: '밝은 에너지가 따르는 날이에요.\n자신감을 갖고 움직이면 좋은 결과와 소식이 찾아올 수 있어요.',
      keywords: '성공 · 활력 · 기쁨',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final card = _cards[cardIndex];
    return ColoredBox(
      color: AppColors.primary100,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SvgPicture.asset(
              'assets/images/tarot_result_line_top.svg',
              height: 0.5,
              width: double.infinity,
              fit: BoxFit.fill,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  _star(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      fortune == null
                          ? card.title
                          : '${fortune!['cardNameKo']} · ${fortune!['cardNameEn']}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Diphylleia',
                        fontSize: 16,
                        height: 1.6,
                        color: AppColors.primary500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _star(),
                ],
              ),
            ),
            SvgPicture.asset(
              'assets/images/tarot_result_line_bottom.svg',
              height: 0.5,
              width: double.infinity,
              fit: BoxFit.fill,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 224,
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: 335,
                  height: 224,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      for (final left in [true, false])
                        Positioned(
                          left: left ? 30 : null,
                          right: left ? null : 30,
                          top: 56,
                          child: Transform.rotate(
                            angle: (left ? -1 : 1) * math.pi / 12,
                            child: Image.asset(
                              AppAssets.imageTarotCardBack,
                              width: 116,
                              height: 155,
                              excludeFromSemantics: true,
                            ),
                          ),
                        ),
                      Image.asset(
                        card.image,
                        width: 168,
                        height: 224,
                        fit: BoxFit.contain,
                        semanticLabel: fortune == null
                            ? card.title
                            : '${fortune!['cardNameKo']} · ${fortune!['cardNameEn']}',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              decoration: BoxDecoration(
                color: AppColors.baseWhite,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _label('오늘의 메세지'),
                  const SizedBox(height: 4),
                  _body(fortune?['message'] as String? ?? card.message),
                  const SizedBox(height: 20),
                  _label('키워드'),
                  const SizedBox(height: 4),
                  _body(
                    (fortune?['keywords'] as List?)?.join(' · ') ??
                        card.keywords,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _star() => SvgPicture.asset(
    'assets/images/tarot_result_star.svg',
    width: 5,
    height: 5,
  );
  Widget _label(String text) => Text(
    text,
    style: AppTextStyles.body12SemiBold.copyWith(color: AppColors.primary500),
  );
  Widget _body(String text) => Text(
    text,
    style: AppTextStyles.body12Regular.copyWith(color: AppColors.gray900),
  );
}
