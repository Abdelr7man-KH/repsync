import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:repsync/models/nutrition_target.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/card/card_widget.dart';
import 'package:repsync/widget/text/text_custom_styles.dart';

class DailyTargetCard extends StatelessWidget {
  const DailyTargetCard({
    super.key,
    required this.totalCaloriesIntake,
    required this.targetCalories,
    required this.goal,
  });
  final int totalCaloriesIntake;
  final int targetCalories;
  final FitnessGoal goal;
  @override
  Widget build(BuildContext context) {
    String formattedNumber = NumberFormat('#,##0').format(targetCalories);
    return CardWidget(
      height: 180,
      color: AppColors.cardBackground,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Icon(
                Icons.bolt_outlined,
                size: 20,
                color: AppColors.contentColorNeon,
              ),
              SizedBox(
                width: 5,
              ),
              TextHeader1(label: 'DAILY TARGET'),
              Spacer(),
              Container(
                padding: EdgeInsets.all(5),
                width: 140,
                height: 30,
                decoration: BoxDecoration(
                  color: Color(0XFF1a1c20),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.speed_outlined,
                        color: Color(0xFF4edea3),
                        size: 20,
                      ),
                    ),
                    SizedBox(
                      width: 5,
                    ),
                    Text(
                      '${goal.expectedGain} kg/week',
                      style: TextStyle(
                        color: AppColors.mainTextColor2,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(
            height: 10,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              TextNumberHeader(
                label: formattedNumber,
                textColor: Colors.white,
                textSize: 50,
              ),
              SizedBox(
                width: 5,
              ),
              Text(
                'kcal',
                style: TextStyle(
                  color: AppColors.mainTextColor3,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(
                width: 5,
              ),
              Text(
                '/ day',
                style: TextStyle(
                  color: AppColors.mainTextColor1,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(
            height: 25,
          ),
        ],
      ),
    );
  }
}
