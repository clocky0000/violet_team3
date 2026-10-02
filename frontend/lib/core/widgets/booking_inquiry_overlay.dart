import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';
import '../../features/customer/customer_api.dart';
import '../theme/app_text_styles.dart';

/// Representative inquiry channels from the public seller page.
class BookingInquiryOverlay extends StatefulWidget {
  const BookingInquiryOverlay({super.key, required this.bottom, this.api});
  final CustomerApi? api;

  final double bottom;

  @override
  State<BookingInquiryOverlay> createState() => _BookingInquiryOverlayState();
}

class _BookingInquiryOverlayState extends State<BookingInquiryOverlay> {
  bool _isOpen = false;
  late final _api = widget.api ?? CustomerApi();
  late final Future<List<ReaderChannel>> _channels = _api.fetchChannels();

  void _close() => setState(() => _isOpen = false);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ReaderChannel>>(
      future: _channels,
      builder: (context, snapshot) {
        final channels = (snapshot.data ?? <ReaderChannel>[])
            .where((c) => c.representative)
            .take(2)
            .toList();
        if (channels.isEmpty) return const SizedBox.shrink();
        return PopScope(
          canPop: !_isOpen,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && _isOpen) _close();
          },
          child: Stack(
            children: [
              if (_isOpen)
                Positioned.fill(
                  child: ModalBarrier(
                    color: Colors.black.withValues(alpha: 0.24),
                    dismissible: true,
                    onDismiss: _close,
                    semanticsLabel: '문의 채널 닫기',
                  ),
                ),
              Positioned(
                right: 20,
                bottom: widget.bottom,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_isOpen) ...[
                      for (final channel in channels) ...[
                        GestureDetector(
                          onTap: () async {
                            try {
                              await _api.openChannel(channel);
                            } catch (error) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(error.toString())),
                                );
                              }
                            }
                          },
                          child: _channel(channel.label),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                    Semantics(
                      button: true,
                      label: _isOpen ? '문의하기 닫기' : '문의하기',
                      child: GestureDetector(
                        key: const Key('booking-inquiry-toggle'),
                        onTap: () => setState(() => _isOpen = !_isOpen),
                        child: Container(
                          height: 44,
                          width: _isOpen ? 44 : null,
                          padding: EdgeInsets.symmetric(
                            horizontal: _isOpen ? 0 : 16,
                          ),
                          decoration: _decoration(
                            _isOpen
                                ? AppColors.primary500
                                : AppColors.baseWhite,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SvgPicture.asset(
                                _isOpen
                                    ? 'assets/icons/booking_inquiry_close.svg'
                                    : 'assets/icons/booking_inquiry.svg',
                                width: _isOpen ? 24 : 16,
                                height: _isOpen ? 24 : 16,
                              ),
                              if (!_isOpen) ...[
                                const SizedBox(width: 4),
                                Text(
                                  '문의하기',
                                  style: AppTextStyles.body12Medium.copyWith(
                                    color: AppColors.primary500,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _channel(String label) => Container(
    constraints: const BoxConstraints(minHeight: 44),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    alignment: Alignment.center,
    decoration: _decoration(AppColors.baseWhite),
    child: Text(
      label,
      style: AppTextStyles.body12Medium.copyWith(color: AppColors.primary900),
    ),
  );

  BoxDecoration _decoration(Color color) => BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(50),
    border: Border.all(color: AppColors.primary500.withValues(alpha: 0.16)),
    boxShadow: [
      BoxShadow(
        color: AppColors.primary500.withValues(alpha: 0.16),
        blurRadius: 4,
      ),
    ],
  );
}
