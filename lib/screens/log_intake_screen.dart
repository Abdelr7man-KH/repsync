import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:repsync/models/daily_logs.dart';
import 'package:repsync/models/food_log.dart';
import 'package:repsync/providers/log_provider.dart';
import 'package:repsync/providers/user_provider.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/card/log_intake_cards/log_history_card.dart';
import 'package:repsync/widget/card/log_intake_cards/macros_entry_card.dart';
import 'package:repsync/widget/card/log_intake_cards/macros_tracker_card.dart';

class LogIntakeScreen extends StatefulWidget {
  const LogIntakeScreen({super.key});
  @override
  State<StatefulWidget> createState() => _LogIntakeScreenState();
}

class _LogIntakeScreenState extends State<LogIntakeScreen> {
  void _addLog(MealType meal, FoodLog foodLog) async {
    await context.read<LogProvider>().addLog(meal, foodLog);
  }
  void _deleteLog(MealType meal,FoodLog foodLog) async{
    await context.read<LogProvider>().deleteLog(meal, foodLog);
  }
  @override
  Widget build(BuildContext context) {
    final logProvider = context.watch<LogProvider>();
    final todayLog = logProvider.todayLog;
    final userArgs = context.watch<UserProvider>().userArgs;
    final int targetCalories = userArgs?.nutritionTarget.targetCalories ?? 0;
    final int remainingKcal = (targetCalories - todayLog.totalCalories).clamp(
      0,
      targetCalories,
    );
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsetsGeometry.all(15),
          child: Column(
            children: [
              MacrosTrackerCard(
                targetCalories: targetCalories,
                remainingCalories: remainingKcal,
                dailyLog: todayLog,
              ),
              const SizedBox(
                height: 20,
              ),
              MacrosEntryCard(onAddLog: _addLog,),
              const SizedBox(
                height: 20,
              ),
              LogHistoryCard(logs: todayLog,onDelete: _deleteLog),
            ],
          ),
        ),
      ),
    );
  }
}
