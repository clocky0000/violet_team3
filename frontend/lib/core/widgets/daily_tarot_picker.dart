import 'dart:async';

import 'package:flutter/material.dart';

import '../assets/app_assets.dart';
import '../api/api_client.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'daily_tarot_result.dart';

class DailyTarotPicker extends StatefulWidget {
  const DailyTarotPicker({super.key, this.api});
  final ApiClient? api;

  @override
  State<DailyTarotPicker> createState() => _DailyTarotPickerState();
}

class _DailyTarotPickerState extends State<DailyTarotPicker> {
  int? _selectedIndex;
  Timer? _revealTimer;
  bool _revealed = false;
  Map<String, dynamic>? _fortune;

  Future<void> _selectCard(int index) async {
    if (_selectedIndex != null) return;
    setState(() => _selectedIndex = index);
    try {
      final api = widget.api ?? ApiClient();
      final paymentId = await api.reservationPaymentId();
      if (paymentId == null) throw const ApiException('결제 정보를 찾을 수 없습니다.');
      final result = await api.postJson(
        '/api/payments/$paymentId/fortune',
        body: {'selectedPosition': index + 1},
      );
      if (!mounted) return;
      _fortune = result;
      _revealTimer = Timer(
        MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 350),
        () {
          if (mounted) setState(() => _revealed = true);
        },
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _selectedIndex = null);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '🔮 오늘의 타로 카드',
                style: AppTextStyles.title18SemiBold.copyWith(
                  color: AppColors.primary900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '결제 완료 혜택으로 오늘의 카드 1장을 확인해보세요.',
                style: AppTextStyles.body12Regular.copyWith(
                  color: AppColors.primary900,
                ),
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 420),
          curve: Curves.easeInOutCubic,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 420),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [
                for (final child in previous)
                  Positioned(top: 0, left: 0, right: 0, child: child),
                ?current,
              ],
            ),
            child: _revealed
                ? DailyTarotResult(
                    key: const ValueKey('daily-tarot-result'),
                    cardIndex: switch (_fortune?['cardCode']) {
                      'THE_STAR' => 1,
                      'THE_SUN' => 2,
                      _ => 0,
                    },
                    fortune: _fortune,
                  )
                : ColoredBox(
                    key: const ValueKey('daily-tarot-selection'),
                    color: AppColors.primary900,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                      child: Column(
                        children: [
                          Text(
                            _selectedIndex == null
                                ? '마음이 가는 카드 1장을 선택해주세요'
                                : '선택한 카드의 결과를 확인하고 있어요',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body12Regular.copyWith(
                              color: AppColors.baseWhite,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              for (var index = 0; index < 3; index++) ...[
                                if (index > 0) const SizedBox(width: 8),
                                Expanded(child: _buildCard(index)),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildCard(int index) {
    final selected = _selectedIndex == index;
    return Semantics(
      label: '${index + 1}번 타로 카드',
      button: true,
      selected: selected,
      child: GestureDetector(
        key: ValueKey('daily-tarot-card-$index'),
        onTap: () => _selectCard(index),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity: _selectedIndex == null || selected ? 1 : 0.6,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: AppColors.baseWhite.withValues(alpha: 0.6),
                        blurRadius: 16,
                      ),
                      const BoxShadow(
                        color: AppColors.baseWhite,
                        spreadRadius: 2,
                      ),
                    ]
                  : [],
            ),
            child: AspectRatio(
              aspectRatio: 106 / 142,
              child: Image.asset(
                AppAssets.imageTarotCardBack,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
