import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:intl/intl.dart';
import 'package:repsync/database/repsync_database.dart';
import 'package:repsync/models/body_mass_index.dart';
import 'package:repsync/models/nutrition_target.dart';

class UserDetailsArgs {
  final DailyNutritionTarget nutritionTarget;
  final double currentBMI;
  final double targetBMI;

  UserDetailsArgs({
    required this.nutritionTarget,
    required this.currentBMI,
    required this.targetBMI,
  });
}

class UserProvider extends ChangeNotifier {
  GoogleSignInAccount? _googleAccount;
  String? _uid;
  UserDetailsArgs? _userArgs;
  DateTime _createdAt = DateTime.now();

  double _startWeight = 0;
  double _targetWeight = 0;
  int _streak = 0;
  int _bestStreak = 0;
  String? _lastStreakDate;
  String? _lastWeighIn;

  GoogleSignInAccount? get googleAccount => _googleAccount;
  String? get uid => _uid ?? _googleAccount?.id;
  UserDetailsArgs? get userArgs => _userArgs;
  DateTime get createdAt => _createdAt;

  double get startWeight => _startWeight;
  double get currentWeight => _userArgs?.nutritionTarget.weight ?? 0;
  double get targetWeight => _targetWeight;
  FitnessGoal get goal =>
      _userArgs?.nutritionTarget.goal ??
      FitnessGoal.fromWeights(
        currentWeight: currentWeight,
        targetWeight: _targetWeight,
      );
  int get streak => _streak;
  int get bestStreak => _bestStreak;
  String? get lastWeighIn => _lastWeighIn;

  void setGoogleAccount(GoogleSignInAccount account, {String? firebaseUid}) {
    _googleAccount = account;
    _uid = firebaseUid ?? account.id;
    notifyListeners();
  }

  void loadProfileFromMap(Map<String, dynamic> row) {
    _uid = (row['uid'] as String?) ?? _uid;
    final double currentWeight = (row['current_weight'] as num).toDouble();
    final double targetWeight = (row['target_weight'] as num).toDouble();

    _startWeight = (row['start_weight'] as num?)?.toDouble() ?? currentWeight;
    _targetWeight = targetWeight;
    _streak = (row['streak'] as num?)?.toInt() ?? 0;
    _bestStreak = (row['best_streak'] as num?)?.toInt() ?? 0;
    _lastStreakDate = row['last_streak_date'] as String?;
    _lastWeighIn = row['last_weigh_in'] as String?;

    if (row['created_at'] != null) {
      _createdAt = DateTime.parse(row['created_at'] as String);
    } else {
      _createdAt = DateTime.now();
    }

    final target = DailyNutritionTarget(
      activityLevel: (row['activity_level'] as num).toDouble(),
      height: (row['height'] as num).toDouble(),
      weight: currentWeight,
      age: (row['age'] as num).toInt(),
      gender: row['gender'] == 'M' ? Gender.male : Gender.female,
      goal: FitnessGoal.fromWeights(
        currentWeight: currentWeight,
        targetWeight: targetWeight,
      ),
    );

    _userArgs = UserDetailsArgs(
      nutritionTarget: target,
      currentBMI: (row['current_bmi'] as num).toDouble(),
      targetBMI: (row['target_bmi'] as num).toDouble(),
    );
    notifyListeners();
  }

  Future<bool> loadProfile(String userId) async {
    final row = await RepsyncDatabase.instance.getUserProfile(userId);
    if (row == null) return false;
    loadProfileFromMap(row);
    return true;
  }

  void setUserDetails(
    UserDetailsArgs args, {
    DateTime? createdAt,
    double? startWeight,
    double? targetWeight,
  }) {
    _userArgs = args;
    if (createdAt != null) _createdAt = createdAt;
    if (startWeight != null) _startWeight = startWeight;
    if (targetWeight != null) _targetWeight = targetWeight;
    notifyListeners();
  }

  /// Updates current weight by `delta` (e.g. +0.1 or -0.1 kg) and persists to SQLite
  Future<void> adjustWeight(double delta) async {
    final userId = uid;
    final currentArgs = _userArgs;
    if (userId == null || currentArgs == null) return;

    final oldTarget = currentArgs.nutritionTarget;
    final newWeight = double.parse(
      (oldTarget.weight + delta).clamp(30.0, 300.0).toStringAsFixed(1),
    );

    final updatedTarget = DailyNutritionTarget(
      activityLevel: oldTarget.activityLevel,
      height: oldTarget.height,
      weight: newWeight,
      age: oldTarget.age,
      gender: oldTarget.gender,
      goal: FitnessGoal.fromWeights(
        currentWeight: newWeight,
        targetWeight: _targetWeight,
      ),
    );

    final newBmi = BodyMassIndex(
      height: oldTarget.height.round(),
      weight: newWeight,
    ).bmiValue;

    final timestamp = DateFormat('MMM d, hh:mm a').format(DateTime.now());

    _userArgs = UserDetailsArgs(
      nutritionTarget: updatedTarget,
      currentBMI: newBmi,
      targetBMI: currentArgs.targetBMI,
    );
    _lastWeighIn = timestamp;
    notifyListeners();

    await RepsyncDatabase.instance.updateUserWeight(
      uid: userId,
      currentWeight: newWeight,
      currentBmi: newBmi,
      lastWeighIn: timestamp,
    );
    await RepsyncDatabase.instance.upsertWeightLog(
      userId: userId,
      date: DateTime.now(),
      weight: newWeight,
    );
  }

  /// Updates target weight, recalculates calories/macros & target BMI,
  /// and resets phase startWeight if the FitnessGoal phase changed.
  Future<void> updateTargetWeight(double newTargetWeight) async {
    final userId = uid;
    final currentArgs = _userArgs;
    if (userId == null || currentArgs == null) return;

    final oldTarget = currentArgs.nutritionTarget;
    final sanitizedTarget = double.parse(
      newTargetWeight.clamp(30.0, 300.0).toStringAsFixed(1),
    );

    final oldGoal = oldTarget.goal;
    final newGoal = FitnessGoal.fromWeights(
      currentWeight: oldTarget.weight,
      targetWeight: sanitizedTarget,
    );

    final updatedTarget = DailyNutritionTarget(
      activityLevel: oldTarget.activityLevel,
      height: oldTarget.height,
      weight: oldTarget.weight,
      age: oldTarget.age,
      gender: oldTarget.gender,
      goal: newGoal,
    );

    final newTargetBmi = BodyMassIndex(
      height: oldTarget.height.round(),
      weight: sanitizedTarget,
    ).bmiValue;

    // Reset phase baseline weight when switching between Cut / Maintain / Bulk
    if (oldGoal != newGoal) {
      _startWeight = oldTarget.weight;
    }

    _targetWeight = sanitizedTarget;
    _userArgs = UserDetailsArgs(
      nutritionTarget: updatedTarget,
      currentBMI: currentArgs.currentBMI,
      targetBMI: newTargetBmi,
    );
    notifyListeners();

    await RepsyncDatabase.instance.updateUserTargetWeight(
      uid: userId,
      startWeight: _startWeight,
      targetWeight: sanitizedTarget,
      targetBmi: newTargetBmi,
      targetCalories: updatedTarget.totalCaloriesIntake,
      targetProtein: updatedTarget.totalProteinIntake,
      targetCarbs: updatedTarget.totalCarbsIntake,
      targetFat: updatedTarget.totalFatsIntake,
      targetFiber: updatedTarget.totalFiberIntake,
    );
  }

  /// Evaluates daily calorie adherence based on the user's FitnessGoal tolerance
  Future<void> evaluateDailyStreak({
    required DateTime date,
    required int consumedCalories,
  }) async {
    final userId = uid;
    final target = _userArgs?.nutritionTarget;
    final targetCalories = target?.targetCalories ?? 0;
    if (userId == null || target == null || targetCalories <= 0) return;

    final dateKey = DateFormat('yyyy-MM-dd').format(date);
    final double ratio = consumedCalories / targetCalories;
    final bool isWithinGoal =
        ratio >= target.goal.minTolerance && ratio <= target.goal.maxTolerance;

    if (isWithinGoal && _lastStreakDate != dateKey) {
      _streak += 1;
      _bestStreak = max(_bestStreak, _streak);
      _lastStreakDate = dateKey;
      notifyListeners();

      await RepsyncDatabase.instance.updateUserStreak(
        uid: userId,
        streak: _streak,
        bestStreak: _bestStreak,
        lastStreakDate: _lastStreakDate,
      );
    } else if (!isWithinGoal && _lastStreakDate == dateKey) {
      _streak = max(0, _streak - 1);
      _lastStreakDate = null;
      notifyListeners();

      await RepsyncDatabase.instance.updateUserStreak(
        uid: userId,
        streak: _streak,
        bestStreak: _bestStreak,
        lastStreakDate: _lastStreakDate,
      );
    }
  }

bool get isLoggedIn => _uid != null && _userArgs != null;

  void restoreOfflineSession({
    required String firebaseUid,
    required Map<String, dynamic> profileMap,
  }) {
    _uid = firebaseUid;
    loadProfileFromMap(profileMap);
    notifyListeners();
  }
  Future<void> resetAllLogs() async {
    final userId = uid;
    if (userId == null) return;

    _streak = 0;
    _bestStreak = 0;
    _lastStreakDate = null;
    _startWeight = currentWeight;
    notifyListeners();

    await RepsyncDatabase.instance.deleteAllUserLogs(
      uid: userId,
      currentWeight: currentWeight,
    );
  }

  Future<void> clearSession({bool notify = true}) async {
    await FirebaseAuth.instance.signOut();
    _googleAccount = null;
    _uid = null;
    _userArgs = null;
    _startWeight = 0;
    _targetWeight = 0;
    _streak = 0;
    _bestStreak = 0;
    _lastStreakDate = null;
    _lastWeighIn = null;
    if (notify) notifyListeners();
  }

  /// Resets biometric profile & logs while keeping Google/Firebase auth active for /onboard
  Future<void> resetUserInfo({bool notify = false}) async {
    final userId = uid;
    if (userId == null) return;

    await RepsyncDatabase.instance.resetUserProfile(userId);

    _userArgs = null;
    _startWeight = 0;
    _targetWeight = 0;
    _streak = 0;
    _bestStreak = 0;
    _lastStreakDate = null;
    _lastWeighIn = null;
    if (notify) notifyListeners();
  }

  /// Permanently deletes all user data (Firestore + SQLite) and the Firebase Auth account
  Future<void> deleteAccount() async {
    final userId = uid;
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (userId == null) return;

    // 1. Wipe Firestore & SQLite data while Firebase Auth token is still valid
    await RepsyncDatabase.instance.deleteUserAccount(userId);

    // 2. Delete the Firebase Authentication user record
    if (firebaseUser != null) {
      try {
        await firebaseUser.delete();
      } on FirebaseAuthException catch (e) {
        if (e.code == 'requires-recent-login') {
          final GoogleSignInAccount account = await GoogleSignIn.instance
              .authenticate();
          final OAuthCredential credential = GoogleAuthProvider.credential(
            idToken: account.authentication.idToken,
          );
          await firebaseUser.reauthenticateWithCredential(credential);
          await firebaseUser.delete();
        } else {
          rethrow;
        }
      }
    }

    try {
      await GoogleSignIn.instance.disconnect();
    } catch (_) {}

    await clearSession(notify: false);
  }
}
