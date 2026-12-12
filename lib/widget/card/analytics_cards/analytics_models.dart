import 'package:flutter/material.dart';
import 'package:repsync/resources/colors/appcolors.dart';

enum AnalyticsTab { nutrition, bodyweight }

enum NutritionMetric {
  calories('Calories', 'kcal', Icons.local_fire_department_rounded),
  protein('Protein', 'g', Icons.fitness_center_rounded),
  carbs('Carbs', 'g', Icons.bolt_rounded),
  fats('Fats', 'g', Icons.water_drop_rounded),
  fibers('Fibers', 'g', Icons.eco_rounded);

  const NutritionMetric(this.label, this.unit, this.icon);
  final String label;
  final String unit;
  final IconData icon;

  Color get accentColor {
    switch (this) {
      case NutritionMetric.calories:
        return AppColors.contentColorNeon;
      case NutritionMetric.protein:
        return AppColors.proteinColor;
      case NutritionMetric.carbs:
        return AppColors.carbColor;
      case NutritionMetric.fats:
        return AppColors.fatColor;
      case NutritionMetric.fibers:
        return AppColors.fiberColor;
    }
  }
}

class DailyMetricPoint {
  final DateTime date;
  final double value;
  final bool hasData;

  const DailyMetricPoint({
    required this.date,
    required this.value,
    required this.hasData,
  });
}