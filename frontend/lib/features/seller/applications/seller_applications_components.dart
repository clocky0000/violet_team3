import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/application_badge.dart';
import '../../../core/widgets/application_list_card.dart';
import '../../../core/widgets/dropdown_filter.dart';
import '../../../core/widgets/nav_bar_bottom.dart';
import '../seller_components.dart';
import 'seller_applications_api.dart';

enum SellerApplicationsTab { request, cancel }

class SellerApplicationsContent extends StatelessWidget {
  const SellerApplicationsContent({
    super.key,
    this.requestCount,
    this.cancelCount,
    required this.applications,
    required this.selectedTab,
    required this.onTabChanged,
    required this.onApplicationTap,
    required this.onBottomNavChanged,
  });

  final int? requestCount;
  final int? cancelCount;
  final List<SellerApplication> applications;
  final SellerApplicationsTab selectedTab;
  final ValueChanged<SellerApplicationsTab> onTabChanged;
  final ValueChanged<SellerApplication> onApplicationTap;
  final ValueChanged<BottomNavTab> onBottomNavChanged;

  @override
  Widget build(BuildContext context) {
    final requestApplications = applications
        .where((application) => application.status != 'cancelRequested')
        .toList();
    final cancelApplications = applications
        .where((application) => application.status == 'cancelRequested')
        .toList();
    final visibleApplications = selectedTab == SellerApplicationsTab.request
        ? requestApplications
        : cancelApplications;

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 92),
          child: Column(
            children: [
              const SellerMockStatusBar(),
              _ApplicationRequestTabs(
                selectedTab: selectedTab,
                requestCount: requestCount ?? requestApplications.length,
                cancelCount: cancelCount ?? cancelApplications.length,
                onChanged: onTabChanged,
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: MediaQuery.sizeOf(context).width - 40,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text.rich(
                          TextSpan(children: [TextSpan(text: _title)]),
                          style: AppTextStyles.title18SemiBold.copyWith(
                            color: AppColors.gray900,
                          ),
                        ),
                        if (selectedTab == SellerApplicationsTab.request)
                          const DropdownFilter(
                            type: DropdownFilterType.admission,
                            status: DropdownFilterStatus.waiting,
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    for (
                      var index = 0;
                      index < visibleApplications.length;
                      index++
                    ) ...[
                      _ApplicationCard(
                        application: visibleApplications[index],
                        onTap: () =>
                            onApplicationTap(visibleApplications[index]),
                      ),
                      if (index != visibleApplications.length - 1)
                        SizedBox(
                          height: selectedTab == SellerApplicationsTab.request
                              ? 20
                              : 10,
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: NavBarBottom(
            width: double.infinity,
            selectedTab: BottomNavTab.application,
            alarm: true,
            onChanged: onBottomNavChanged,
          ),
        ),
      ],
    );
  }

  String get _title {
    return selectedTab == SellerApplicationsTab.request ? '예약 신청' : '예약 취소 요청';
  }
}

class _ApplicationRequestTabs extends StatelessWidget {
  const _ApplicationRequestTabs({
    required this.selectedTab,
    required this.requestCount,
    required this.cancelCount,
    required this.onChanged,
  });

  final SellerApplicationsTab selectedTab;
  final int requestCount;
  final int cancelCount;
  final ValueChanged<SellerApplicationsTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _ApplicationRequestTab(
            label: '예약 신청',
            count: requestCount,
            selected: selectedTab == SellerApplicationsTab.request,
            onTap: () => onChanged(SellerApplicationsTab.request),
          ),
          _ApplicationRequestTab(
            label: '취소 요청',
            count: cancelCount,
            selected: selectedTab == SellerApplicationsTab.cancel,
            onTap: () => onChanged(SellerApplicationsTab.cancel),
          ),
        ],
      ),
    );
  }
}

class _ApplicationRequestTab extends StatelessWidget {
  const _ApplicationRequestTab({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary500 : AppColors.gray300;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 20, 10, 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? AppColors.primary500 : AppColors.gray50,
                width: selected ? 1.5 : 1,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTextStyles.title14SemiBold.copyWith(color: color),
              ),
              const SizedBox(width: 4),
              _ApplicationTabCountBadge(count: count, selected: selected),
            ],
          ),
        ),
      ),
    );
  }
}

class _ApplicationTabCountBadge extends StatelessWidget {
  const _ApplicationTabCountBadge({
    required this.count,
    required this.selected,
  });

  final int count;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? AppColors.primary500 : AppColors.gray300,
        shape: BoxShape.circle,
      ),
      child: Text(
        '$count',
        style: AppTextStyles.caption10SemiBold.copyWith(
          color: AppColors.baseWhite,
        ),
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({required this.application, required this.onTap});

  final SellerApplication application;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (application.type == ApplicationType.question) {
      return ApplicationListCard.question(
        width: double.infinity,
        date: application.date,
        questionCount: application.questionCount,
        state: _applicationListCardState(application.status),
        onTap: onTap,
      );
    }

    return ApplicationListCard.time(
      width: double.infinity,
      date: application.date,
      time: application.time,
      durationMinutes: application.durationMinutes,
      method: application.method,
      state: _applicationListCardState(application.status),
      onTap: onTap,
    );
  }
}

ApplicationListCardState _applicationListCardState(String status) {
  return status == 'cancelRequested'
      ? ApplicationListCardState.cancel
      : ApplicationListCardState.normal;
}
