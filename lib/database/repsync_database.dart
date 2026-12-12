import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:repsync/models/daily_logs.dart';
import 'package:repsync/models/food_log.dart';
import 'package:repsync/models/macro_intake.dart';
import 'package:sqflite/sqflite.dart';

class RepsyncDatabase {
  RepsyncDatabase._init();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final RepsyncDatabase instance = RepsyncDatabase._init();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('repsync.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return await openDatabase(
      path,
      version: 1,
      onConfigure: _onConfigure,
      onCreate: _createTables,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _createTables(Database db, int version) async {
    // TABLE 1: User Profile (Parent Table)
    await db.execute('''
      CREATE TABLE user_profile (
        uid TEXT PRIMARY KEY,
        created_at TEXT NOT NULL,
        start_weight REAL NOT NULL,
        streak INTEGER NOT NULL DEFAULT 0,
        best_streak INTEGER NOT NULL DEFAULT 0,
        last_streak_date TEXT,
        last_weigh_in TEXT,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        age REAL NOT NULL,
        height REAL NOT NULL,
        gender TEXT NOT NULL,
        current_weight REAL NOT NULL,
        target_weight REAL NOT NULL,
        current_bmi REAL NOT NULL,
        target_bmi REAL NOT NULL,
        target_calories REAL NOT NULL,
        target_protein INTEGER NOT NULL,
        target_carbs INTEGER NOT NULL,
        target_fat INTEGER NOT NULL,
        target_fiber INTEGER NOT NULL,
        activity_level REAL NOT NULL
      )
    ''');

    // TABLE 2: Weight History (Child Table linked to user_profile)
    await db.execute('''
      CREATE TABLE weight_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        date_key TEXT NOT NULL,
        weight REAL NOT NULL,
        timestamp INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES user_profile (uid) ON DELETE CASCADE
      )
    ''');

    // TABLE 3: Food Logs (Child Table linked to user_profile)
    await db.execute('''
      CREATE TABLE food_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        date_key TEXT NOT NULL,
        meal_type TEXT NOT NULL,
        food_name TEXT NOT NULL,
        calories INTEGER NOT NULL,
        protein INTEGER NOT NULL,
        carbs INTEGER NOT NULL,
        fat INTEGER NOT NULL,
        fiber INTEGER NOT NULL,
        timestamp INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES user_profile (uid) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_food_logs_user_date ON food_logs (user_id, date_key)
    ''');
  }

  DocumentReference _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  CollectionReference _foodLogsCol(String uid) =>
      _userDoc(uid).collection('food_logs');

  CollectionReference _weightLogsCol(String uid) =>
      _userDoc(uid).collection('weight_logs');

  /// Runs Firestore mirror writes in the background so offline usage never blocks the UI
  void _mirror(Future<void> operation) {
    unawaited(
      operation.catchError((Object e) {
        debugPrint('Firestore sync error: $e');
      }),
    );
  }

  String formatDateKey(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

  Future<void> saveUserProfile(Map<String, dynamic> profileData) async {
    final db = await database;
    await db.insert(
      'user_profile',
      profileData,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    final uid = profileData['uid'] as String;
    _mirror(_userDoc(uid).set(profileData, SetOptions(merge: true)));
  }

  Future<dynamic> getUserProfile(String uid) async {
    final db = await database;
    final rows = await db.query(
      'user_profile',
      where: 'uid = ?',
      whereArgs: [uid],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first;
  }

  Future<void> logWeight({
    required String userId,
    required double weight,
    DateTime? date,
  }) async {
    final db = await database;
    final now = date ?? DateTime.now();
    final dateKey = formatDateKey(now);
    final ts = now.millisecondsSinceEpoch;

    await db.transaction((txn) async {
      await txn.insert('weight_logs', {
        'user_id': userId,
        'date_key': dateKey,
        'weight': weight,
        'timestamp': ts,
      });

      await txn.update(
        'user_profile',
        {'current_weight': weight},
        where: 'uid = ?',
        whereArgs: [userId],
      );
    });

    _mirror(
      _weightLogsCol(userId).doc(dateKey).set({
        'user_id': userId,
        'date_key': dateKey,
        'weight': weight,
        'timestamp': ts,
      }, SetOptions(merge: true)),
    );
    _mirror(
      _userDoc(userId).set({'current_weight': weight}, SetOptions(merge: true)),
    );
  }

  Future<FoodLog> insertFoodLog({
    required String userId,
    required DateTime date,
    required MealType mealType,
    required FoodLog log,
  }) async {
    final db = await database;
    final dateKey = formatDateKey(date);
    final rowData = {
      'user_id': userId,
      'date_key': dateKey,
      'meal_type': mealType.name,
      'food_name': log.name,
      'calories': log.macroIntake.calories,
      'protein': log.macroIntake.protein,
      'carbs': log.macroIntake.carbs,
      'fat': log.macroIntake.fat,
      'fiber': log.macroIntake.fibers,
      'timestamp': log.timestamp.millisecondsSinceEpoch,
    };

    final id = await db.insert('food_logs', rowData);

    _mirror(
      _foodLogsCol(userId).doc(id.toString()).set({
        ...rowData,
        'id': id,
      }),
    );

    return FoodLog(
      id: id,
      name: log.name,
      macroIntake: log.macroIntake,
      timestamp: log.timestamp,
    );
  }

  Future<DailyLog> getDailyLog({
    required String userId,
    required DateTime date,
  }) async {
    final db = await database;
    final dateKey = formatDateKey(date);

    final rows = await db.query(
      'food_logs',
      where: 'user_id = ? AND date_key = ?',
      whereArgs: [userId, dateKey],
      orderBy: 'timestamp DESC',
    );

    final Map<MealType, List<FoodLog>> mealsMap = {};

    for (final row in rows) {
      final mealType = MealType.values.firstWhere(
        (e) => e.name == row['meal_type'],
        orElse: () => MealType.snack,
      );

      final foodLog = FoodLog(
        id: row['id'] as int,
        name: row['food_name'] as String,
        macroIntake: MacroIntake(
          calories: row['calories'] as int,
          protein: row['protein'] as int,
          carbs: row['carbs'] as int,
          fat: row['fat'] as int,
          fibers: row['fiber'] as int,
        ),
        timestamp: DateTime.fromMillisecondsSinceEpoch(row['timestamp'] as int),
      );

      mealsMap.putIfAbsent(mealType, () => []).add(foodLog);
    }

    return DailyLog(meals: mealsMap);
  }

  Future<void> updateFoodLog({
    required MealType mealType,
    required FoodLog log,
  }) async {
    if (log.id == null) return;
    final db = await database;

    final existing = await db.query(
      'food_logs',
      columns: ['user_id', 'date_key', 'timestamp'],
      where: 'id = ?',
      whereArgs: [log.id],
      limit: 1,
    );

    final updates = {
      'meal_type': mealType.name,
      'food_name': log.name,
      'calories': log.macroIntake.calories,
      'protein': log.macroIntake.protein,
      'carbs': log.macroIntake.carbs,
      'fat': log.macroIntake.fat,
      'fiber': log.macroIntake.fibers,
    };

    await db.update(
      'food_logs',
      updates,
      where: 'id = ?',
      whereArgs: [log.id],
    );

    if (existing.isNotEmpty) {
      final userId = existing.first['user_id'] as String;
      _mirror(
        _foodLogsCol(userId).doc(log.id.toString()).set({
          ...existing.first,
          ...updates,
          'id': log.id,
        }, SetOptions(merge: true)),
      );
    }
  }

  /// Deletes a single FoodLog row by its primary key ID and mirrors deletion to Firestore
  Future<void> deleteFoodLog(int id) async {
    final db = await database;
    final existing = await db.query(
      'food_logs',
      columns: ['user_id'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    await db.delete(
      'food_logs',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (existing.isNotEmpty) {
      final userId = existing.first['user_id'] as String;
      _mirror(_foodLogsCol(userId).doc(id.toString()).delete());
    }
  }

  Future<void> updateUserWeight({
    required String uid,
    required double currentWeight,
    required double currentBmi,
    required String lastWeighIn,
  }) async {
    final db = await database;
    final updates = {
      'current_weight': currentWeight,
      'current_bmi': currentBmi,
      'last_weigh_in': lastWeighIn,
    };

    await db.update(
      'user_profile',
      updates,
      where: 'uid = ?',
      whereArgs: [uid],
    );
    _mirror(_userDoc(uid).set(updates, SetOptions(merge: true)));
  }

  Future<void> updateUserStreak({
    required String uid,
    required int streak,
    required int bestStreak,
    required String? lastStreakDate,
  }) async {
    final db = await database;
    final updates = {
      'streak': streak,
      'best_streak': bestStreak,
      'last_streak_date': lastStreakDate,
    };

    await db.update(
      'user_profile',
      updates,
      where: 'uid = ?',
      whereArgs: [uid],
    );
    _mirror(_userDoc(uid).set(updates, SetOptions(merge: true)));
  }

  Future<void> upsertWeightLog({
    required String userId,
    required DateTime date,
    required double weight,
  }) async {
    final db = await database;
    final dateKey = formatDateKey(date);
    final ts = date.millisecondsSinceEpoch;

    final existing = await db.query(
      'weight_logs',
      where: 'user_id = ? AND date_key = ?',
      whereArgs: [userId, dateKey],
    );

    if (existing.isEmpty) {
      await db.insert('weight_logs', {
        'user_id': userId,
        'date_key': dateKey,
        'weight': weight,
        'timestamp': ts,
      });
    } else {
      await db.update(
        'weight_logs',
        {
          'weight': weight,
          'timestamp': ts,
        },
        where: 'user_id = ? AND date_key = ?',
        whereArgs: [userId, dateKey],
      );
    }

    _mirror(
      _weightLogsCol(userId).doc(dateKey).set({
        'user_id': userId,
        'date_key': dateKey,
        'weight': weight,
        'timestamp': ts,
      }, SetOptions(merge: true)),
    );
  }

  Future<dynamic> getNutritionHistory({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final db = await database;
    final startStr = formatDateKey(startDate);
    final endStr = formatDateKey(endDate);

    final rows = await db.rawQuery(
      '''
      SELECT date_key,
             SUM(calories) AS calories,
             SUM(protein)  AS protein,
             SUM(carbs)    AS carbs,
             SUM(fat)      AS fat,
             SUM(fiber)    AS fiber
      FROM food_logs
      WHERE user_id = ? AND date_key BETWEEN ? AND ?
      GROUP BY date_key
    ''',
      [userId, startStr, endStr],
    );

    final Map<String, Map<String, double>> result = {};
    for (final row in rows) {
      final dateKey = row['date_key'] as String;
      result[dateKey] = {
        'calories': (row['calories'] as num?)?.toDouble() ?? 0.0,
        'protein': (row['protein'] as num?)?.toDouble() ?? 0.0,
        'carbs': (row['carbs'] as num?)?.toDouble() ?? 0.0,
        'fat': (row['fat'] as num?)?.toDouble() ?? 0.0,
        'fiber': (row['fiber'] as num?)?.toDouble() ?? 0.0,
      };
    }
    return result;
  }

  Future<void> updateUserTargetWeight({
    required String uid,
    required double startWeight,
    required double targetWeight,
    required double targetBmi,
    required double targetCalories,
    required int targetProtein,
    required int targetCarbs,
    required int targetFat,
    required int targetFiber,
  }) async {
    final db = await database;
    final updates = {
      'start_weight': startWeight,
      'target_weight': targetWeight,
      'target_bmi': targetBmi,
      'target_calories': targetCalories,
      'target_protein': targetProtein,
      'target_carbs': targetCarbs,
      'target_fat': targetFat,
      'target_fiber': targetFiber,
    };

    await db.update(
      'user_profile',
      updates,
      where: 'uid = ?',
      whereArgs: [uid],
    );
    _mirror(_userDoc(uid).set(updates, SetOptions(merge: true)));
  }

  Future<void> deleteAllUserLogs({
    required String uid,
    required double currentWeight,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('food_logs', where: 'user_id = ?', whereArgs: [uid]);
      await txn.delete('weight_logs', where: 'user_id = ?', whereArgs: [uid]);
      await txn.update(
        'user_profile',
        {
          'start_weight': currentWeight,
          'streak': 0,
          'best_streak': 0,
          'last_streak_date': null,
        },
        where: 'uid = ?',
        whereArgs: [uid],
      );
    });

    final userDoc = _userDoc(uid);
    final foodSnap = await userDoc.collection('food_logs').get();
    final weightSnap = await userDoc.collection('weight_logs').get();

    final batch = _firestore.batch();
    for (final doc in foodSnap.docs) {
      batch.delete(doc.reference);
    }
    for (final doc in weightSnap.docs) {
      batch.delete(doc.reference);
    }
    batch.set(
      userDoc,
      {
        'start_weight': currentWeight,
        'streak': 0,
        'best_streak': 0,
        'last_streak_date': null,
      },
      SetOptions(merge: true),
    );
    await batch.commit();

    // Re-seed today's current weight AFTER the batch wipe so both SQLite & Firestore keep the baseline
    if (currentWeight > 0) {
      await upsertWeightLog(
        userId: uid,
        date: DateTime.now(),
        weight: currentWeight,
      );
    }
  }

  /// Restores user profile, food_logs, and weight_logs from Firestore into local SQLite
  /// Restores user profile, food_logs, and weight_logs from Firestore into local SQLite
  Future<void> syncFromCloud(String uid) async {
    final doc = await _userDoc(uid).get();
    if (!doc.exists || doc.data() == null) return;

    final db = await database;
    final profileData = Map<String, dynamic>.from(doc.data() as Map);
    profileData['uid'] = uid;

    await db.insert(
      'user_profile',
      profileData,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    final foodSnap = await _foodLogsCol(uid).get();
    final weightSnap = await _weightLogsCol(uid).get();

    await db.transaction((txn) async {
      for (final item in foodSnap.docs) {
        final row = Map<String, dynamic>.from(item.data() as Map);
        row['user_id'] = uid;
        await txn.insert(
          'food_logs',
          row,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      for (final item in weightSnap.docs) {
        final row = Map<String, dynamic>.from(item.data() as Map);
        row['user_id'] = uid;
        row.remove('id'); // Let SQLite assign clean local auto-increment IDs
        await txn.insert(
          'weight_logs',
          row,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<dynamic> getWeightHistory({
    required String userId,
    required DateTime endDate,
  }) async {
    final db = await database;
    final endStr = formatDateKey(endDate);

    final rows = await db.query(
      'weight_logs',
      where: 'user_id = ? AND date_key <= ?',
      whereArgs: [userId, endStr],
      orderBy: 'date_key ASC',
    );

    return {
      for (final row in rows)
        row['date_key'] as String: (row['weight'] as num).toDouble(),
    };
  }

  /// Clears user_profile and logs in Firestore & SQLite so the user can re-onboard
  Future<void> resetUserProfile(String uid) async {
    final userDoc = _userDoc(uid);
    final foodSnap = await _foodLogsCol(uid).get();
    final weightSnap = await _weightLogsCol(uid).get();

    final batch = _firestore.batch();
    for (final doc in foodSnap.docs) {
      batch.delete(doc.reference);
    }
    for (final doc in weightSnap.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(userDoc);
    await batch.commit();

    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('food_logs', where: 'user_id = ?', whereArgs: [uid]);
      await txn.delete('weight_logs', where: 'user_id = ?', whereArgs: [uid]);
      await txn.delete('user_profile', where: 'uid = ?', whereArgs: [uid]);
    });
  }

  /// Permanently deletes the user's profile and all logs from both Firestore and SQLite
  Future<void> deleteUserAccount(String uid) async {
    // 1. Delete Firestore subcollections and parent user document first (while still authenticated)
    final userDoc = _userDoc(uid);
    final foodSnap = await _foodLogsCol(uid).get();
    final weightSnap = await _weightLogsCol(uid).get();

    final batch = _firestore.batch();
    for (final doc in foodSnap.docs) {
      batch.delete(doc.reference);
    }
    for (final doc in weightSnap.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(userDoc);
    await batch.commit();

    // 2. Delete all local SQLite records for this user
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('food_logs', where: 'user_id = ?', whereArgs: [uid]);
      await txn.delete('weight_logs', where: 'user_id = ?', whereArgs: [uid]);
      await txn.delete('user_profile', where: 'uid = ?', whereArgs: [uid]);
    });
  }
}
