import 'package:repsync/models/macro_intake.dart';

class FoodLog {
  FoodLog({required this.name, required this.timestamp, required this.macroIntake, this.id = 0});
  final int? id;
  final String name;
  final DateTime timestamp;
  final MacroIntake macroIntake;
}
