import 'package:flutter/material.dart';
import 'package:repsync/database/repsync_database.dart';
import 'package:repsync/models/daily_logs.dart';
import 'package:repsync/models/food_log.dart';

class LogProvider extends ChangeNotifier {
String? _uid;
  DateTime _minDate = DateUtils.dateOnly(DateTime.now());
  DateTime _selectedDate = DateTime.now();
  DailyLog _todayLog = DailyLog();
  bool _isLoading = false;

  DateTime get minDate => _minDate;
  DateTime get selectedDate => _selectedDate;
  DailyLog get todayLog => _todayLog;
  bool get isLoading => _isLoading;

  /// True only if selectedDate is strictly after the account creation date
  bool get canGoPrevious {
    final selected = DateUtils.dateOnly(_selectedDate);
    return selected.isAfter(_minDate);
  }

  /// True only if selectedDate is strictly before today
  bool get canGoNext {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = DateUtils.dateOnly(_selectedDate);
    return selected.isBefore(today);
  }

  Iterable<FoodLog> get _allLogs =>
      _todayLog.meals.values.expand((mealList) => mealList);

  int get totalCalories =>
      _allLogs.fold(0, (sum, item) => sum + item.macroIntake.calories.round());

  int get totalProtein =>
      _allLogs.fold(0, (sum, item) => sum + item.macroIntake.protein.round());

  int get totalFat =>
      _allLogs.fold(0, (sum, item) => sum + item.macroIntake.fat.round());

  int get totalCarbs =>
      _allLogs.fold(0, (sum, item) => sum + item.macroIntake.carbs.round());

  int get totalFiber =>
      _allLogs.fold(0, (sum, item) => sum + item.macroIntake.fibers.round());

  /// Loads logs from SQLite for a given user and date
Future<void> loadLogs(
    String uid, {
    DateTime? date,
    DateTime? accountCreatedAt,
  }) async {
    _uid = uid;
    if (accountCreatedAt != null) {
      _minDate = DateUtils.dateOnly(accountCreatedAt);
    }
    if (date != null) {
      _selectedDate = date;
    }

    _isLoading = true;
    notifyListeners();

    _todayLog = await RepsyncDatabase.instance.getDailyLog(
      userId: uid,
      date: _selectedDate,
    );

    _isLoading = false;
    notifyListeners();
  }

  /// Jump to any date between account creation date and today
  Future<void> changeDate(DateTime newDate) async {
    if (_uid == null) return;

    final today = DateUtils.dateOnly(DateTime.now());
    final target = DateUtils.dateOnly(newDate);

    if (target.isBefore(_minDate) || target.isAfter(today)) return;

    await loadLogs(_uid!, date: newDate);
  }

  Future<void> previousDay() async {
    if (!canGoPrevious) return;
    await changeDate(_selectedDate.subtract(const Duration(days: 1)));
  }

  Future<void> nextDay() async {
    if (!canGoNext) return;
    await changeDate(_selectedDate.add(const Duration(days: 1)));
  }

  /// Saves a FoodLog specifically under `_selectedDate`
  Future<void> addLog(MealType meal, FoodLog foodLog) async {
    if (_uid == null) return;

    final now = DateTime.now();
    final alignedTimestamp = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      now.hour,
      now.minute,
      now.second,
    );

    final logForSelectedDate = FoodLog(
      id: foodLog.id,
      name: foodLog.name,
      macroIntake: foodLog.macroIntake,
      timestamp: alignedTimestamp,
    );

    final savedLog = await RepsyncDatabase.instance.insertFoodLog(
      userId: _uid!,
      date: _selectedDate,
      mealType: meal,
      log: logForSelectedDate,
    );

    _todayLog.meals.putIfAbsent(meal, () => []).add(savedLog);
    notifyListeners();
  }

  /// Deletes a FoodLog from SQLite and updates RAM immediately
  Future<void> deleteLog(MealType meal, FoodLog foodLog) async {
    if (foodLog.id != null) {
      await RepsyncDatabase.instance.deleteFoodLog(foodLog.id!);
    }

    _todayLog.meals[meal]?.remove(foodLog);
    notifyListeners();
  }
  Future<void> clearAllLogs(String uid, {DateTime? accountCreatedAt}) async {
    await loadLogs(uid, accountCreatedAt: accountCreatedAt);
  }

  void clear() {
    _uid = null;
    _selectedDate = DateTime.now();
    _todayLog = DailyLog();
    notifyListeners();
  }
}