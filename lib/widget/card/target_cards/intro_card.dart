import 'package:flutter/material.dart';
import 'package:repsync/models/nutrition_target.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/card/card_widget.dart';
import 'package:repsync/widget/text/text_custom_styles.dart';

class IntroCard extends StatelessWidget {
  const IntroCard({super.key, required this.goal});
  final FitnessGoal goal;
  @override
  Widget build(BuildContext context) {
    int calorieControl = goal.calorieAdjustment;
    String weightPlan = goal.label;
    return CardWidget(
      height: 200,
      color: Color(0xFF282a2e),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 150,
                  height: 47,
                  decoration: BoxDecoration(
                    color: AppColors.contentColorNeon,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text(
                      'OPTIMAL\nPROTOCOL',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text('$weightPlan\nRoad plan',style: TextStyle(color: Colors.white,fontWeight:FontWeight.bold,fontSize: 35,height: 1.15,letterSpacing: -0.5),)
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 50),
                child: Container(
                  width: 150,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Icon(
                          Icons.trending_up,
                          color: AppColors.contentColorNeon,
                          size: 25,
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        TextNumberHeader(
                          label: '$calorieControl',
                          textColor: AppColors.contentColorNeon,
                        ),
                        SizedBox(
                          width: 6,
                        ),
                        TextHeader1(label: 'KCAL'),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 6,),
              Text('Daily $weightPlan',style: TextStyle(
                color: AppColors.mainTextColor1,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),)
            ],
          )
        ],
      ),
    );
  }
}
