import 'package:flutter/material.dart';

import '../../../core/router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/nav_bar_bottom.dart';
import 'seller_applications_api.dart';
import 'seller_applications_components.dart';

class SellerApplicationsScreen extends StatefulWidget {
  const SellerApplicationsScreen({super.key});

  @override
  State<SellerApplicationsScreen> createState() =>
      _SellerApplicationsScreenState();
}

class _SellerApplicationsScreenState extends State<SellerApplicationsScreen> {
  final SellerApplicationsApi _api = SellerApplicationsApi();

  late Future<List<SellerApplication>> _applications = _api.fetchApplications();
  late Future<Map<String, dynamic>> _summary = _api.fetchSummary();
  var _selectedTab = SellerApplicationsTab.request;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.baseWhite,
      body: FutureBuilder<List<SellerApplication>>(
        future: _applications,
        builder: (context, snapshot) {
          final visibleApplications =
              snapshot.data ?? const <SellerApplication>[];

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: double.infinity),
              child: SizedBox.expand(
                child: ColoredBox(
                  color: AppColors.baseWhite,
                  child: FutureBuilder<Map<String, dynamic>>(
                    future: _summary,
                    builder: (context, counts) => SellerApplicationsContent(
                      requestCount:
                          counts.data?['pendingReservationCount'] as int?,
                      cancelCount:
                          counts.data?['pendingCancellationCount'] as int?,
                      applications: visibleApplications,
                      selectedTab: _selectedTab,
                      onTabChanged: (tab) {
                        setState(() => _selectedTab = tab);
                      },
                      onApplicationTap: (application) async {
                        await Navigator.of(context).pushNamed(
                          application.status == 'cancelRequested'
                              ? AppRoutes.sellerCancelRequestDetail
                              : AppRoutes.sellerApplicationDetail,
                          arguments: application,
                        );
                        if (mounted) {
                          setState(() {
                            _applications = _api.fetchApplications();
                            _summary = _api.fetchSummary();
                          });
                        }
                      },
                      onBottomNavChanged: (tab) {
                        if (tab == BottomNavTab.counsel) {
                          Navigator.of(
                            context,
                          ).pushReplacementNamed(AppRoutes.sellerDashboard);
                        }
                        if (tab == BottomNavTab.management) {
                          Navigator.of(
                            context,
                          ).pushReplacementNamed(AppRoutes.sellerManagement);
                        }
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
