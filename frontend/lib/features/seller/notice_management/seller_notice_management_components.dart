import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/nav_bar_top.dart';
import '../../../core/widgets/reservation_input.dart';
import '../../../core/widgets/sub_button.dart';
import '../seller_components.dart';
import 'seller_notice_management_api.dart';

class SellerNoticeManagementContent extends StatelessWidget {
  const SellerNoticeManagementContent({
    super.key,
    required this.notices,
    required this.sheetOpen,
    required this.titleController,
    required this.contentController,
    required this.canSave,
    required this.editing,
    required this.deleteTarget,
    required this.onBack,
    required this.onAddTap,
    required this.onEditTap,
    required this.onDeleteTap,
    required this.onCancelSheet,
    required this.onSaveSheet,
    required this.onCancelDelete,
    required this.onConfirmDelete,
    required this.onInputChanged,
  });

  final List<SellerNotice> notices;
  final bool sheetOpen;
  final TextEditingController titleController;
  final TextEditingController contentController;
  final bool canSave;
  final bool editing;
  final SellerNotice? deleteTarget;
  final VoidCallback onBack;
  final VoidCallback onAddTap;
  final ValueChanged<int> onEditTap;
  final ValueChanged<int> onDeleteTap;
  final VoidCallback onCancelSheet;
  final VoidCallback onSaveSheet;
  final VoidCallback onCancelDelete;
  final VoidCallback onConfirmDelete;
  final ValueChanged<String> onInputChanged;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 120),
          child: Column(
            children: [
              const SellerMockStatusBar(),
              NavBarTop(title: '공지 관리', onBack: onBack),
              const SizedBox(height: 28),
              SizedBox(
                width: MediaQuery.sizeOf(context).width - 40,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '등록된 공지',
                      style: AppTextStyles.title16SemiBold.copyWith(
                        color: AppColors.gray800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (notices.isEmpty)
                      const SellerNoticeEmptyCard()
                    else
                      for (var index = 0; index < notices.length; index++) ...[
                        SellerNoticeCard(
                          notice: notices[index],
                          onEditTap: () => onEditTap(index),
                          onDeleteTap: () => onDeleteTap(index),
                        ),
                        if (index != notices.length - 1)
                          const SizedBox(height: 10),
                      ],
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
            label: '공지 추가하기',
            icon: true,
            iconSize: 14,
            onPressed: onAddTap,
          ),
        ),
        if (sheetOpen)
          SellerNoticeEditSheet(
            titleController: titleController,
            contentController: contentController,
            canSave: canSave,
            editing: editing,
            onCancel: onCancelSheet,
            onSave: onSaveSheet,
            onChanged: onInputChanged,
          ),
        if (deleteTarget != null)
          SellerNoticeDeleteSheet(
            onCancel: onCancelDelete,
            onDelete: onConfirmDelete,
          ),
      ],
    );
  }
}

class SellerNoticeEmptyCard extends StatelessWidget {
  const SellerNoticeEmptyCard({super.key});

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
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: AppIcon(
              name: AppIconName.info,
              size: 16,
              color: AppColors.gray800,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '아직 등록된 공지가 없어요.',
                  style: AppTextStyles.body12SemiBold.copyWith(
                    color: AppColors.gray800,
                  ),
                ),
                Text(
                  '고객이 확인할 공지를 추가해보세요.',
                  style: AppTextStyles.body12Regular.copyWith(
                    color: AppColors.gray500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SellerNoticeCard extends StatelessWidget {
  const SellerNoticeCard({
    super.key,
    required this.notice,
    required this.onEditTap,
    required this.onDeleteTap,
  });

  final SellerNotice notice;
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
          Expanded(
            child: Text(
              notice.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body12Medium.copyWith(
                color: AppColors.gray900,
              ),
            ),
          ),
          const SizedBox(width: 12),
          SubButton(
            label: '삭제',
            variant: SubButtonVariant.neutralFilled,
            onTap: onDeleteTap,
          ),
          const SizedBox(width: 8),
          SubButton(label: '수정', onTap: onEditTap),
        ],
      ),
    );
  }
}

class SellerNoticeEditSheet extends StatelessWidget {
  const SellerNoticeEditSheet({
    super.key,
    required this.titleController,
    required this.contentController,
    required this.canSave,
    required this.editing,
    required this.onCancel,
    required this.onSave,
    required this.onChanged,
  });

  final TextEditingController titleController;
  final TextEditingController contentController;
  final bool canSave;
  final bool editing;
  final VoidCallback onCancel;
  final VoidCallback onSave;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onCancel,
            child: ColoredBox(color: AppColors.black.withValues(alpha: 0.5)),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            width: MediaQuery.sizeOf(context).width,
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
            decoration: const BoxDecoration(
              color: AppColors.baseWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ReservationInput(
                  width: double.infinity,
                  label: '공지 제목',
                  placeholder: '예) 8월 상담 일정 안내',
                  controller: titleController,
                  onChanged: onChanged,
                  state: titleController.text.isEmpty
                      ? ReservationInputState.empty
                      : ReservationInputState.filled,
                ),
                const SizedBox(height: 16),
                ReservationInput(
                  width: double.infinity,
                  label: '공지 내용',
                  placeholder: '고객에게 안내할 내용을 입력해주세요.',
                  height: ReservationInputHeight.high,
                  controller: contentController,
                  onChanged: onChanged,
                  state: contentController.text.isEmpty
                      ? ReservationInputState.empty
                      : ReservationInputState.filled,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    AppButton(
                      width: (MediaQuery.sizeOf(context).width - 48) / 2,
                      label: editing ? '닫기' : '취소',
                      type: AppButtonType.neutral,
                      size: AppButtonSize.small,
                      onPressed: onCancel,
                    ),
                    const SizedBox(width: 8),
                    AppButton(
                      width: (MediaQuery.sizeOf(context).width - 48) / 2,
                      label: editing ? '수정 완료' : '저장',
                      size: AppButtonSize.small,
                      state: canSave
                          ? AppButtonState.normal
                          : AppButtonState.disabled,
                      onPressed: canSave ? onSave : null,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SellerNoticeDeleteSheet extends StatelessWidget {
  const SellerNoticeDeleteSheet({
    super.key,
    required this.onCancel,
    required this.onDelete,
  });

  final VoidCallback onCancel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onCancel,
            child: ColoredBox(color: AppColors.black.withValues(alpha: 0.5)),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            width: MediaQuery.sizeOf(context).width,
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
            decoration: const BoxDecoration(
              color: AppColors.baseWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppIcon(
                  name: AppIconName.attention,
                  size: 60,
                  color: AppColors.red500,
                ),
                const SizedBox(height: 8),
                Text(
                  '등록된 공지를 삭제할까요?',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.title18SemiBold.copyWith(
                    color: AppColors.primary900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '삭제한 공지는 복구할 수 없습니다.',
                  textAlign: TextAlign.center,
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
                    SellerNoticeDeleteButton(onTap: onDelete),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SellerNoticeDeleteButton extends StatelessWidget {
  const SellerNoticeDeleteButton({super.key, required this.onTap});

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
