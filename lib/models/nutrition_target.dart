import 'package:flutter/material.dart';

const deficit = 500;
const surplus = 300;

enum Gender { male, female }

enum FitnessGoal {
  cutting(
    label: 'Cutting',
    calorieAdjustment: -deficit,
    expectedGain: -0.5,
    minTolerance: 0.80,
    maxTolerance: 1.05,
  ),
  maintaining(
    label: 'Maintaining',
    calorieAdjustment: 0,
    expectedGain: 0,
    minTolerance: 0.85,
    maxTolerance: 1.10,
  ),
  bulking(
    label: 'Bulking',
    calorieAdjustment: surplus,
    expectedGain: 0.5,
    minTolerance: 0.90,
    maxTolerance: 1.15,
  );

  final String label;
  final int calorieAdjustment;
  final double expectedGain;
  final double minTolerance;
  final double maxTolerance;

  const FitnessGoal({
    required this.label,
    required this.calorieAdjustment,
    required this.expectedGain,
    required this.minTolerance,
    required this.maxTolerance,
  });

  static FitnessGoal fromWeights({
    required double currentWeight,
    required double targetWeight,
  }) {
    final double diff = targetWeight - currentWeight;
    if (diff < -0.05) return FitnessGoal.cutting;
    if (diff > 0.05) return FitnessGoal.bulking;
    return FitnessGoal.maintaining;
  }
}

enum ActivityLevel {
  sedentary(
    multiplier: 1.2,
    title: 'Sedentary',
    shortDescription: 'Little or no exercise',
    detailedDescription: 'Desk job, mostly sitting, under 5,000 steps per day.',
    icon: Icons.airline_seat_recline_normal,
  ),
  lightlyActive(
    multiplier: 1.375,
    title: 'Lightly Active',
    shortDescription: '1-3 days/week of light exercise',
    detailedDescription:
        'Desk job with daily walks (7k-10k steps) or light gym sessions a few times a week.',
    icon: Icons.directions_walk,
  ),
  moderatelyActive(
    multiplier: 1.55,
    title: 'Moderately Active',
    shortDescription: '3-5 days/week of moderate exercise',
    detailedDescription:
        'Lifting or cardio 3-5 days/week, or a job on your feet (e.g., teacher, retail, nurse).',
    icon: Icons.fitness_center,
  ),
  veryActive(
    multiplier: 1.725,
    title: 'Very Active',
    shortDescription: '6-7 days/week of hard exercise',
    detailedDescription:
        'Intense training most days, or a physically active job (e.g., trainer, carpenter) plus workouts.',
    icon: Icons.directions_run,
  ),
  extraActive(
    multiplier: 1.9,
    title: 'Extremely Active',
    shortDescription: 'Heavy labor and daily workouts',
    detailedDescription:
        'Heavy manual labor job (roofing, construction) PLUS daily training, or competitive endurance athlete.',
    icon: Icons.electric_bolt_sharp,
  );

  final double multiplier;
  final String title;
  final String shortDescription;
  final String detailedDescription;
  final IconData icon;

  const ActivityLevel({
    required this.multiplier,
    required this.title,
    required this.shortDescription,
    required this.detailedDescription,
    required this.icon,
  });
}

class DailyNutritionTarget {
  final double weight;
  final double height;
  final int age;
  final Gender gender;
  final double activityLevel;
  final FitnessGoal goal;

  const DailyNutritionTarget({
    required this.weight,
    required this.height,
    required this.age,
    required this.gender,
    required this.activityLevel,
    required this.goal,
  });

  bool get isLoss => goal == FitnessGoal.cutting;

  double get totalCaloriesIntake {
    // Maintenance TDEE (Kcal)
    double bmrEquation = (10 * weight) + (6.25 * height) - (5 * age);
    double tdeeEquation = gender == Gender.male
        ? (bmrEquation + 5) * activityLevel
        : (bmrEquation - 161) * activityLevel;
    return tdeeEquation;
  }

  int get totalProteinIntake => (weight * 2.0).round(); // Grams
  int get totalProteinCalories => totalProteinIntake * 4; // Kcal

  int get totalFatsIntake {
    // Grams
    double fatCalories = targetCalories * 0.30;
    return (fatCalories / 9).round();
  }

  int get totalFatsCalories => totalFatsIntake * 9; // Kcal

  int get totalFiberIntake => ((targetCalories / 1000) * 14).round(); // Grams
  int get totalCarbsIntake => (totalCarbCalories / 4).round(); // Grams
  int get totalCarbCalories =>
      targetCalories - (totalProteinCalories + totalFatsCalories); // Kcal

  int get targetCalories =>
      (totalCaloriesIntake + goal.calorieAdjustment).round(); // Kcal
}