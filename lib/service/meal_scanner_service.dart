import 'dart:io';
import 'dart:isolate';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:repsync/database/nutrition_database_service.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class ScannedFoodItem {
  final int classId;
  final String name;
  final String portionMode;
  final int boxCount;
  final double defaultGramsPerUnit;
  final double grams;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final double kcalPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final double fiberPer100g;
  final double maxConfidence;

  ScannedFoodItem({
    required this.classId,
    required this.name,
    required this.portionMode,
    required this.boxCount,
    required this.defaultGramsPerUnit,
    required this.grams,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.kcalPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    required this.fiberPer100g,
    required this.maxConfidence,
  });
}

class MealScannerService {
  MealScannerService._();
  static final MealScannerService instance = MealScannerService._();
  factory MealScannerService() => instance;

  static const int inputSize = 640;
  static const double confThreshold = 0.10;

  Interpreter? _interpreter;
  IsolateInterpreter? _isolateInterpreter;
  Future<void>? _initFuture;

  Future<void> init() {
    return _initFuture ??= _initInternal();
  }

  Future<void> _initInternal() async {
    try {
      final options = InterpreterOptions()..threads = 4;
      _interpreter = await Interpreter.fromAsset(
        'assets/models/best.tflite',
        options: options,
      );
      _interpreter!.allocateTensors();

      _isolateInterpreter = await IsolateInterpreter.create(
        address: _interpreter!.address,
      );

      debugPrint('TFLite Input shape: ${_interpreter!.getInputTensor(0).shape}');
      debugPrint(
        'TFLite Output shape: ${_interpreter!.getOutputTensor(0).shape}',
      );
    } catch (e) {
      _initFuture = null;
      rethrow;
    }
  }

  Future<List<ScannedFoodItem>> analyzeMealPhoto(File imageFile) async {
    await init();

    final inShape = _interpreter!.getInputTensor(0).shape;
    final isNchw = inShape.length == 4 && inShape[1] == 3;
    final String imagePath = imageFile.path;

    // Offload file I/O, EXIF orientation, letterbox resize, and tensor normalization
    final inputBuffer = await Isolate.run(
      () => _preprocessInIsolate(imagePath, isNchw: isNchw),
    );

    final outShape = _interpreter!.getOutputTensor(0).shape;
    final numDetections = outShape[1];
    final rowSize = outShape[2];
    final output = List.generate(
      1,
      (_) => List.generate(numDetections, (_) => List.filled(rowSize, 0.0)),
    );

    // Run TFLite inference in the background isolate
    await _isolateInterpreter!.run(inputBuffer.reshape(inShape), output);

    final counts = <int, int>{};
    final bestConf = <int, double>{};

    for (int i = 0; i < numDetections; i++) {
      final row = output[0][i];
      final score = row[4];
      final classId = row[5].round();

      if (score > 0.05) {
        debugPrint(
          'Candidate -> classId: $classId, score: ${score.toStringAsFixed(3)}',
        );
      }

      if (score < confThreshold) continue;

      counts[classId] = (counts[classId] ?? 0) + 1;
      if (score > (bestConf[classId] ?? 0.0)) {
        bestConf[classId] = score;
      }
    }

    final foodRows = await NutritionDbService.fetchFoodsByIds(
      counts.keys.toList(),
    );
    final results = <ScannedFoodItem>[];

    for (final entry in counts.entries) {
      final cid = entry.key;
      final count = entry.value;
      final row = foodRows[cid];
      if (row == null) continue;

      final mode = row['portion_mode'] as String;
      final defaultGrams = (row['default_grams'] as num).toDouble();
      final totalGrams =
          mode == 'countable' ? defaultGrams * count : defaultGrams;
      final factor = totalGrams / 100.0;

      final kcalPer100g = (row['kcal_per_100g'] as num).toDouble();
      final proteinPer100g = (row['protein_per_100g'] as num).toDouble();
      final carbsPer100g = (row['carbs_per_100g'] as num).toDouble();
      final fatPer100g = (row['fat_per_100g'] as num).toDouble();
      final fiberPer100g =
          (row['fiber_per_100g'] as num?)?.toDouble() ?? 0.0;

      results.add(
        ScannedFoodItem(
          classId: cid,
          name: row['display_name_en'] as String,
          portionMode: mode,
          boxCount: count,
          defaultGramsPerUnit: defaultGrams,
          grams: totalGrams,
          calories: kcalPer100g * factor,
          protein: proteinPer100g * factor,
          carbs: carbsPer100g * factor,
          fat: fatPer100g * factor,
          fiber: fiberPer100g * factor,
          kcalPer100g: kcalPer100g,
          proteinPer100g: proteinPer100g,
          carbsPer100g: carbsPer100g,
          fatPer100g: fatPer100g,
          fiberPer100g: fiberPer100g,
          maxConfidence: bestConf[cid] ?? 0.0,
        ),
      );
    }

    return results;
  }

  static Float32List _preprocessInIsolate(
    String imagePath, {
    required bool isNchw,
  }) {
    final rawBytes = File(imagePath).readAsBytesSync();
    final rawDecoded = img.decodeImage(rawBytes);
    if (rawDecoded == null) {
      throw Exception('Could not decode image file.');
    }

    // Fix Android/iOS camera & gallery EXIF rotation
    final src = img.bakeOrientation(rawDecoded);

    final scale = (inputSize / src.width) < (inputSize / src.height)
        ? (inputSize / src.width)
        : (inputSize / src.height);
    final newW = (src.width * scale).round();
    final newH = (src.height * scale).round();
    final padX = (inputSize - newW) ~/ 2;
    final padY = (inputSize - newH) ~/ 2;

    final resized = img.copyResize(src, width: newW, height: newH);
    final canvas = img.Image(width: inputSize, height: inputSize);
    img.fill(canvas, color: img.ColorRgb8(114, 114, 114));
    img.compositeImage(canvas, resized, dstX: padX, dstY: padY);

    final buffer = Float32List(1 * 3 * inputSize * inputSize);
    const planeSize = inputSize * inputSize;

    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final pixel = canvas.getPixel(x, y);
        final r = pixel.r / 255.0;
        final g = pixel.g / 255.0;
        final b = pixel.b / 255.0;

        if (isNchw) {
          final idx = y * inputSize + x;
          buffer[idx] = r;
          buffer[planeSize + idx] = g;
          buffer[2 * planeSize + idx] = b;
        } else {
          final idx = (y * inputSize + x) * 3;
          buffer[idx] = r;
          buffer[idx + 1] = g;
          buffer[idx + 2] = b;
        }
      }
    }
    return buffer;
  }

  Future<void> dispose() async {
    await _isolateInterpreter?.close();
    _interpreter?.close();
    _isolateInterpreter = null;
    _interpreter = null;
    _initFuture = null;
  }
}