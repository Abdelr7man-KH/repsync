import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:repsync/models/daily_logs.dart';
import 'package:repsync/models/food_log.dart';
import 'package:repsync/models/macro_intake.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/button/normal_button.dart';
import 'package:repsync/widget/button/simple_icon_button.dart';
import 'package:repsync/widget/card/card_widget.dart';
import 'package:repsync/widget/dialog/log_intake_dialogs/food_scanner_dialog.dart';
import 'package:repsync/widget/text/text_custom_styles.dart';

class MacrosEntryCard extends StatefulWidget {
  const MacrosEntryCard({super.key, required this.onAddLog});
  final void Function(MealType mealtype, FoodLog log) onAddLog;
  @override
  State<StatefulWidget> createState() => _MacrosEntryCardState();
}

class _MacrosEntryCardState extends State<MacrosEntryCard> {
  MealType _selectedMeal = MealType.dinner;
  final TextEditingController _foodNameController = TextEditingController();
  int _totalCalories = 0;
  final TextEditingController _proController = TextEditingController();
  final TextEditingController _carbController = TextEditingController();
  final TextEditingController _fatController = TextEditingController();
  final TextEditingController _fibController = TextEditingController();

  void _calculateCalories() {
    final int proteinCal = (int.tryParse(_proController.text) ?? 0) * 4;
    final int carbCal = (int.tryParse(_carbController.text) ?? 0) * 4;
    final int fatCal = (int.tryParse(_fatController.text) ?? 0) * 9;
    setState(() {
      _totalCalories = (proteinCal + carbCal + fatCal);
    });
  }

  Future<void> _openFoodScanner() async {
    final result = await FoodScannerSheet.show(context);
    if (result == null || !mounted) return;

    final MacroIntake macroIntake = MacroIntake(
      calories: result.calories,
      protein: result.protein,
      carbs: result.carbs,
      fat: result.fat,
      fibers: result.fiber,
    );
    final FoodLog log = FoodLog(
      name: result.name,
      macroIntake: macroIntake,
      timestamp: DateTime.fromMicrosecondsSinceEpoch(1),
    );
    widget.onAddLog(_selectedMeal, log);
    _clearInputs();
  }

  void _clearInputs() {
    setState(() {
      _totalCalories = 0;
      _foodNameController.clear();
      _proController.clear();
      _fatController.clear();
      _carbController.clear();
      _fibController.clear();
    });
  }

  void _onTap() {
    final int protein = (int.tryParse(_proController.text) ?? 0);
    final int carbs = (int.tryParse(_carbController.text) ?? 0);
    final int fat = (int.tryParse(_fatController.text) ?? 0);
    final int fibers = (int.tryParse(_fibController.text) ?? 0);
    final MacroIntake macroIntake = MacroIntake(
      calories: _totalCalories,
      protein: protein,
      carbs: carbs,
      fat: fat,
      fibers: fibers,
    );
    FoodLog log = FoodLog(
      name: _foodNameController.text,
      macroIntake: macroIntake,
      timestamp: DateTime.fromMicrosecondsSinceEpoch(1),
    );
    widget.onAddLog(_selectedMeal, log);
    _clearInputs();
  }

  @override
  void dispose() {
    _foodNameController.dispose();
    _proController.dispose();
    _carbController.dispose();
    _fatController.dispose();
    _fibController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CardWidget(
      height: 650,
      color: AppColors.cardBackground,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.restaurant_sharp,
                color: AppColors.contentColorNeon,
                size: 20,
              ),
              const SizedBox(
                width: 5,
              ),
              const TextHeader1(
                label: 'Log Entry',
                textSize: 20,
                textColor: Colors.white,
              ),
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          const TextHeader1(label: 'MEAL CATEGORY'),
          const SizedBox(
            height: 10,
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                ...MealType.values.map(
                  (value) => Padding(
                    padding: const EdgeInsets.only(
                      right: 5,
                    ),
                    child: _BuildMealCategoryButton(
                      label: value.name,
                      isSelected: value == _selectedMeal,
                      onTap: () => setState(() {
                        _selectedMeal = value;
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          const TextHeader1(label: 'FOOD NAME'),
          const SizedBox(
            height: 10,
          ),
          Row(
            children: [
              Expanded(
                child: _BuildFoodTextField(
                  controller: _foodNameController,
                ),
              ),
              const SizedBox(
                width: 5,
              ),
              SimpleIconButton(
                onTap: _openFoodScanner,
                icon: Icons.add_a_photo_outlined,
              ),
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          CardWidget(
            height: 70,
            color: const Color(0xFF14161A),
            child: Row(
              children: [
                const Icon(
                  Icons.local_fire_department,
                  size: 25,
                  color: AppColors.contentColorNeon,
                ),
                const SizedBox(
                  width: 5,
                ),
                const TextHeader1(
                  label: 'CALORIES',
                  textSize: 15,
                ),
                const Spacer(),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: _totalCalories.toString(),
                        style: const TextStyle(
                          color: AppColors.mainTextColor3,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              color: AppColors.mainTextColor3,
                              blurRadius: 5,
                            ),
                          ],
                        ),
                      ),
                      const TextSpan(
                        text: ' KCAL',
                        style: TextStyle(
                          color: AppColors.mainTextColor1,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          Row(
            children: [
              Expanded(
                child: _BuildNutritionDetail(
                  label: 'PROTEIN',
                  controller: _proController,
                  color: AppColors.proteinColor,
                  onChange: _calculateCalories,
                ),
              ),
              const SizedBox(
                width: 10,
              ),
              Expanded(
                child: _BuildNutritionDetail(
                  label: 'CARBS',
                  controller: _carbController,
                  color: AppColors.carbColor,
                  onChange: _calculateCalories,
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          Row(
            children: [
              Expanded(
                child: _BuildNutritionDetail(
                  label: 'FATS',
                  controller: _fatController,
                  color: AppColors.fatColor,
                  onChange: _calculateCalories,
                ),
              ),
              const SizedBox(
                width: 10,
              ),
              Expanded(
                child: _BuildNutritionDetail(
                  label: 'FIBER',
                  controller: _fibController,
                  color: AppColors.fiberColor,
                  onChange: _calculateCalories,
                ),
              ),
            ],
          ),
          const Spacer(),
          ConfirmButton(
            icon: Icons.add_circle_outline,
            textColor: const Color.fromARGB(255, 61, 59, 59),
            label: 'ADD ENTRY',
            onTap: _onTap,
          ),
        ],
      ),
    );
  }
}

class _BuildNutritionDetail extends StatefulWidget {
  const _BuildNutritionDetail({
    required this.label,
    required this.controller,
    required this.color,
    required this.onChange,
  });
  final String label;
  final TextEditingController controller;
  final Color color;
  final void Function() onChange;
  @override
  State<StatefulWidget> createState() => _BuildNutritionDetailState();
}

class _BuildNutritionDetailState extends State<_BuildNutritionDetail> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _focusNode.requestFocus(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 100,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            width: 1.5,
            color: _isFocused
                ? widget.color.withValues(alpha: 0.6)
                : Colors.transparent,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  TextHeader1(
                    label: widget.label,
                    textSize: 16,
                  ),
                  const Spacer(),
                  Icon(
                    Icons.circle,
                    size: 15,
                    color: widget.color,
                  ),
                ],
              ),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  SizedBox(
                    width: 50,
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focusNode,
                      onChanged: (value) => widget.onChange(),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      cursorColor: widget.color,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                        hintText: '0',
                        hintStyle: TextStyle(color: Color(0xFF4A4E58)),
                      ),
                    ),
                  ),
                  const Spacer(),
                  const TextHeader1(
                    label: 'GRAMS',
                    textSize: 16,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BuildFoodTextField extends StatefulWidget {
  final TextEditingController controller;

  const _BuildFoodTextField({
    required this.controller,
  });

  @override
  State<_BuildFoodTextField> createState() => _BuildFoodTextFieldState();
}

class _BuildFoodTextFieldState extends State<_BuildFoodTextField> {
  bool _showClearButton = false;
  ValueChanged<String>? onChanged;

  @override
  void initState() {
    super.initState();
    _showClearButton = widget.controller.text.isNotEmpty;
    widget.controller.addListener(_handleTextChange);
  }

  void _handleTextChange() {
    final hasText = widget.controller.text.isNotEmpty;
    if (hasText != _showClearButton) {
      setState(() {
        _showClearButton = hasText;
      });
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleTextChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const textMuted = Color(0xFFC4C9AC);
    const String hintText = 'Enter meal name...';
    return TextField(
      controller: widget.controller,
      onChanged: onChanged,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w500,
      ),
      cursorColor: const Color(0xFFC3F400),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          color: Color(0xFF636A79),
          fontSize: 18,
        ),
        filled: true,
        fillColor: Colors.black,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
        ),
        suffixIcon: _showClearButton
            ? IconButton(
                icon: const Icon(
                  Icons.backspace_outlined,
                  color: textMuted,
                  size: 20,
                ),
                onPressed: () {
                  widget.controller.clear();
                  if (onChanged != null) {
                    onChanged!('');
                  }
                },
              )
            : null,
      ),
    );
  }
}

class _BuildMealCategoryButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _BuildMealCategoryButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const neonAccent = AppColors.contentColorNeon;
    const activeText = Color(0xFF14161A);
    const inactiveText = AppColors.mainTextColor1;
    const inactiveBg = Color(0xFF22252B);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? neonAccent : inactiveBg,
          borderRadius: BorderRadius.circular(5),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: neonAccent.withValues(alpha: 0.35),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ]
              : [],
        ),
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            color: isSelected ? activeText : inactiveText,
            fontSize: 13,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}