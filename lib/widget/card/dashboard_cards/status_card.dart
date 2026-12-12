import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:repsync/providers/log_provider.dart';
import 'package:repsync/providers/user_provider.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/card/card_widget.dart';
import 'package:repsync/widget/chart/calorie_ring_chart.dart';
import 'package:repsync/widget/chart/pacing_bar.dart';
import 'package:repsync/widget/text/text_custom_styles.dart';

class StatusCard extends StatelessWidget {
  const StatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    final consumedCalories = context.watch<LogProvider>().totalCalories;
    final target = context.watch<UserProvider>().userArgs?.nutritionTarget;
    final int targetCalories = target?.targetCalories.round() ?? 2000;

    return CardWidget(
      height: 250,
      color: AppColors.cardBackground,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Icon(
                Icons.circle,
                color: AppColors.contentColorNeon,
                size: 18,
              ),
              const SizedBox(width: 5),
              TextHeader1(label: 'STATUS', textSize: 18),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CalorieRingChart(
                consumedCalories: consumedCalories,
                targetCalories: targetCalories,
              ),
              const SizedBox(width: 30),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Consumed Intake',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    PacingBar(
                      consumed: consumedCalories,
                      target: targetCalories,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
