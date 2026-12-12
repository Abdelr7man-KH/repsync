import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:repsync/database/repsync_database.dart';
import 'package:repsync/models/body_mass_index.dart';
import 'package:repsync/models/nutrition_target.dart';
import 'package:repsync/providers/log_provider.dart';
import 'package:repsync/providers/user_provider.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/resources/paths/resource_path.dart';
import 'package:repsync/widget/button/normal_button.dart';
import 'package:repsync/widget/card/onboard_cards/activitylevel_card.dart';
import 'package:repsync/widget/card/onboard_cards/age_card.dart';
import 'package:repsync/widget/card/onboard_cards/gender_card.dart';
import 'package:repsync/widget/card/onboard_cards/height_card.dart';
import 'package:repsync/widget/card/onboard_cards/telemetry_card.dart';
import 'package:repsync/widget/card/onboard_cards/weight_card.dart';

class OnboardScreen extends StatefulWidget {
  const OnboardScreen({super.key});

  @override
  State<OnboardScreen> createState() => _OnboardScreenState();
}

class _OnboardScreenState extends State<OnboardScreen> {
  int _age = 23;
  double _currentWeight = 50;
  double _targetWeight = 50;
  int _height = 180;
  String _measurementUnit = 'CM';
  double _activityMultiplier = 1.2;
  String _gender = 'M';
  bool _isSaving = false;

  Future<void> _onConfirm(DailyNutritionTarget tdee) async {
    if (_isSaving) return;

    final UserProvider userProvider = context.read<UserProvider>();
    final String? uid = userProvider.uid;
    final account = userProvider.googleAccount;

    if (uid == null || account == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session expired. Please sign in again.')),
      );
      context.go('/home');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final now = DateTime.now();
      final currentBMI = BodyMassIndex(
        height: _height,
        weight: _currentWeight,
      ).bmiValue;
      final targetBMI = BodyMassIndex(
        height: _height,
        weight: _targetWeight,
      ).bmiValue;

      await RepsyncDatabase.instance.saveUserProfile({
        'uid': uid,
        'email': account.email,
        'created_at': now.toIso8601String(),
        'name': account.displayName ?? '',
        'height': _height,
        'age': _age,
        'gender': _gender,
        'start_weight': _currentWeight,
        'current_weight': _currentWeight,
        'target_weight': _targetWeight,
        'current_bmi': currentBMI,
        'target_bmi': targetBMI,
        'activity_level': tdee.activityLevel,
        'target_calories': tdee.totalCaloriesIntake,
        'target_protein': tdee.totalProteinIntake,
        'target_carbs': tdee.totalCarbsIntake,
        'target_fat': tdee.totalFatsIntake,
        'target_fiber': tdee.totalFiberIntake,
      });

      await RepsyncDatabase.instance.upsertWeightLog(
        userId: uid,
        date: now,
        weight: _currentWeight,
      );

      final args = UserDetailsArgs(
        nutritionTarget: tdee,
        currentBMI: currentBMI,
        targetBMI: targetBMI,
      );

      if (!mounted) return;
      userProvider.setUserDetails(
        args,
        createdAt: now,
        startWeight: _currentWeight,
        targetWeight: _targetWeight,
      );

      await context.read<LogProvider>().loadLogs(
        uid,
        accountCreatedAt: now,
      );

      if (!mounted) return;
      context.go('/target');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final FitnessGoal goal = FitnessGoal.fromWeights(
      currentWeight: _currentWeight,
      targetWeight: _targetWeight,
    );

    final DailyNutritionTarget tdee = DailyNutritionTarget(
      weight: _currentWeight,
      height: _height.toDouble(),
      age: _age,
      gender: _gender == 'M' ? Gender.male : Gender.female,
      activityLevel: _activityMultiplier,
      goal: goal,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Center(
          child: SvgPicture.asset(
            ResourcePath.logo,
            width: 50,
            height: 50,
            colorFilter: const ColorFilter.mode(
              Color(0xFFc4c9ac),
              BlendMode.srcIn,
            ),
          ),
        ),
      ),
      backgroundColor: AppColors.primary,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              TelemetryCard(
                bmi: BodyMassIndex(height: _height, weight: _currentWeight),
                tdee: tdee,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  AgeCard(
                    age: _age,
                    onChanged: (value) => setState(() {
                      _age = value;
                    }),
                  ),
                  const Spacer(),
                  GenderCard(
                    genderSelection: _gender,
                    onChange: (selectedGender) => setState(() {
                      _gender = selectedGender;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              HeightCard(
                heightCm: _height.toDouble(),
                measurmentUnit: _measurementUnit,
                onHeightChanged: (value) => setState(() {
                  _height = (_measurementUnit == 'CM' ? value : value * 2.54)
                      .round();
                }),
                onUnitChanged: (value) => setState(() {
                  _measurementUnit = value;
                }),
              ),
              const SizedBox(height: 10),
              WeightCard(
                targetWeight: _targetWeight,
                currentWeight: _currentWeight,
                onCurrentWeightChanged: (value) => setState(() {
                  _currentWeight = value;
                }),
                onTargetWeightChanged: (value) => setState(() {
                  _targetWeight = value;
                }),
              ),
              const SizedBox(height: 10),
              ActivityLevelCard(
                activityMultiplier: _activityMultiplier,
                onChanged: (value) => setState(() {
                  _activityMultiplier = value;
                }),
              ),
              ConfirmButton(
                icon: Icons.navigate_next,
                label: 'Begin',
                onTap: () => _onConfirm(tdee),
              ),
            ],
          ),
        ),
      ),
    );
  }
}