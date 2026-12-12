import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:repsync/providers/log_provider.dart';
import 'package:repsync/providers/user_provider.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/card/card_widget.dart';
import 'package:repsync/widget/chart/pacing_bar.dart';
import 'package:repsync/widget/text/text_custom_styles.dart';

class MacronutrientCard extends StatelessWidget {
  const MacronutrientCard({super.key});

  @override
  Widget build(BuildContext context) {
    final logProvider = context.watch<LogProvider>();
final target = context.watch<UserProvider>().userArgs?.nutritionTarget;
final int targetProtein = target?.totalProteinIntake.round() ?? 150;
final int targetFat = target?.totalFatsIntake.round() ?? 65;
final int targetCarbs = target?.totalCarbsIntake.round() ?? 200;
final int targetFiber = target?.totalFiberIntake.round() ?? 30;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _BuildMacronutrientCard(
                label: 'PROTEIN',
                color: AppColors.proteinColor,
                consumed: logProvider.totalProtein,
                target: targetProtein,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _BuildMacronutrientCard(
                label: 'FATS',
                color: AppColors.fatColor,
                consumed: logProvider.totalFat,
                target: targetFat,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _BuildMacronutrientCard(
                label: 'CARBS',
                color: AppColors.carbColor,
                consumed: logProvider.totalCarbs,
                target: targetCarbs,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _BuildMacronutrientCard(
                label: 'FIBER',
                color: AppColors.fiberColor,
                consumed: logProvider.totalFiber,
                target: targetFiber,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BuildMacronutrientCard extends StatelessWidget {
  const _BuildMacronutrientCard({
    required this.label,
    required this.color,
    required this.consumed,
    required this.target,
  });
  final String label;
  final Color color;
  final int consumed;
  final int target;

  int _calculatePercentage() {
    final double progress =
        target > 0 ? (consumed / target).clamp(0.0, 1.0) : 0.0;
    return (progress * 100).round();
  }

  @override
  Widget build(BuildContext context) {
    return CardWidget(
      height: 150,
      color: AppColors.cardBackground,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextHeader1(label: label, textColor: color),
              TextHeader1(label: '${_calculatePercentage()}%', textColor: color),
            ],
          ),
          PacingBar(consumed: consumed, target: target, barColor: color),
        ],
      ),
    );
  }
}