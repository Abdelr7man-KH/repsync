import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:repsync/providers/user_provider.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/card/target_cards/biometric_card.dart';
import 'package:repsync/widget/card/target_cards/daily_target_card.dart';
import 'package:repsync/widget/card/target_cards/intro_card.dart';
import 'package:repsync/widget/card/target_cards/macro_card.dart';

const logo = 'assets/icons/logo.svg';

class TargetScreen extends StatelessWidget {
  const TargetScreen({
    super.key,
});
  @override
  Widget build(BuildContext context) {
    final userArgs = context.watch<UserProvider>().userArgs;
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(15),
          child: Column(
            children: [
              IntroCard(goal: userArgs!.nutritionTarget.goal),
              SizedBox(
                height: 10,
              ),
              DailyTargetCard(
                totalCaloriesIntake: userArgs.nutritionTarget.totalCaloriesIntake
                    .round(),
                goal: userArgs.nutritionTarget.goal,
                targetCalories: userArgs.nutritionTarget.targetCalories,
              ),
              SizedBox(
                height: 10,
              ),
              BiometricCard(
                currentBMI: userArgs.currentBMI,
                targetBMI: userArgs.targetBMI,
              ),
              SizedBox(
                height: 10,
              ),
              MacroCard(
                proteinGrams: userArgs.nutritionTarget.totalProteinIntake,
                carbsGrams: userArgs.nutritionTarget.totalCarbsIntake,
                fatsGrams: userArgs.nutritionTarget.totalFatsIntake,
                fiberGrams: userArgs.nutritionTarget.totalFiberIntake,
                totalCalories: userArgs.nutritionTarget.totalCaloriesIntake.round(),
              ),
              SizedBox(
                height: 10,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
