import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:repsync/models/daily_logs.dart';
import 'package:repsync/models/food_log.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/card/card_widget.dart';
import 'package:repsync/widget/card/log_card.dart';

class LogHistoryCard extends StatelessWidget {
  const LogHistoryCard({super.key, required this.logs, required this.onDelete});
  final DailyLog logs;
  final void Function(MealType mealtype, FoodLog log) onDelete;

  @override
  Widget build(BuildContext context) {
    final allEntries = logs.meals.entries
        .expand(
          (entry) => entry.value.map((log) => (mealType: entry.key, log: log)),
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  const TextSpan(
                    text: 'Intake History ',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(
                    text: '(${allEntries.length})',
                    style: TextStyle(
                      color: AppColors.mainTextColor1,
                      fontSize: 25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (allEntries.isEmpty)
          CardWidget(
            height: 100,
            color: AppColors.cardBackground,
            child: Center(
              child: Text(
                'No intake logged for this date.',
                style: TextStyle(
                  color: AppColors.mainTextColor1,
                  fontSize: 16,
                ),
              ),
            ),
          )
        else
          ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: allEntries.length,
            itemBuilder: (context, index) {
              final item = allEntries[index];
              final foodLog = item.log;
              final mealName = item.mealType.name;
              final capitalizedMeal =
                  mealName[0].toUpperCase() + mealName.substring(1);
              final formattedTime =
                  DateFormat('hh:mm a').format(foodLog.timestamp);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: LogCard(
                  foodName: foodLog.name,
                  numCal: foodLog.macroIntake.calories.toString(),
                  time: formattedTime,
                  meal: capitalizedMeal,
                  protein: foodLog.macroIntake.protein,
                  fats: foodLog.macroIntake.fat,
                  carbs: foodLog.macroIntake.carbs,
                  fiber: foodLog.macroIntake.fibers,
                  onPressed: () {
                    onDelete(item.mealType, foodLog);
                  },
                ),
              );
            },
          ),
      ],
    );
  }
}