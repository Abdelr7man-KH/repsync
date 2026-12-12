import 'package:repsync/models/food_log.dart';
import 'package:repsync/models/macro_intake.dart';

enum MealType { breakfast, lunch, dinner, snack }

class DailyLog {
  final Map<MealType, List<FoodLog>> meals;
   DailyLog({Map<MealType, List<FoodLog>>? meals}): meals = meals?? {};

MacroIntake get totalIntake {
    return meals.values
        .expand((foodList) => foodList) // Flattens all lists into individual FoodLogs
        .fold<MacroIntake>(
          const MacroIntake(),
          (total, meal) => total + meal.macroIntake,
        );
  }

  int get totalCalories => totalIntake.calories;
  int get totalProtein => totalIntake.protein;
  int get totalFat => totalIntake.fat;
  int get totalCarbs => totalIntake.carbs;
  int get totalEntriesCount {
  return meals.values.fold<int>(
    0,
    (sum, foodList) => sum + foodList.length,
  );
}
}
