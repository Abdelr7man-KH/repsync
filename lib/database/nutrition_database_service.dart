import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:repsync/resources/paths/resource_path.dart';
import 'package:sqflite/sqflite.dart';

class NutritionDbService {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = join(await getDatabasesPath(), 'egy_nutrition.db');

    if (!await File(dbPath).exists()) {
      final data = await rootBundle.load(ResourcePath.nutritionDB);
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      await File(dbPath).writeAsBytes(bytes, flush: true);
    }

    _db = await openDatabase(dbPath, readOnly: true);
    return _db!;
  }

  static Future<dynamic> fetchFoodsByIds(List<int> classIds) async {
    if (classIds.isEmpty) return {};
    final db = await database;
    final placeholders = List.filled(classIds.length, '?').join(',');
    final rows = await db.query(
      'foods',
      where: 'class_id IN ($placeholders)',
      whereArgs: classIds,
    );
    return {for (final row in rows) row['class_id'] as int: row};
  }
}