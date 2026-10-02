import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/platform/image_file_picker.dart';
import '../../../core/theme/app_colors.dart';
import 'seller_profile_settings_api.dart';
import 'seller_profile_settings_components.dart';

class SellerProfileSettingsScreen extends StatefulWidget {
  const SellerProfileSettingsScreen({super.key});

  @override
  State<SellerProfileSettingsScreen> createState() =>
      _SellerProfileSettingsScreenState();
}

class _SellerProfileSettingsScreenState
    extends State<SellerProfileSettingsScreen> {
  final SellerProfileSettingsApi _api = SellerProfileSettingsApi();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _introController = TextEditingController();
  final TextEditingController _summaryFirstController = TextEditingController();
  final TextEditingController _summarySecondController =
      TextEditingController();

  late final Future<SellerProfileSettingsData> _data = _api
      .fetchProfileSettings();

  bool _loaded = false;
  String _profileImagePath = AppAssets.imageDefaultProfile;

  bool get _canSave {
    return _nameController.text.trim().isNotEmpty &&
        _introController.text.trim().isNotEmpty &&
        _summaryFirstController.text.trim().isNotEmpty &&
        _summarySecondController.text.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.baseWhite,
      body: FutureBuilder<SellerProfileSettingsData>(
        future: _data,
        builder: (context, snapshot) {
          final data =
              snapshot.data ??
              const SellerProfileSettingsData(
                profileImagePath: AppAssets.imageDefaultProfile,
                namePlaceholder: '닉네임 또는 이름',
                introPlaceholder: '예) 재회 · 속마음 · 연애 전문 타로 상담',
                summaryFirstPlaceholder: '예) 재회 상담 전문',
                summarySecondPlaceholder: '예) 공감 중심 리딩',
              );
          if (snapshot.hasData && !_loaded) {
            _nameController.text = data.name;
            _introController.text = data.intro;
            _summaryFirstController.text = data.summaryFirst;
            _summarySecondController.text = data.summarySecond;
            _profileImagePath = data.profileImagePath;
            _loaded = true;
          }
          final viewData = data.copyWith(profileImagePath: _profileImagePath);

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: double.infinity),
              child: SizedBox.expand(
                child: ColoredBox(
                  color: AppColors.baseWhite,
                  child: SellerProfileSettingsContent(
                    data: viewData,
                    nameController: _nameController,
                    introController: _introController,
                    summaryFirstController: _summaryFirstController,
                    summarySecondController: _summarySecondController,
                    canSave: _canSave,
                    onBack: () => Navigator.of(context).pop(),
                    onChanged: (_) => setState(() {}),
                    onImageEditTap: _uploadProfileImage,
                    onSaveTap: () => _save(viewData),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _introController.dispose();
    _summaryFirstController.dispose();
    _summarySecondController.dispose();
    super.dispose();
  }

  Future<void> _save(SellerProfileSettingsData data) async {
    Navigator.of(context).pop();
    try {
      await _api.saveProfile(
        displayName: _nameController.text.trim(),
        profileIntro: _introController.text.trim(),
        summaryFirst: _summaryFirstController.text.trim(),
        summarySecond: _summarySecondController.text.trim(),
        profileImageUrl: data.profileImagePath,
        publicSlug: data.publicSlug,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _uploadProfileImage() async {
    final picked = await pickImageFile();
    if (picked == null) {
      return;
    }

    try {
      final imageUrl = await _api.uploadProfileImage(
        filename: picked.name,
        bytes: picked.bytes,
      );
      if (imageUrl.isEmpty) {
        return;
      }
      if (mounted) {
        setState(() => _profileImagePath = imageUrl);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }
}
