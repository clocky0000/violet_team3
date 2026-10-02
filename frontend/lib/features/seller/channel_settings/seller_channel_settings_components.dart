import '../../../core/widgets/app_checkbox.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/dropdown_select.dart';
import '../../../core/widgets/dropdown_select_list.dart';
import '../../../core/widgets/nav_bar_top.dart';
import '../../../core/widgets/reservation_input.dart';
import '../seller_components.dart';
import 'seller_channel_settings_api.dart';

class SellerChannelSettingsContent extends StatelessWidget {
  const SellerChannelSettingsContent({
    super.key,
    required this.channels,
    required this.sheetOpen,
    required this.dropdownOpen,
    required this.selectedType,
    required this.displayNameController,
    required this.urlController,
    this.representative = false,
    this.representativeEnabled = true,
    this.onRepresentativeTap,
    required this.canSubmit,
    required this.editing,
    required this.deleteTarget,
    required this.onBack,
    required this.onAddTap,
    required this.onCancelSheet,
    required this.onSubmitSheet,
    required this.onDropdownTap,
    required this.onTypeChanged,
    required this.onInputChanged,
    required this.onEditTap,
    required this.onDeleteTap,
    required this.onCancelDelete,
    required this.onConfirmDelete,
  });

  final List<SellerChannel> channels;
  final bool sheetOpen;
  final bool dropdownOpen;
  final SellerChannelType? selectedType;
  final TextEditingController displayNameController;
  final TextEditingController urlController;
  final bool representative;
  final bool representativeEnabled;
  final VoidCallback? onRepresentativeTap;
  final bool canSubmit;
  final bool editing;
  final SellerChannel? deleteTarget;
  final VoidCallback onBack;
  final VoidCallback onAddTap;
  final VoidCallback onCancelSheet;
  final VoidCallback onSubmitSheet;
  final VoidCallback onDropdownTap;
  final ValueChanged<SellerChannelType> onTypeChanged;
  final ValueChanged<String> onInputChanged;
  final ValueChanged<int> onEditTap;
  final ValueChanged<int> onDeleteTap;
  final VoidCallback onCancelDelete;
  final VoidCallback onConfirmDelete;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 120),
          child: Column(
            children: [
              const SellerMockStatusBar(),
              NavBarTop(title: '외부 채널 연결', onBack: onBack),
              const SizedBox(height: 28),
              SizedBox(
                width: MediaQuery.sizeOf(context).width - 40,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SellerChannelIntro(),
                    const SizedBox(height: 20),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.gray50,
                    ),
                    const SizedBox(height: 20),
                    SellerChannelListHeader(count: channels.length),
                    const SizedBox(height: 10),
                    if (channels.isEmpty)
                      const SellerEmptyChannelCard()
                    else
                      SellerRegisteredChannelList(
                        channels: channels,
                        onEditTap: onEditTap,
                        onDeleteTap: onDeleteTap,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 42,
          child: AppButton(
            width: MediaQuery.sizeOf(context).width - 40,
            label: '채널 등록하기',
            icon: true,
            iconSize: 14,
            onPressed: onAddTap,
          ),
        ),
        if (sheetOpen) ...[
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onCancelSheet,
              child: ColoredBox(color: AppColors.black.withValues(alpha: 0.5)),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SellerChannelBottomSheet(
              dropdownOpen: dropdownOpen,
              selectedType: selectedType,
              displayNameController: displayNameController,
              urlController: urlController,
              representative: representative,
              representativeEnabled: representativeEnabled,
              onRepresentativeTap: onRepresentativeTap,
              canSubmit: canSubmit,
              editing: editing,
              onDropdownTap: onDropdownTap,
              onTypeChanged: onTypeChanged,
              onInputChanged: onInputChanged,
              onCancel: onCancelSheet,
              onSubmit: onSubmitSheet,
            ),
          ),
        ],
        if (deleteTarget != null) ...[
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onCancelDelete,
              child: ColoredBox(color: AppColors.black.withValues(alpha: 0.5)),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SellerChannelDeleteSheet(
              channel: deleteTarget!,
              onCancel: onCancelDelete,
              onDelete: onConfirmDelete,
            ),
          ),
        ],
      ],
    );
  }
}

class SellerChannelIntro extends StatelessWidget {
  const SellerChannelIntro({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '채널 등록',
          style: AppTextStyles.title16SemiBold.copyWith(
            color: AppColors.gray800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '고객 페이지에 보여줄 SNS와 운영 채널을 연결해주세요.\n최대 5개까지 등록할 수 있어요.',
          style: AppTextStyles.body12Regular.copyWith(color: AppColors.gray500),
        ),
      ],
    );
  }
}

class SellerChannelListHeader extends StatelessWidget {
  const SellerChannelListHeader({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '등록된 채널',
          style: AppTextStyles.title14SemiBold.copyWith(
            color: AppColors.gray800,
          ),
        ),
        const Spacer(),
        Text(
          '$count/5',
          style: AppTextStyles.title14Medium.copyWith(
            color: AppColors.primary500,
          ),
        ),
      ],
    );
  }
}

class SellerEmptyChannelCard extends StatelessWidget {
  const SellerEmptyChannelCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width - 40,
      height: 70,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.coolGray50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppIcon(
            name: AppIconName.addLink,
            size: 16,
            color: AppColors.gray600,
          ),
          const SizedBox(width: 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '아직 등록된 채널이 없어요.',
                style: AppTextStyles.body12SemiBold.copyWith(
                  color: AppColors.gray800,
                ),
              ),
              Text(
                '고객이 바로 방문할 채널을 추가해보세요.',
                style: AppTextStyles.body12Regular.copyWith(
                  color: AppColors.gray500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SellerRegisteredChannelList extends StatelessWidget {
  const SellerRegisteredChannelList({
    super.key,
    required this.channels,
    required this.onEditTap,
    required this.onDeleteTap,
  });

  final List<SellerChannel> channels;
  final ValueChanged<int> onEditTap;
  final ValueChanged<int> onDeleteTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < channels.length; index++) ...[
          SellerChannelCard(
            channel: channels[index],
            onEditTap: () => onEditTap(index),
            onDeleteTap: () => onDeleteTap(index),
          ),
          if (index != channels.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class SellerChannelCard extends StatelessWidget {
  const SellerChannelCard({
    super.key,
    required this.channel,
    required this.onEditTap,
    required this.onDeleteTap,
  });

  final SellerChannel channel;
  final VoidCallback onEditTap;
  final VoidCallback onDeleteTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width - 40,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.coolGray50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          _ChannelIcon(path: channel.type.assetPath),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              channel.listLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body12Regular.copyWith(
                color: AppColors.gray800,
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (channel.isRepresentative) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary500,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '대표',
                style: AppTextStyles.caption10Regular.copyWith(
                  color: AppColors.baseWhite,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          SellerChannelSmallButton(
            label: '삭제',
            neutral: true,
            onTap: onDeleteTap,
          ),
          const SizedBox(width: 8),
          SellerChannelSmallButton(label: '수정', onTap: onEditTap),
        ],
      ),
    );
  }
}

class SellerChannelDeleteSheet extends StatelessWidget {
  const SellerChannelDeleteSheet({
    super.key,
    required this.channel,
    required this.onCancel,
    required this.onDelete,
  });

  final SellerChannel channel;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 48),
      decoration: const BoxDecoration(
        color: AppColors.baseWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppIcon(name: AppIconName.attention, size: 60),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${channel.type.label} 채널 등록을',
                  style: AppTextStyles.title18SemiBold.copyWith(
                    color: AppColors.primary900,
                  ),
                ),
                const TextSpan(text: ' 삭제할까요?'),
              ],
            ),
            textAlign: TextAlign.center,
            style: AppTextStyles.title18SemiBold.copyWith(
              color: AppColors.gray900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '삭제한 항목은 복구할 수 없습니다.',
            style: AppTextStyles.body12Regular.copyWith(
              color: AppColors.gray600,
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              AppButton(
                width: (MediaQuery.sizeOf(context).width - 48) / 2,
                label: '취소',
                type: AppButtonType.neutral,
                size: AppButtonSize.small,
                onPressed: onCancel,
              ),
              const SizedBox(width: 8),
              SellerChannelDeleteButton(onTap: onDelete),
            ],
          ),
        ],
      ),
    );
  }
}

class SellerChannelDeleteButton extends StatelessWidget {
  const SellerChannelDeleteButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: (MediaQuery.sizeOf(context).width - 48) / 2,
        height: 60,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.red500,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '삭제',
          style: AppTextStyles.title16SemiBold.copyWith(
            color: AppColors.primary50,
          ),
        ),
      ),
    );
  }
}

class _ChannelIcon extends StatelessWidget {
  const _ChannelIcon({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    if (path.endsWith('.png')) {
      return Image.asset(path, width: 20, height: 20, fit: BoxFit.cover);
    }
    return SvgPicture.asset(path, width: 20, height: 20, fit: BoxFit.cover);
  }
}

class SellerChannelSmallButton extends StatelessWidget {
  const SellerChannelSmallButton({
    super.key,
    required this.label,
    required this.onTap,
    this.neutral = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool neutral;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: neutral ? AppColors.gray200 : AppColors.primary200,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          style: AppTextStyles.body12Medium.copyWith(
            color: neutral ? AppColors.gray600 : AppColors.primary500,
          ),
        ),
      ),
    );
  }
}

class SellerChannelBottomSheet extends StatelessWidget {
  const SellerChannelBottomSheet({
    super.key,
    required this.dropdownOpen,
    required this.selectedType,
    required this.displayNameController,
    required this.urlController,
    this.representative = false,
    this.representativeEnabled = true,
    this.onRepresentativeTap,
    required this.canSubmit,
    required this.editing,
    required this.onDropdownTap,
    required this.onTypeChanged,
    required this.onInputChanged,
    required this.onCancel,
    required this.onSubmit,
  });

  final bool dropdownOpen;
  final SellerChannelType? selectedType;
  final TextEditingController displayNameController;
  final TextEditingController urlController;
  final bool representative;
  final bool representativeEnabled;
  final VoidCallback? onRepresentativeTap;
  final bool canSubmit;
  final bool editing;
  final VoidCallback onDropdownTap;
  final ValueChanged<SellerChannelType> onTypeChanged;
  final ValueChanged<String> onInputChanged;
  final VoidCallback onCancel;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 48),
      decoration: const BoxDecoration(
        color: AppColors.baseWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownSelect(
                reserveMessageSpace: false,
                width: double.infinity,
                label: '채널 종류',
                placeholder: selectedType?.label ?? '채널을 선택해주세요.',
                state: selectedType == null
                    ? DropdownSelectState.empty
                    : DropdownSelectState.selected,
                onTap: onDropdownTap,
              ),
              const SizedBox(height: 20),
              ReservationInput(
                reserveMessageSpace: false,
                labelStyle: AppTextStyles.title16SemiBold,
                width: double.infinity,
                label: '표시 이름',
                placeholder: '판매 페이지에 보여질 이름을 적어주세요.',
                state: displayNameController.text.isEmpty
                    ? ReservationInputState.empty
                    : ReservationInputState.filled,
                controller: displayNameController,
                onChanged: onInputChanged,
              ),
              const SizedBox(height: 20),
              ReservationInput(
                reserveMessageSpace: false,
                labelStyle: AppTextStyles.title16SemiBold,
                width: double.infinity,
                label: '채널 URL',
                placeholder: 'https://',
                state: urlController.text.isEmpty
                    ? ReservationInputState.empty
                    : ReservationInputState.filled,
                controller: urlController,
                onChanged: onInputChanged,
              ),
              const SizedBox(height: 20),
              const Divider(height: 1, color: AppColors.gray50),
              const SizedBox(height: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '대표 문의 채널로 설정',
                        style: AppTextStyles.title16SemiBold.copyWith(
                          color: AppColors.gray800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppCheckBox(
                        state: representative
                            ? AppCheckBoxState.selected
                            : representativeEnabled
                            ? AppCheckBoxState.normal
                            : AppCheckBoxState.disabled,
                        onTap: representative || representativeEnabled
                            ? onRepresentativeTap
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '예약 중 고객이 문의할 수 있는 채널로 노출돼요. (최대 2개)',
                    style: AppTextStyles.body12Regular.copyWith(
                      color: AppColors.gray500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      width: double.infinity,
                      label: '취소',
                      type: AppButtonType.neutral,
                      size: AppButtonSize.small,
                      onPressed: onCancel,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AppButton(
                      width: double.infinity,
                      label: editing ? '수정 완료' : '저장',
                      size: AppButtonSize.small,
                      state: canSubmit
                          ? AppButtonState.normal
                          : AppButtonState.disabled,
                      onPressed: canSubmit ? onSubmit : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (dropdownOpen)
            Positioned(
              left: 0,
              right: 0,
              top: 91,
              child: DropdownSelectList(
                selectedIndex: selectedType == null
                    ? null
                    : SellerChannelType.values.indexOf(selectedType!),
                onChanged: (index) =>
                    onTypeChanged(SellerChannelType.values[index]),
              ),
            ),
        ],
      ),
    );
  }
}
