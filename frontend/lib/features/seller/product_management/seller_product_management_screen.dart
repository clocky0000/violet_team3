import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'seller_product_management_api.dart';
import 'seller_product_management_components.dart';

enum _SellerProductStep {
  home,
  type,
  timeInfo,
  timeOptions,
  questionInfo,
  questionPricing,
  commonQuestions,
}

class SellerProductManagementScreen extends StatefulWidget {
  const SellerProductManagementScreen({super.key});

  @override
  State<SellerProductManagementScreen> createState() =>
      _SellerProductManagementScreenState();
}

class _SellerProductManagementScreenState
    extends State<SellerProductManagementScreen> {
  final SellerProductManagementApi _api = SellerProductManagementApi();

  late final Future<List<SellerConsultProduct>> _initialProducts = _api
      .fetchProducts();
  late final Future<List<int>> _minutes = _api.fetchTimeOptionMinutes();

  final List<TextEditingController> _priceControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];
  final List<TextEditingController> _descriptionControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];
  final TextEditingController _questionNameController = TextEditingController();
  final TextEditingController _questionDescriptionController =
      TextEditingController();
  final TextEditingController _questionPriceController =
      TextEditingController();
  final TextEditingController _maxQuestionController = TextEditingController();
  final TextEditingController _timeNameController = TextEditingController();
  final TextEditingController _timeDescriptionController =
      TextEditingController();

  _SellerProductStep _step = _SellerProductStep.home;
  SellerProductType _selectedType = SellerProductType.time;
  List<SellerConsultProduct> _products = const [];
  SellerProductWarningType? _warningType;
  int? _warningProductIndex;
  bool _loaded = false;
  int? _editingProductIndex;
  bool _topicEnabled = true;
  bool _situationEnabled = true;
  Set<int> _selectedTimeMinutes = const <int>{};
  Set<String> _selectedContactMethods = const <String>{};
  final List<TextEditingController> _topicControllers = [
    TextEditingController(),
  ];
  final List<TextEditingController> _extraQuestionControllers = [
    TextEditingController(),
  ];

  bool get _canNextTimeOptions {
    return _selectedTimeMinutesList.every((minutes) {
      final index = _timeOptionIndex(minutes);
      return _priceControllers[index].text.trim().isNotEmpty &&
          _descriptionControllers[index].text.trim().isNotEmpty;
    });
  }

  bool get _canNextTimeInfo {
    return _timeNameController.text.trim().isNotEmpty &&
        _timeDescriptionController.text.trim().isNotEmpty &&
        _selectedTimeMinutes.isNotEmpty &&
        _selectedContactMethods.isNotEmpty;
  }

  List<int> get _selectedTimeMinutesList {
    final selected = _selectedTimeMinutes.toList()..sort();
    return selected;
  }

  bool get _canNextQuestionInfo {
    return _questionNameController.text.trim().isNotEmpty &&
        _questionDescriptionController.text.trim().isNotEmpty;
  }

  bool get _canNextQuestionPricing {
    return _questionPriceController.text.trim().isNotEmpty &&
        _maxQuestionController.text.trim().isNotEmpty;
  }

  final Map<int, int> _timeIndices = {15: 0, 30: 1, 60: 2};
  int _timeOptionIndex(int minutes) {
    return _timeIndices.putIfAbsent(minutes, () {
      _priceControllers.add(TextEditingController());
      _descriptionControllers.add(TextEditingController());
      return _priceControllers.length - 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _hasModalOverlay
          ? AppColors.black.withValues(alpha: 0.5)
          : AppColors.baseWhite,
      body: FutureBuilder<List<Object>>(
        future: Future.wait([_initialProducts, _minutes]),
        builder: (context, snapshot) {
          if (snapshot.hasData && !_loaded) {
            _products = snapshot.data!.first as List<SellerConsultProduct>;
            _loaded = true;
          }
          final minutes =
              snapshot.data?.elementAtOrNull(1) as List<int>? ??
              const [15, 30, 60];

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: double.infinity),
              child: SizedBox.expand(
                child: ColoredBox(
                  color: AppColors.baseWhite,
                  child: _content(minutes),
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
    for (final controller in _priceControllers) {
      controller.dispose();
    }
    for (final controller in _descriptionControllers) {
      controller.dispose();
    }
    _questionNameController.dispose();
    _questionDescriptionController.dispose();
    _questionPriceController.dispose();
    _maxQuestionController.dispose();
    _timeNameController.dispose();
    _timeDescriptionController.dispose();
    for (final controller in _topicControllers) {
      controller.dispose();
    }
    for (final controller in _extraQuestionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _content(List<int> minutes) {
    return switch (_step) {
      _SellerProductStep.home => SellerProductManagementHome(
        products: _products,
        onBack: () => Navigator.of(context).pop(),
        onAddTap: () => setState(() {
          _clearWarning();
          _clearDraft();
          _step = _SellerProductStep.type;
        }),
        onEditTap: _editProduct,
        onDeleteTap: _showDeleteWarning,
        onSellingChanged: _handleSellingChanged,
        warningSheet: _warningSheet,
      ),
      _SellerProductStep.type => SellerProductTypeStep(
        selectedType: _selectedType,
        onBack: () => setState(() => _step = _SellerProductStep.home),
        onTypeChanged: (type) => setState(() => _selectedType = type),
        onNextTap: () {
          setState(() {
            _step = _selectedType == SellerProductType.time
                ? _SellerProductStep.timeInfo
                : _SellerProductStep.questionInfo;
          });
        },
      ),
      _SellerProductStep.timeInfo => SellerTimeProductInfoStep(
        nameController: _timeNameController,
        descriptionController: _timeDescriptionController,
        selectedMinutes: _selectedTimeMinutes,
        selectedContactMethods: _selectedContactMethods,
        canNext: _canNextTimeInfo,
        onBack: () => setState(() => _step = _SellerProductStep.type),
        onChanged: (_) => setState(() {}),
        onMinuteToggle: _toggleTimeMinute,
        onContactMethodToggle: _toggleContactMethod,
        onNextTap: () => setState(() => _step = _SellerProductStep.timeOptions),
      ),
      _SellerProductStep.timeOptions => SellerTimeProductOptionStep(
        minutes: _selectedTimeMinutesList,
        priceControllers: _priceControllers,
        descriptionControllers: _descriptionControllers,
        canNext: _canNextTimeOptions,
        optionIndexForMinute: _timeOptionIndex,
        onBack: () => setState(() => _step = _SellerProductStep.timeInfo),
        onChanged: (_) => setState(() {}),
        onNextTap: () =>
            setState(() => _step = _SellerProductStep.commonQuestions),
      ),
      _SellerProductStep.questionInfo => SellerQuestionProductInfoStep(
        nameController: _questionNameController,
        descriptionController: _questionDescriptionController,
        canNext: _canNextQuestionInfo,
        onBack: () => setState(() => _step = _SellerProductStep.type),
        onChanged: (_) => setState(() {}),
        onNextTap: () =>
            setState(() => _step = _SellerProductStep.questionPricing),
      ),
      _SellerProductStep.questionPricing => SellerQuestionProductPriceStep(
        priceController: _questionPriceController,
        maxQuestionController: _maxQuestionController,
        canNext: _canNextQuestionPricing,
        onBack: () => setState(() => _step = _SellerProductStep.questionInfo),
        onChanged: (_) => setState(() {}),
        onNextTap: () =>
            setState(() => _step = _SellerProductStep.commonQuestions),
      ),
      _SellerProductStep.commonQuestions => SellerProductCommonQuestionStep(
        topicEnabled: _topicEnabled,
        situationEnabled: _situationEnabled,
        topicControllers: _topicControllers,
        extraQuestionControllers: _extraQuestionControllers,
        onBack: () => setState(() => _step = _previousOptionStep),
        onTopicToggle: (value) => setState(() => _topicEnabled = value),
        onSituationToggle: (value) => setState(() => _situationEnabled = value),
        onAddTopicTap: _addTopic,
        onAddExtraQuestionTap: _addExtraQuestion,
        onChanged: (_) => setState(() {}),
        onRegisterTap: _registerProduct,
      ),
    };
  }

  void _addTopic() {
    if (_topicControllers.length >= 3) {
      return;
    }
    setState(() => _topicControllers.add(TextEditingController()));
  }

  void _addExtraQuestion() {
    setState(() => _extraQuestionControllers.add(TextEditingController()));
  }

  void _toggleTimeMinute(int minutes) {
    setState(() {
      if (_selectedTimeMinutes.contains(minutes)) {
        _selectedTimeMinutes = {
          for (final selected in _selectedTimeMinutes)
            if (selected != minutes) selected,
        };
      } else {
        _selectedTimeMinutes = {..._selectedTimeMinutes, minutes};
      }
    });
  }

  void _toggleContactMethod(String method) {
    setState(() {
      if (_selectedContactMethods.contains(method)) {
        _selectedContactMethods = {
          for (final selected in _selectedContactMethods)
            if (selected != method) selected,
        };
      } else {
        _selectedContactMethods = {..._selectedContactMethods, method};
      }
    });
  }

  _SellerProductStep get _previousOptionStep {
    return _selectedType == SellerProductType.time
        ? _SellerProductStep.timeOptions
        : _SellerProductStep.questionPricing;
  }

  void _registerProduct() {
    final existingIndex =
        _editingProductIndex ??
        _products.indexWhere((existing) => existing.type == _selectedType);
    final existingProduct = existingIndex == -1
        ? null
        : _products[existingIndex];
    final topics = _topicEnabled
        ? _topicControllers
              .map((controller) => controller.text.trim())
              .where((value) => value.isNotEmpty)
              .toList()
        : <String>[];
    final questions = _extraQuestionControllers
        .map((controller) => controller.text.trim())
        .where((value) => value.isNotEmpty)
        .toList();
    final product = SellerConsultProduct(
      id: existingProduct?.id,
      type: _selectedType,
      name: _selectedType == SellerProductType.question
          ? _questionNameController.text.trim()
          : _timeNameController.text.trim(),
      description: _selectedType == SellerProductType.question
          ? _questionDescriptionController.text.trim()
          : _timeDescriptionController.text.trim(),
      options: _selectedType == SellerProductType.time
          ? [
              for (final minutes in _selectedTimeMinutesList)
                SellerProductOption(
                  id: existingProduct?.options
                      .where((o) => o.minutes == minutes)
                      .firstOrNull
                      ?.id,
                  minutes: minutes,
                  price: _priceControllers[_timeOptionIndex(minutes)].text
                      .trim(),
                  description:
                      _descriptionControllers[_timeOptionIndex(minutes)].text
                          .trim(),
                ),
            ]
          : [
              SellerProductOption(
                price: _questionPriceController.text.trim(),
                maxQuestionCount:
                    int.tryParse(_maxQuestionController.text.trim()) ?? 1,
              ),
            ],
      isSelling: existingProduct?.isSelling ?? true,
      subjectEnabled: _topicEnabled,
      currentSituationEnabled: _situationEnabled,
      topics: topics,
      questions: questions,
    );

    setState(() {
      if (existingIndex == -1) {
        _products = [..._products, product];
      } else {
        _products = [
          for (var index = 0; index < _products.length; index++)
            if (index == existingIndex) product else _products[index],
        ];
      }
      _step = _SellerProductStep.home;
      _editingProductIndex = null;
    });

    _saveProductForPreview(
      product,
      index: existingIndex == -1 ? _products.length - 1 : existingIndex,
    );
  }

  void _editProduct(int index) {
    _fillDraft(_products[index]);
    setState(() {
      _clearWarning();
      _editingProductIndex = index;
      _selectedType = _products[index].type;
      _step = _SellerProductStep.type;
    });
  }

  void _showDeleteWarning(int index) {
    setState(() {
      _warningType = SellerProductWarningType.delete;
      _warningProductIndex = index;
    });
  }

  void _handleSellingChanged(int index) {
    final product = _products[index];
    if (!product.isSelling) {
      final nextProduct = product.copyWith(isSelling: true);
      setState(() {
        _products = [
          for (var i = 0; i < _products.length; i++)
            if (i == index) nextProduct else _products[i],
        ];
      });
      _setProductActiveForPreview(product, active: true, index: index);
      return;
    }

    setState(() {
      _warningType = SellerProductWarningType.stopSelling;
      _warningProductIndex = index;
    });
  }

  Widget? get _warningSheet {
    final type = _warningType;
    final index = _warningProductIndex;
    if (type == null ||
        index == null ||
        index < 0 ||
        index >= _products.length) {
      return null;
    }

    return SellerProductWarningSheet(
      type: type,
      product: _products[index],
      onCancel: () => setState(_clearWarning),
      onConfirm: _confirmWarning,
    );
  }

  void _confirmWarning() {
    final type = _warningType;
    final index = _warningProductIndex;
    if (type == null ||
        index == null ||
        index < 0 ||
        index >= _products.length) {
      return;
    }

    setState(() {
      switch (type) {
        case SellerProductWarningType.delete:
          final product = _products[index];
          _products = [
            for (var i = 0; i < _products.length; i++)
              if (i != index) _products[i],
          ];
          _deleteProductForPreview(product);
        case SellerProductWarningType.stopSelling:
          final product = _products[index];
          final nextProduct = product.copyWith(isSelling: false);
          _products = [
            for (var i = 0; i < _products.length; i++)
              if (i == index) nextProduct else _products[i],
          ];
          _setProductActiveForPreview(product, active: false, index: index);
      }
      _clearWarning();
    });
  }

  void _clearWarning() {
    _warningType = null;
    _warningProductIndex = null;
  }

  bool get _hasModalOverlay {
    return _warningType != null && _warningProductIndex != null;
  }

  void _fillDraft(SellerConsultProduct product) {
    _clearDraft();
    _selectedType = product.type;
    _topicEnabled = product.subjectEnabled;
    _situationEnabled = product.currentSituationEnabled;
    _resetTextControllerList(_topicControllers, product.topics);
    _resetTextControllerList(_extraQuestionControllers, product.questions);

    if (product.type == SellerProductType.time) {
      _timeNameController.text = product.name;
      _timeDescriptionController.text = product.description;
      _selectedTimeMinutes = {
        for (final option in product.options)
          if (option.minutes != null) option.minutes!,
      };
      _selectedContactMethods = const {'전화', '카톡'};
      for (final option in product.options) {
        if (option.minutes == null) continue;
        final i = _timeOptionIndex(option.minutes!);
        _priceControllers[i].text = option.price;
        _descriptionControllers[i].text = option.description;
      }
      return;
    }

    final option = product.options.firstOrNull;
    _questionNameController.text = product.name;
    _questionDescriptionController.text = product.description;
    _questionPriceController.text = option?.price ?? '';
    _maxQuestionController.text = option?.maxQuestionCount?.toString() ?? '';
  }

  void _clearDraft() {
    _editingProductIndex = null;
    _selectedType = SellerProductType.time;
    _topicEnabled = true;
    _situationEnabled = true;
    _selectedTimeMinutes = const <int>{};
    _selectedContactMethods = const <String>{};
    for (final controller in _priceControllers) {
      controller.clear();
    }
    for (final controller in _descriptionControllers) {
      controller.clear();
    }
    _timeNameController.clear();
    _timeDescriptionController.clear();
    _questionNameController.clear();
    _questionDescriptionController.clear();
    _questionPriceController.clear();
    _maxQuestionController.clear();
    _resetTextControllerList(_topicControllers, const ['']);
    _resetTextControllerList(_extraQuestionControllers, const ['']);
  }

  void _resetTextControllerList(
    List<TextEditingController> controllers,
    List<String> values,
  ) {
    for (final controller in controllers) {
      controller.dispose();
    }
    controllers
      ..clear()
      ..addAll(
        (values.isEmpty ? const <String>[] : values).map(
          (value) => TextEditingController(text: value),
        ),
      );
    if (identical(controllers, _topicControllers) && controllers.isEmpty) {
      controllers.add(TextEditingController());
    }
    if (identical(controllers, _extraQuestionControllers) &&
        controllers.isEmpty) {
      controllers.add(TextEditingController());
    }
  }

  Future<void> _saveProductForPreview(
    SellerConsultProduct product, {
    required int index,
  }) async {
    try {
      final saved = await _api.saveProduct(product);
      if (!mounted || index < 0 || index >= _products.length) {
        return;
      }
      setState(() {
        _products = [
          for (var i = 0; i < _products.length; i++)
            if (i == index) saved else _products[i],
        ];
      });
    } catch (error) {
      _showApiError('상담 상품 저장에 실패했어요.', error);
      await _reloadProducts();
    }
  }

  Future<void> _setProductActiveForPreview(
    SellerConsultProduct product, {
    required bool active,
    required int index,
  }) async {
    try {
      final saved = await _api.setProductActive(product, active);
      if (!mounted || index < 0 || index >= _products.length) {
        return;
      }
      setState(() {
        _products = [
          for (var i = 0; i < _products.length; i++)
            if (i == index) saved else _products[i],
        ];
      });
    } catch (error) {
      _showApiError('판매 상태 변경에 실패했어요.', error);
      await _reloadProducts();
    }
  }

  Future<void> _deleteProductForPreview(SellerConsultProduct product) async {
    try {
      await _api.deleteProduct(product);
    } catch (error) {
      _showApiError('상담 상품 삭제에 실패했어요.', error);
      await _reloadProducts();
    }
  }

  Future<void> _reloadProducts() async {
    try {
      final products = await _api.fetchProducts();
      if (mounted) setState(() => _products = products);
    } catch (error) {
      _showApiError('상품 목록을 다시 불러오지 못했어요.', error);
    }
  }

  void _showApiError(String message, Object error) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$message ${error.toString()}')));
  }
}
