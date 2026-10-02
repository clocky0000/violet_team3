import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'seller_notice_management_api.dart';
import 'seller_notice_management_components.dart';

class SellerNoticeManagementScreen extends StatefulWidget {
  const SellerNoticeManagementScreen({super.key});

  @override
  State<SellerNoticeManagementScreen> createState() =>
      _SellerNoticeManagementScreenState();
}

class _SellerNoticeManagementScreenState
    extends State<SellerNoticeManagementScreen> {
  final SellerNoticeManagementApi _api = SellerNoticeManagementApi();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  late final Future<List<SellerNotice>> _initialNotices = _api.fetchNotices();

  List<SellerNotice> _notices = const [];
  bool _loaded = false;
  bool _saving = false;
  bool _sheetOpen = false;
  int? _editingIndex;
  int? _deleteIndex;

  bool get _canSubmit {
    return _titleController.text.trim().isNotEmpty &&
        _contentController.text.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _hasModalOverlay
          ? AppColors.black.withValues(alpha: 0.5)
          : AppColors.baseWhite,
      body: FutureBuilder<List<SellerNotice>>(
        future: _initialNotices,
        builder: (context, snapshot) {
          if (snapshot.hasData && !_loaded) {
            _notices = snapshot.data!;
            _loaded = true;
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: double.infinity),
              child: SizedBox.expand(
                child: ColoredBox(
                  color: AppColors.baseWhite,
                  child: SellerNoticeManagementContent(
                    notices: _notices,
                    sheetOpen: _sheetOpen,
                    titleController: _titleController,
                    contentController: _contentController,
                    canSave: _canSubmit,
                    editing: _editingIndex != null,
                    deleteTarget: _deleteIndex == null
                        ? null
                        : _notices[_deleteIndex!],
                    onBack: () => Navigator.of(context).pop(),
                    onAddTap: _openAddSheet,
                    onEditTap: _openEditSheet,
                    onDeleteTap: _openDeleteSheet,
                    onCancelSheet: _closeSheet,
                    onSaveSheet: _submitSheet,
                    onCancelDelete: _closeDeleteSheet,
                    onConfirmDelete: _confirmDelete,
                    onInputChanged: (_) => setState(() {}),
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
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _openAddSheet() {
    setState(() {
      _editingIndex = null;
      _titleController.clear();
      _contentController.clear();
      _sheetOpen = true;
      _deleteIndex = null;
    });
  }

  void _openEditSheet(int index) {
    final notice = _notices[index];
    setState(() {
      _editingIndex = index;
      _titleController.text = notice.title;
      _contentController.text = notice.content;
      _sheetOpen = true;
      _deleteIndex = null;
    });
  }

  void _closeSheet() {
    setState(() => _sheetOpen = false);
  }

  Future<void> _submitSheet() async {
    if (_saving || !_canSubmit) {
      return;
    }

    final editingIndex = _editingIndex;
    final notice = SellerNotice(
      id: editingIndex == null ? null : _notices[editingIndex].id,
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
    );

    _saving = true;
    try {
      final saved = await _api.saveNotice(notice);
      if (!mounted) return;
      setState(() {
        _notices = [
          for (var i = 0; i < _notices.length; i++)
            if (i == editingIndex) saved else _notices[i],
          if (editingIndex == null) saved,
        ];
        _sheetOpen = false;
      });
      final fresh = await _api.fetchNotices();
      if (mounted) setState(() => _notices = fresh);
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
      await _api.deleteNotice(_notices[index]);
      if (!mounted) return;
      setState(() {
        _notices = [..._notices]..removeAt(index);
        _deleteIndex = null;
      });
      final fresh = await _api.fetchNotices();
      if (mounted) setState(() => _notices = fresh);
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
