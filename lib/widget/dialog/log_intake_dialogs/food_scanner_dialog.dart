import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/service/meal_scanner_service.dart';
import 'package:repsync/widget/button/normal_button.dart';
import 'package:repsync/widget/text/text_custom_styles.dart';

class ScannedMealResult {
  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final int fiber;

  const ScannedMealResult({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
  });
}

class FoodScannerSheet extends StatefulWidget {
  const FoodScannerSheet({super.key});

  static Future<ScannedMealResult?> show(BuildContext context) {
    return showModalBottomSheet<ScannedMealResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const FoodScannerSheet(),
    );
  }

  @override
  State<FoodScannerSheet> createState() => _FoodScannerSheetState();
}

class _FoodScannerSheetState extends State<FoodScannerSheet> {
  final MealScannerService _scanner = MealScannerService();
  final ImagePicker _picker = ImagePicker();
  final ValueNotifier<int> _summaryRevision = ValueNotifier<int>(0);

  File? _selectedImage;
  final List<_EditableFoodItem> _items = [];
  bool _isScanning = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _scanner.init();
  }

  @override
  void dispose() {
    _summaryRevision.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  void _notifyMacrosChanged() {
    _summaryRevision.value++;
  }

  Future<void> _pickAndAnalyze(ImageSource source) async {
    if (_isScanning) return;

    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 90);
      if (picked == null) return;

      final file = File(picked.path);

      setState(() {
        _selectedImage = file;
        _isScanning = true;
        _errorMessage = null;
      });

      final detected = await _scanner.analyzeMealPhoto(file);
      if (!mounted) return;

      setState(() {
        if (detected.isEmpty) {
          _errorMessage =
              'No food items detected in the latest photo. Try better lighting or add manually.';
        } else {
          _items.addAll(detected.map(_EditableFoodItem.fromScanned));
        }
        _isScanning = false;
      });
      _notifyMacrosChanged();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isScanning = false;
        _errorMessage = 'Scan failed: $e';
      });
    }
  }

  void _addNewEmptyItem() {
    setState(() {
      _errorMessage = null;
      _items.add(_EditableFoodItem.empty());
    });
    _notifyMacrosChanged();
  }

  void _removeItem(int index) {
    setState(() {
      final removed = _items.removeAt(index);
      removed.dispose();
    });
    _notifyMacrosChanged();
  }

  void _clearAllItems() {
    setState(() {
      for (final item in _items) {
        item.dispose();
      }
      _items.clear();
      _errorMessage = null;
    });
    _notifyMacrosChanged();
  }

  int get _totalCalories =>
      _items.fold(0, (sum, item) => sum + item.caloriesValue);
  int get _totalProtein =>
      _items.fold(0, (sum, item) => sum + item.proteinValue);
  int get _totalCarbs => _items.fold(0, (sum, item) => sum + item.carbsValue);
  int get _totalFat => _items.fold(0, (sum, item) => sum + item.fatValue);
  int get _totalFiber => _items.fold(0, (sum, item) => sum + item.fiberValue);

  void _onApply() {
    if (_items.isEmpty) {
      Navigator.of(context).pop();
      return;
    }

    final names = _items
        .map((item) {
          final rawName = item.nameController.text.trim();
          final label = rawName.isEmpty ? 'Food Item' : rawName;
          if (item.isCountable && item.countValue > 1) {
            return '${item.countValue}x $label';
          }
          return label;
        })
        .where((n) => n.isNotEmpty)
        .toList();

    Navigator.of(context).pop(
      ScannedMealResult(
        name: names.join(', '),
        calories: _totalCalories,
        protein: _totalProtein,
        carbs: _totalCarbs,
        fat: _totalFat,
        fiber: _totalFiber,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: Column(
          children: [
            // Top Sheet Drag Handle
            Container(
              width: 42,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF3A3E48),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // 1. Sheet Header
            Row(
              children: [
                const Icon(
                  Icons.document_scanner_outlined,
                  color: AppColors.contentColorNeon,
                  size: 22,
                ),
                const SizedBox(width: 8),
                const TextHeader1(
                  label: 'AI Meal Scanner',
                  textSize: 20,
                  textColor: Colors.white,
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.mainTextColor1,
                    size: 24,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // 2. Full-Height Scrollable Body
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Image Preview Box
                    RepaintBoundary(
                      child: Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFF23262E),
                            width: 1.2,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _selectedImage != null
                            ? Image.file(
                                _selectedImage!,
                                fit: BoxFit.cover,
                                cacheWidth: 800,
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.restaurant_menu_rounded,
                                    size: 46,
                                    color: AppColors.mainTextColor1,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Upload or capture a meal photo',
                                    style: TextStyle(
                                      color: AppColors.mainTextColor1,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Upload & Take Photo Buttons
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 46,
                            child: ElevatedButton.icon(
                              onPressed: _isScanning
                                  ? null
                                  : () => _pickAndAnalyze(ImageSource.gallery),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.contentColorNeon,
                                foregroundColor: const Color(0xFF14161A),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              icon: const Icon(
                                Icons.photo_library_outlined,
                                size: 18,
                              ),
                              label: const Text(
                                'UPLOAD PHOTO',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SizedBox(
                            height: 46,
                            child: OutlinedButton.icon(
                              onPressed: _isScanning
                                  ? null
                                  : () => _pickAndAnalyze(ImageSource.camera),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                                side: BorderSide(
                                  color: AppColors.contentColorNeon
                                      .withValues(alpha: 0.5),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              icon: const Icon(
                                Icons.camera_alt_outlined,
                                size: 18,
                                color: AppColors.contentColorNeon,
                              ),
                              label: const Text(
                                'TAKE PHOTO',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Live Total Macros Summary Bar
                    if (_items.isNotEmpty) ...[
                      RepaintBoundary(
                        child: ValueListenableBuilder<int>(
                          valueListenable: _summaryRevision,
                          builder: (_, __, ___) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF14161A),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.contentColorNeon
                                      .withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  _SummaryMacroChip(
                                    label: 'KCAL',
                                    value: '$_totalCalories',
                                    color: AppColors.contentColorNeon,
                                  ),
                                  _SummaryMacroChip(
                                    label: 'PRO',
                                    value: '${_totalProtein}g',
                                    color: AppColors.proteinColor,
                                  ),
                                  _SummaryMacroChip(
                                    label: 'CARB',
                                    value: '${_totalCarbs}g',
                                    color: AppColors.carbColor,
                                  ),
                                  _SummaryMacroChip(
                                    label: 'FAT',
                                    value: '${_totalFat}g',
                                    color: AppColors.fatColor,
                                  ),
                                  _SummaryMacroChip(
                                    label: 'FIB',
                                    value: '${_totalFiber}g',
                                    color: AppColors.fiberColor,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Detected Items Header + Clear + Add New Button
                    Row(
                      children: [
                        TextHeader1(
                          label: 'MEAL ITEMS (${_items.length})',
                          textSize: 13,
                        ),
                        const Spacer(),
                        if (_items.isNotEmpty) ...[
                          GestureDetector(
                            onTap: _isScanning ? null : _clearAllItems,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: const Color(0xFFFFB4AB)
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              child: const Text(
                                'CLEAR',
                                style: TextStyle(
                                  color: Color(0xFFFFB4AB),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        GestureDetector(
                          onTap: _isScanning ? null : _addNewEmptyItem,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: AppColors.contentColorNeon
                                    .withValues(alpha: 0.6),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.add_rounded,
                                  size: 15,
                                  color: AppColors.contentColorNeon,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'ADD ITEM',
                                  style: TextStyle(
                                    color: AppColors.contentColorNeon,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Scanning indicator banner
                    if (_isScanning) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.contentColorNeon
                                .withValues(alpha: 0.4),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: AppColors.contentColorNeon,
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Detecting food & calculating macros...',
                              style: TextStyle(
                                color: AppColors.mainTextColor1,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Non-blocking error notice if latest scan found nothing
                    if (_errorMessage != null && !_isScanning) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB4AB).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFFFB4AB),
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],

                    // Results List
                    _buildResultsArea(),
                  ],
                ),
              ),
            ),

            // 3. Pinned Bottom Apply Button
            if (_items.isNotEmpty && !_isScanning) ...[
              const SizedBox(height: 12),
              ConfirmButton(
                icon: Icons.check_circle_outline,
                textColor: const Color.fromARGB(255, 61, 59, 59),
                label: 'APPLY TO LOG',
                onTap: _onApply,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultsArea() {
    if (_items.isEmpty && !_isScanning) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'Take or upload a food photo to auto-fill nutrition,\nor tap "+ ADD ITEM" to add items manually.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.mainTextColor1,
            fontSize: 13,
            height: 1.45,
          ),
        ),
      );
    }

    return Column(
      children: List.generate(_items.length, (index) {
        final item = _items[index];
        return RepaintBoundary(
          key: ObjectKey(item),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _EditableFoodItemCard(
              item: item,
              onDelete: () => _removeItem(index),
              onMacrosChanged: _notifyMacrosChanged,
            ),
          ),
        );
      }),
    );
  }
}

class _EditableFoodItem {
  final TextEditingController nameController;
  final TextEditingController countController;
  final TextEditingController gramsController;
  final TextEditingController caloriesController;
  final TextEditingController proteinController;
  final TextEditingController carbsController;
  final TextEditingController fatController;
  final TextEditingController fiberController;

  final FocusNode countFocusNode = FocusNode();
  final FocusNode gramsFocusNode = FocusNode();
  final FocusNode caloriesFocusNode = FocusNode();
  final FocusNode proteinFocusNode = FocusNode();
  final FocusNode carbsFocusNode = FocusNode();
  final FocusNode fatFocusNode = FocusNode();
  final FocusNode fiberFocusNode = FocusNode();

  bool isCountable;
  final double gramsPerUnit;
  final double kcalPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final double fiberPer100g;
  final double? confidence;

  _EditableFoodItem({
    required this.nameController,
    required this.countController,
    required this.gramsController,
    required this.caloriesController,
    required this.proteinController,
    required this.carbsController,
    required this.fatController,
    required this.fiberController,
    required this.isCountable,
    required this.gramsPerUnit,
    required this.kcalPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    required this.fiberPer100g,
    this.confidence,
  });

  factory _EditableFoodItem.fromScanned(ScannedFoodItem item) {
    return _EditableFoodItem(
      nameController: TextEditingController(text: item.name),
      countController: TextEditingController(text: '${max(1, item.boxCount)}'),
      gramsController: TextEditingController(text: '${item.grams.round()}'),
      caloriesController:
          TextEditingController(text: '${item.calories.round()}'),
      proteinController: TextEditingController(text: '${item.protein.round()}'),
      carbsController: TextEditingController(text: '${item.carbs.round()}'),
      fatController: TextEditingController(text: '${item.fat.round()}'),
      fiberController: TextEditingController(text: '${item.fiber.round()}'),
      isCountable: item.portionMode == 'countable',
      gramsPerUnit: item.defaultGramsPerUnit > 0 ? item.defaultGramsPerUnit : 100,
      kcalPer100g: item.kcalPer100g,
      proteinPer100g: item.proteinPer100g,
      carbsPer100g: item.carbsPer100g,
      fatPer100g: item.fatPer100g,
      fiberPer100g: item.fiberPer100g,
      confidence: item.maxConfidence,
    );
  }

  factory _EditableFoodItem.empty() {
    return _EditableFoodItem(
      nameController: TextEditingController(),
      countController: TextEditingController(text: '1'),
      gramsController: TextEditingController(text: '100'),
      caloriesController: TextEditingController(text: '0'),
      proteinController: TextEditingController(text: '0'),
      carbsController: TextEditingController(text: '0'),
      fatController: TextEditingController(text: '0'),
      fiberController: TextEditingController(text: '0'),
      isCountable: false,
      gramsPerUnit: 100,
      kcalPer100g: 0,
      proteinPer100g: 0,
      carbsPer100g: 0,
      fatPer100g: 0,
      fiberPer100g: 0,
      confidence: null,
    );
  }

  int get countValue => max(1, int.tryParse(countController.text) ?? 1);
  double get gramsValue => double.tryParse(gramsController.text) ?? 0;
  int get caloriesValue => int.tryParse(caloriesController.text) ?? 0;
  int get proteinValue => int.tryParse(proteinController.text) ?? 0;
  int get carbsValue => int.tryParse(carbsController.text) ?? 0;
  int get fatValue => int.tryParse(fatController.text) ?? 0;
  int get fiberValue => int.tryParse(fiberController.text) ?? 0;

  bool get hasDbRates =>
      kcalPer100g > 0 ||
      proteinPer100g > 0 ||
      carbsPer100g > 0 ||
      fatPer100g > 0;

  void scaleFromGrams(double newGrams) {
    if (!hasDbRates) return;
    final factor = newGrams / 100.0;
    caloriesController.text = (kcalPer100g * factor).round().toString();
    proteinController.text = (proteinPer100g * factor).round().toString();
    carbsController.text = (carbsPer100g * factor).round().toString();
    fatController.text = (fatPer100g * factor).round().toString();
    fiberController.text = (fiberPer100g * factor).round().toString();
  }

  void scaleFromCalories(double newKcal) {
    if (kcalPer100g > 0) {
      final newGrams = (newKcal / kcalPer100g) * 100.0;
      gramsController.text = newGrams.round().toString();
      final factor = newGrams / 100.0;
      proteinController.text = (proteinPer100g * factor).round().toString();
      carbsController.text = (carbsPer100g * factor).round().toString();
      fatController.text = (fatPer100g * factor).round().toString();
      fiberController.text = (fiberPer100g * factor).round().toString();
      return;
    }

    final currentMacroKcal =
        (proteinValue * 4) + (carbsValue * 4) + (fatValue * 9);
    if (currentMacroKcal > 0) {
      final ratio = newKcal / currentMacroKcal;
      proteinController.text = (proteinValue * ratio).round().toString();
      carbsController.text = (carbsValue * ratio).round().toString();
      fatController.text = (fatValue * ratio).round().toString();
      fiberController.text = (fiberValue * ratio).round().toString();
    }
  }

  void updateCount(int newCount) {
    final safeCount = max(1, newCount);
    countController.text = safeCount.toString();
    final newGrams = safeCount * gramsPerUnit;
    gramsController.text = newGrams.round().toString();
    scaleFromGrams(newGrams);
  }

  void recalculateCaloriesFromMacros() {
    final kcal = (proteinValue * 4) + (carbsValue * 4) + (fatValue * 9);
    caloriesController.text = kcal.toString();
  }

  void dispose() {
    nameController.dispose();
    countController.dispose();
    gramsController.dispose();
    caloriesController.dispose();
    proteinController.dispose();
    carbsController.dispose();
    fatController.dispose();
    fiberController.dispose();
    countFocusNode.dispose();
    gramsFocusNode.dispose();
    caloriesFocusNode.dispose();
    proteinFocusNode.dispose();
    carbsFocusNode.dispose();
    fatFocusNode.dispose();
    fiberFocusNode.dispose();
  }
}

class _EditableFoodItemCard extends StatelessWidget {
  const _EditableFoodItemCard({
    required this.item,
    required this.onDelete,
    required this.onMacrosChanged,
  });

  final _EditableFoodItem item;
  final VoidCallback onDelete;
  final VoidCallback onMacrosChanged;

  @override
  Widget build(BuildContext context) {
    return StatefulBuilder(
      builder: (context, setCardState) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF14161A),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF23262E)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row 1: Editable Food Name + Countable Toggle + Delete
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: item.nameController,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                      cursorColor: AppColors.contentColorNeon,
                      decoration: InputDecoration(
                        hintText: 'Food name...',
                        hintStyle: const TextStyle(
                          color: Color(0xFF636A79),
                          fontSize: 14,
                        ),
                        isDense: true,
                        filled: true,
                        fillColor: Colors.black,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Toggle Countable Mode
                  GestureDetector(
                    onTap: () {
                      setCardState(() {
                        item.isCountable = !item.isCountable;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: item.isCountable
                            ? AppColors.contentColorNeon.withValues(alpha: 0.16)
                            : Colors.black,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: item.isCountable
                              ? AppColors.contentColorNeon
                              : const Color(0xFF23262E),
                        ),
                      ),
                      child: Text(
                        'PCS',
                        style: TextStyle(
                          color: item.isCountable
                              ? AppColors.contentColorNeon
                              : AppColors.mainTextColor1,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Delete Item Button
                  GestureDetector(
                    onTap: onDelete,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFFFB4AB),
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),

              if (item.confidence != null) ...[
                const SizedBox(height: 5),
                Text(
                  '${item.isCountable ? 'Countable' : 'Plated'} • ${(item.confidence! * 100).round()}% AI confidence',
                  style: const TextStyle(
                    color: AppColors.mainTextColor1,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 10),

              // Row 2: Count (if countable) + Weight (grams) + Calories
              Row(
                children: [
                  if (item.isCountable) ...[
                    Expanded(
                      flex: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'COUNT',
                              style: TextStyle(
                                color: AppColors.mainTextColor1,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _MiniStepBtn(
                                  icon: Icons.remove,
                                  onTap: () {
                                    item.updateCount(item.countValue - 1);
                                    onMacrosChanged();
                                  },
                                ),
                                SizedBox(
                                  width: 30,
                                  child: EditableText(
                                    controller: item.countController,
                                    focusNode: item.countFocusNode,
                                    textAlign: TextAlign.center,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(3),
                                    ],
                                    onChanged: (val) {
                                      final parsed = int.tryParse(val);
                                      if (parsed != null && parsed > 0) {
                                        final newGrams =
                                            parsed * item.gramsPerUnit;
                                        item.gramsController.text =
                                            newGrams.round().toString();
                                        item.scaleFromGrams(newGrams);
                                      }
                                      onMacrosChanged();
                                    },
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    cursorColor: AppColors.contentColorNeon,
                                    backgroundCursorColor:
                                        const Color(0xFF4A4E58),
                                  ),
                                ),
                                _MiniStepBtn(
                                  icon: Icons.add,
                                  onTap: () {
                                    item.updateCount(item.countValue + 1);
                                    onMacrosChanged();
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],

                  // Weight (Grams)
                  Expanded(
                    flex: 3,
                    child: _CompactMetricField(
                      label: 'WEIGHT (G)',
                      controller: item.gramsController,
                      focusNode: item.gramsFocusNode,
                      accentColor: Colors.white,
                      onChanged: (val) {
                        final parsed = double.tryParse(val);
                        if (parsed != null && parsed >= 0) {
                          item.scaleFromGrams(parsed);
                        }
                        onMacrosChanged();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Calories (Kcal)
                  Expanded(
                    flex: 3,
                    child: _CompactMetricField(
                      label: 'KCAL',
                      controller: item.caloriesController,
                      focusNode: item.caloriesFocusNode,
                      accentColor: AppColors.contentColorNeon,
                      onChanged: (val) {
                        final parsed = double.tryParse(val) ?? 0.0;
                        if (parsed >= 0) {
                          item.scaleFromCalories(parsed);
                        }
                        onMacrosChanged();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Row 3: Protein / Carbs / Fats / Fiber
              Row(
                children: [
                  Expanded(
                    child: _CompactMetricField(
                      label: 'PRO (G)',
                      controller: item.proteinController,
                      focusNode: item.proteinFocusNode,
                      accentColor: AppColors.proteinColor,
                      onChanged: (_) {
                        item.recalculateCaloriesFromMacros();
                        onMacrosChanged();
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _CompactMetricField(
                      label: 'CARB (G)',
                      controller: item.carbsController,
                      focusNode: item.carbsFocusNode,
                      accentColor: AppColors.carbColor,
                      onChanged: (_) {
                        item.recalculateCaloriesFromMacros();
                        onMacrosChanged();
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _CompactMetricField(
                      label: 'FAT (G)',
                      controller: item.fatController,
                      focusNode: item.fatFocusNode,
                      accentColor: AppColors.fatColor,
                      onChanged: (_) {
                        item.recalculateCaloriesFromMacros();
                        onMacrosChanged();
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _CompactMetricField(
                      label: 'FIB (G)',
                      controller: item.fiberController,
                      focusNode: item.fiberFocusNode,
                      accentColor: AppColors.fiberColor,
                      onChanged: (_) => onMacrosChanged(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CompactMetricField extends StatelessWidget {
  const _CompactMetricField({
    required this.label,
    required this.controller,
    required this.focusNode,
    required this.accentColor,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final Color accentColor;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: focusNode.requestFocus,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.mainTextColor1,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Icon(Icons.circle, size: 7, color: accentColor),
              ],
            ),
            const SizedBox(height: 3),
            Stack(
              alignment: Alignment.centerLeft,
              children: [
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (_, value, __) {
                    if (value.text.isNotEmpty) return const SizedBox.shrink();
                    return const IgnorePointer(
                      child: Text(
                        '0',
                        style: TextStyle(
                          color: Color(0xFF4A4E58),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    );
                  },
                ),
                EditableText(
                  controller: controller,
                  focusNode: focusNode,
                  onChanged: onChanged,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  cursorColor: accentColor,
                  backgroundCursorColor: const Color(0xFF4A4E58),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStepBtn extends StatelessWidget {
  const _MiniStepBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(icon, size: 14, color: AppColors.contentColorNeon),
      ),
    );
  }
}

class _SummaryMacroChip extends StatelessWidget {
  const _SummaryMacroChip({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}