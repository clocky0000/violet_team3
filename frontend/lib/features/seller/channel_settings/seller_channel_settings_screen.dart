import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'seller_channel_settings_api.dart';
import 'seller_channel_settings_components.dart';

class SellerChannelSettingsScreen extends StatefulWidget {
  const SellerChannelSettingsScreen({super.key});

  @override
  State<SellerChannelSettingsScreen> createState() =>
      _SellerChannelSettingsScreenState();
}

class _SellerChannelSettingsScreenState
    extends State<SellerChannelSettingsScreen> {
  final SellerChannelSettingsApi _api = SellerChannelSettingsApi();
  final TextEditingController _displayNameController = TextEditingController();
  final TextEditingController _urlController = TextEditingController();

  late final Future<List<SellerChannel>> _initialChannels = _api
      .fetchChannels();

  List<SellerChannel> _channels = const [];
  SellerChannelType? _selectedType;
  bool _sheetOpen = false;
  bool _representative = false;

  bool get _canSelectRepresentative =>
      _channels
          .asMap()
          .entries
          .where(
            (entry) =>
                entry.key != _editingIndex && entry.value.isRepresentative,
          )
          .length <
      2;
  bool _dropdownOpen = false;
  bool _loaded = false;
  bool _saving = false;
  int? _editingIndex;
  int? _deleteIndex;

  bool get _canSubmit {
    return _selectedType != null &&
        _displayNameController.text.trim().isNotEmpty &&
        _urlController.text.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _hasModalOverlay
          ? AppColors.black.withValues(alpha: 0.5)
          : AppColors.baseWhite,
      body: FutureBuilder<List<SellerChannel>>(
        future: _initialChannels,
        builder: (context, snapshot) {
          if (snapshot.hasData && !_loaded) {
            _channels = snapshot.data!;
            _loaded = true;
          }
          if (snapshot.hasError && !_loaded) {
            _channels = const [];
            _loaded = true;
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: double.infinity),
              child: SizedBox.expand(
                child: ColoredBox(
                  color: AppColors.baseWhite,
                  child: SellerChannelSettingsContent(
                    channels: _channels,
                    sheetOpen: _sheetOpen,
                    dropdownOpen: _dropdownOpen,
                    selectedType: _selectedType,
                    displayNameController: _displayNameController,
                    urlController: _urlController,
                    representative: _representative,
                    representativeEnabled: _canSelectRepresentative,
                    onRepresentativeTap: () {
                      if (_representative || _canSelectRepresentative) {
                        setState(() => _representative = !_representative);
                      }
                    },
                    canSubmit: _canSubmit,
                    editing: _editingIndex != null,
                    deleteTarget: _deleteIndex == null
                        ? null
                        : _channels[_deleteIndex!],
                    onBack: () => Navigator.of(context).pop(),
                    onAddTap: _openAddSheet,
                    onCancelSheet: _closeSheet,
                    onSubmitSheet: _submitSheet,
                    onDropdownTap: () {
                      setState(() => _dropdownOpen = !_dropdownOpen);
                    },
                    onTypeChanged: (type) {
                      setState(() {
                        _selectedType = type;
                        _dropdownOpen = false;
                      });
                    },
                    onInputChanged: (_) => setState(() {}),
                    onEditTap: _openEditSheet,
                    onDeleteTap: _openDeleteSheet,
                    onCancelDelete: _closeDeleteSheet,
                    onConfirmDelete: _confirmDelete,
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
    _displayNameController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _openAddSheet() {
    setState(() {
      _editingIndex = null;
      _representative = false;
      _selectedType = null;
      _displayNameController.clear();
      _urlController.clear();
      _sheetOpen = true;
      _dropdownOpen = false;
      _deleteIndex = null;
    });
  }

  void _openEditSheet(int index) {
    final channel = _channels[index];
    setState(() {
      _editingIndex = index;
      _representative = channel.isRepresentative;
      _selectedType = channel.type;
      _displayNameController.text = channel.displayName;
      _urlController.text = channel.url;
      _sheetOpen = true;
      _dropdownOpen = false;
      _deleteIndex = null;
    });
  }

  void _closeSheet() {
    setState(() {
      _sheetOpen = false;
      _dropdownOpen = false;
    });
  }

  Future<void> _submitSheet() async {
    if (_saving || !_canSubmit) {
      return;
    }

    final editingIndex = _editingIndex;
    final nextChannel = SellerChannel(
      id: editingIndex == null ? null : _channels[editingIndex].id,
      isRepresentative: _representative && _canSelectRepresentative,
      type: _selectedType!,
      displayName: _displayNameController.text.trim(),
      url: _urlController.text.trim(),
    );

    _saving = true;
    try {
      final saved = await _api.saveChannel(
        nextChannel,
        displayOrder: (editingIndex ?? _channels.length) + 1,
      );
      if (!mounted) return;
      setState(() {
        _channels = [
          for (var i = 0; i < _channels.length; i++)
            if (i == editingIndex) saved else _channels[i],
          if (editingIndex == null) saved,
        ];
        _sheetOpen = false;
      });
      final fresh = await _api.fetchChannels();
      if (mounted) setState(() => _channels = fresh);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      _saving = false;
    }
  }

  void _openDeleteSheet(int index) {
    setState(() {
      _deleteIndex = index;
      _sheetOpen = false;
      _dropdownOpen = false;
    });
  }

  void _closeDeleteSheet() {
    setState(() => _deleteIndex = null);
  }

  Future<void> _confirmDelete() async {
    final index = _deleteIndex;
    if (_saving || index == null) return;
    _saving = true;
    try {
      await _api.deleteChannel(_channels[index]);
      if (!mounted) return;
      setState(() {
        _channels = [..._channels]..removeAt(index);
        _deleteIndex = null;
      });
      final fresh = await _api.fetchChannels();
      if (mounted) setState(() => _channels = fresh);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      _saving = false;
    }
  }

  bool get _hasModalOverlay {
    return _sheetOpen || _deleteIndex != null;
  }
}
