import '../../../core/scheduling/booking_time_interval.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/quantity_button.dart';

class SellerDurationSheet extends StatefulWidget {
  const SellerDurationSheet({super.key, this.existingMinutes = const {}});
  final Set<int> existingMinutes;
  @override
  State<SellerDurationSheet> createState() => _SellerDurationSheetState();
}

class _SellerDurationSheetState extends State<SellerDurationSheet> {
  final _controller = TextEditingController(text: '15');
  int? get _minutes => int.tryParse(_controller.text);
  bool get _valid =>
      validConsultationDuration(_minutes) &&
      !widget.existingMinutes.contains(_minutes);
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _adjust(int delta) => setState(() {
    final value = (_minutes ?? 5) + delta;
    _controller.text = '${value < 5 ? 5 : value}';
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '상담 시간 추가',
              style: AppTextStyles.title16SemiBold.copyWith(
                color: AppColors.gray800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '상담 시간을 직접 입력하거나 +/- 버튼으로 5분씩 조절해 주세요.',
              style: AppTextStyles.body12Regular.copyWith(
                color: AppColors.gray700,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                QuantityButton(
                  key: const Key('duration-minus'),
                  state: (_minutes ?? 0) <= 5
                      ? QuantityButtonState.disabled
                      : QuantityButtonState.normal,
                  onTap: () => _adjust(-5),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 100,
                  child: TextField(
                    key: const Key('duration-input'),
                    controller: _controller,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                    style: AppTextStyles.title14Medium,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: AppColors.primary500,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: AppColors.primary500,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text('분', style: AppTextStyles.title14SemiBold),
                const SizedBox(width: 16),
                QuantityButton(
                  key: const Key('duration-plus'),
                  type: QuantityButtonType.add,
                  onTap: () => _adjust(5),
                ),
              ],
            ),
            if (_minutes != null && !validConsultationDuration(_minutes))
              Text(
                '5분 이상, 5분 단위로 입력해 주세요.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body12Regular.copyWith(
                  color: AppColors.red500,
                ),
              ),
            if (widget.existingMinutes.contains(_minutes))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '이미 추가한 상담 시간이에요.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body12Regular.copyWith(
                    color: AppColors.red500,
                  ),
                ),
              ),
            const SizedBox(height: 40),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: '취소',
                    type: AppButtonType.neutral,
                    size: AppButtonSize.small,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    label: '완료',
                    state: _valid
                        ? AppButtonState.normal
                        : AppButtonState.disabled,
                    onPressed: _valid
                        ? () => Navigator.of(context).pop(_minutes)
                        : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
