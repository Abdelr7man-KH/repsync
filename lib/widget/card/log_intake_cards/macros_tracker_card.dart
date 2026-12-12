import 'package:flutter/material.dart';
import 'package:repsync/models/daily_logs.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/card/card_widget.dart';
import 'package:repsync/widget/text/text_custom_styles.dart';

class MacrosTrackerCard extends StatelessWidget {
  const MacrosTrackerCard({
    super.key,
    required this.targetCalories,
    required this.remainingCalories,
    required this.dailyLog,
  });
  final int targetCalories;
  final int remainingCalories;
  final DailyLog dailyLog;
  @override
  Widget build(BuildContext context) {
    return CardWidget(
      height: 130,
      color: AppColors.cardBackground,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bolt_sharp,
                color: AppColors.contentColorNeon,
                size: 25,
              ),
              const SizedBox(
                width: 3,
              ),
              const TextHeader1(label: 'Total Macros'),
              Spacer(),
              Container(
                width: 80,
                height: 30,
                decoration: BoxDecoration(
                  color: Color(0xff282a2e),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: EdgeInsets.all(5),
                  child: Center(
                    child: Text(
                      '${(((targetCalories-remainingCalories)/targetCalories)*100).round()}% MET',
                      style: TextStyle(
                        color: AppColors.contentColorNeon,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          BuildMacroIntakeProgressBar(
            proteinKcal: dailyLog.totalProtein,
            carbsKcal: dailyLog.totalCarbs,
            fatKcal: dailyLog.totalFat,
            totalConsumedKcal: dailyLog.totalCalories,
            remainingCalories: remainingCalories,
          ),
          const SizedBox(
            height: 15,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              _buildLegend(
                legendColor: AppColors.proteinColor,
                label: 'Protein',
              ),
              const SizedBox(
                width: 10,
              ),
              _buildLegend(
                legendColor: AppColors.carbColor,
                label: 'Carbs/Fibers',
              ),
              const SizedBox(
                width: 10,
              ),
              _buildLegend(legendColor: AppColors.fatColor, label: 'Fats'),
              Spacer(),
              RichText(text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Remaining: ',
                    style: TextStyle(
                      color: AppColors.mainTextColor1,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    )
                  ),
                  TextSpan(
                    text: '$remainingCalories',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    )
                  ),
                  TextSpan(
                    text: ' kcal',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    )
                  ),
                ]
              ))
            ],
          ),
          
        ],
      ),
    );
  }
}

Widget _buildLegend({required Color legendColor, required String label}) {
  return Row(
    children: [
      Icon(
        Icons.circle,
        color: legendColor,
        size: 10,
      ),
      const SizedBox(
        width: 4,
      ),
      Text(
        label,
        style: TextStyle(
          color: legendColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    ],
  );
}

class BuildMacroIntakeProgressBar extends StatelessWidget {
  const BuildMacroIntakeProgressBar({
    super.key,
    required this.proteinKcal,
    required this.carbsKcal,
    required this.fatKcal,
    required this.totalConsumedKcal,
    required this.remainingCalories,
  });

  final int proteinKcal;
  final int carbsKcal;
  final int fatKcal;
  final int totalConsumedKcal;
  final int remainingCalories;

  @override
  Widget build(BuildContext context) {
    // Total scale of the bar (automatically scales proportionally if over target)
    final int totalBarCapacity =
        proteinKcal + carbsKcal + fatKcal + remainingCalories.clamp(0, 999999);

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double maxWidth = constraints.maxWidth;

          // Calculate exact pixel width for each macro segment
          final double proteinWidth = totalBarCapacity > 0
              ? maxWidth * (proteinKcal / totalBarCapacity)
              : 0.0;
          final double carbsWidth = totalBarCapacity > 0
              ? maxWidth * (carbsKcal / totalBarCapacity)
              : 0.0;
          final double fatWidth = totalBarCapacity > 0
              ? maxWidth * (fatKcal / totalBarCapacity)
              : 0.0;

          return Container(
            height: 12,
            width: maxWidth,
            color: const Color(0xFF14161A), // Acts as the remaining calories track
            child: Row(
              children: [
                // Protein segment
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  width: proteinWidth,
                  height: 12,
                  color: AppColors.proteinColor,
                ),
                // Carbs segment
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  width: carbsWidth,
                  height: 12,
                  color: AppColors.carbColor,
                ),
                // Fat segment
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  width: fatWidth,
                  height: 12,
                  color: AppColors.fatColor,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
