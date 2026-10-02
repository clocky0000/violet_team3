import 'package:flutter/material.dart';

import '../../core/router.dart';
import '../../core/theme/app_colors.dart';
import 'customer_api.dart';
import 'customer_components.dart';

class CustomerScreen extends StatefulWidget {
  const CustomerScreen({super.key});

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  final CustomerApi _api = CustomerApi();

  late final Future<ReaderProfile> _profile = _api.fetchProfile();
  late final Future<List<ReaderNotice>> _notices = _api.fetchNotices();
  late final Future<List<ReaderChannel>> _channels = _api.fetchChannels();
  late final Future<List<TarotProduct>> _tarotProducts = _api
      .fetchTarotProducts();

  var _selectedTab = 0;
  int? _expandedNoticeIndex;
  int? _selectedTarotIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary900,
      body: FutureBuilder<List<Object>>(
        future: Future.wait([_profile, _notices, _channels, _tarotProducts]),
        builder: (context, snapshot) {
          final profile =
              snapshot.data?.firstOrNull as ReaderProfile? ??
              const ReaderProfile(
                displayName: '',
                profileIntro: '',
                profileImageUrl: '',
                tags: [],
              );
          final notices =
              snapshot.data?.elementAtOrNull(1) as List<ReaderNotice>? ??
              const <ReaderNotice>[];
          final channels =
              snapshot.data?.elementAtOrNull(2) as List<ReaderChannel>? ??
              const <ReaderChannel>[];
          final tarotProducts =
              snapshot.data?.elementAtOrNull(3) as List<TarotProduct>? ??
              const <TarotProduct>[];

          return Center(
            child: SizedBox(
          width: double.infinity,
              child: SizedBox.expand(
                child: ColoredBox(
                  color: AppColors.primary900,
                  child: Stack(
                    children: [
                      SingleChildScrollView(
                        child: Column(
                          children: [
                            CustomerProfileHero(profile: profile),
                            CustomerContentSheet(
                              selectedTab: _selectedTab,
                              notices: notices,
                              expandedNoticeIndex: _expandedNoticeIndex,
                              channels: channels,
                              tarotProducts: tarotProducts,
                              selectedTarotIndex: _selectedTarotIndex,
                              onTabChanged: (index) {
                                setState(() {
                                  _selectedTab = index;
                                  _expandedNoticeIndex = null;
                                });
                              },
                              onNoticeTap: (index) {
                                setState(() {
                                  _expandedNoticeIndex =
                                      _expandedNoticeIndex == index
                                      ? null
                                      : index;
                                });
                              },
                              onChannelTap: _api.openChannel,
                              onTarotProductTap: (index) {
                                setState(() {
                                  _selectedTarotIndex =
                                      _selectedTarotIndex == index
                                      ? null
                                      : index;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      if (_selectedTab == 1)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: CustomerBottomActionBar(
                            enabled: _selectedTarotIndex != null,
                            onPrimaryPressed: () {
                              if (_selectedTarotIndex == 0) {
                                Navigator.of(
                                  context,
                                ).pushNamed(AppRoutes.customerTimeBooking);
                                return;
                              }
                              if (_selectedTarotIndex == 1) {
                                Navigator.of(
                                  context,
                                ).pushNamed(AppRoutes.customerQuestionBooking);
                              }
                            },
                          ),
                        ),
                    ],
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
