import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_text_styles.dart';

class TimeSelectList extends StatefulWidget {
  const TimeSelectList({
    super.key,
    this.times = const ['20:00', '21:00', '22:00', '23:00', '24:00'],
    this.selectedIndex = 0,
    this.width = 163.5,
    this.height = 245,
    this.onChanged,
  });

  final List<String> times;
  final int selectedIndex;
  final double width;
  final double height;
  final ValueChanged<int>? onChanged;

  @override
  State<TimeSelectList> createState() => _TimeSelectListState();
}

class _TimeSelectListState extends State<TimeSelectList> {
  late final ScrollController _controller = ScrollController(
    keepScrollOffset: false,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final safeTimes = widget.times.isEmpty
        ? const ['20:00', '21:00', '22:00', '23:00', '24:00']
        : widget.times;
    const itemHeight = 48.0;
    final safeSelectedIndex = widget.selectedIndex.clamp(
      0,
      safeTimes.length - 1,
    );

    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: AppColors.baseWhite,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.coolGray200),
        boxShadow: const [AppShadows.floating],
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView(
        controller: _controller,
        primary: false,
        padding: EdgeInsets.zero,
        children: [
          for (var index = 0; index < safeTimes.length; index++)
            _TimeSelectListItem(
              label: safeTimes[index],
              selected: index == safeSelectedIndex,
              height: itemHeight,
              onTap: () => widget.onChanged?.call(index),
            ),
        ],
      ),
    );
  }
}

class _TimeSelectListItem extends StatelessWidget {
  const _TimeSelectListItem({
    required this.label,
    required this.selected,
    required this.height,
    this.onTap,
  });

  final String label;
  final bool selected;
  final double height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = SizedBox(
      height: height,
      child: Center(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.body12Medium.copyWith(
            color: selected ? AppColors.primary500 : AppColors.gray800,
          ),
        ),
      ),
    );

    final decorated = ColoredBox(
      color: selected ? AppColors.primary50 : AppColors.baseWhite,
      child: content,
    );

    if (onTap == null) {
      return decorated;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: decorated,
    );
  }
}
