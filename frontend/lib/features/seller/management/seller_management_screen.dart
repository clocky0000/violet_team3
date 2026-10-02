import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/router.dart';
import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/nav_bar_bottom.dart';
import 'seller_management_api.dart';
import 'seller_management_components.dart';

class SellerManagementScreen extends StatefulWidget {
  const SellerManagementScreen({super.key});

  @override
  State<SellerManagementScreen> createState() => _SellerManagementScreenState();
}

class _SellerManagementScreenState extends State<SellerManagementScreen> {
  final SellerManagementApi _api = SellerManagementApi();

  late final Future<SellerManagementProfile> _profile = _api.fetchProfile();
  late final Future<List<SellerManagementSection>> _sections = _api
      .fetchSections();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.baseWhite,
      body: FutureBuilder<List<Object>>(
        future: Future.wait([_profile, _sections]),
        builder: (context, snapshot) {
          if (_isUnauthenticated(snapshot.error)) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!context.mounted) {
                return;
              }
              Navigator.of(context).pushReplacementNamed(AppRoutes.seller);
            });
            return const Center(child: CircularProgressIndicator());
          }

          final profile =
              snapshot.data?.firstOrNull as SellerManagementProfile? ??
              const SellerManagementProfile(
                name: '',
                salesPageUrl: '공개 페이지 주소 미설정',
              );
          final sections =
              snapshot.data?.elementAtOrNull(1)
                  as List<SellerManagementSection>? ??
              sellerManagementSections;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: double.infinity),
              child: SizedBox.expand(
                child: ColoredBox(
                  color: AppColors.baseWhite,
                  child: SellerManagementContent(
                    profile: profile,
                    sections: sections,
                    onAccountInfoTap: () {
                      Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.sellerAccountInfo);
                    },
                    onCopySalesPageTap: () =>
                        _copySalesPageUrl(profile.salesPageUrl),
                    onMenuTap: (menu) {
                      if (menu == SellerManagementMenu.profile) {
                        Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.sellerProfileSettings);
                      }
                      if (menu == SellerManagementMenu.channel) {
                        Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.sellerChannelSettings);
                      }
                      if (menu == SellerManagementMenu.product) {
                        Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.sellerProductManagement);
                      }
                      if (menu == SellerManagementMenu.notice) {
                        Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.sellerNoticeManagement);
                      }
                      if (menu == SellerManagementMenu.availableTime) {
                        Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.sellerAvailableTimeSettings);
                      }
                      if (menu == SellerManagementMenu.policy) {
                        Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.sellerPolicySettings);
                      }
                    },
                    onBottomNavChanged: (tab) {
                      if (tab == BottomNavTab.application) {
                        Navigator.of(
                          context,
                        ).pushReplacementNamed(AppRoutes.sellerApplications);
                      }
                      if (tab == BottomNavTab.counsel) {
                        Navigator.of(
                          context,
                        ).pushReplacementNamed(AppRoutes.sellerDashboard);
                      }
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _copySalesPageUrl(String value) async {
    if (value.isEmpty || value == '공개 페이지 주소 미설정') {
      return;
    }
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('공개 페이지 주소가 복사되었습니다.'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  bool _isUnauthenticated(Object? error) {
    return error is ApiException && error.statusCode == 401;
  }
}
