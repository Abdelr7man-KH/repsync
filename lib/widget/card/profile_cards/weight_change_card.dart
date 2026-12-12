import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:repsync/models/nutrition_target.dart';
import 'package:repsync/providers/user_provider.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/card/card_widget.dart';

class WeightTelemetryCard extends StatelessWidget {
  const WeightTelemetryCard({super.key});

  String _phaseShortLabel(FitnessGoal goal) {
    switch (goal) {
      case FitnessGoal.cutting:
        return 'CUT';
      case FitnessGoal.maintaining:
        return 'MAINTAIN';
      case FitnessGoal.bulking:
        return 'GAIN';
    }
  }

  Future<void> _handleTargetWeightChange(
    BuildContext context,
    UserProvider userProvider,
    double delta,
  ) async {
    final double currentWeight = userProvider.currentWeight;
    final double oldTarget = userProvider.targetWeight;
    final double newTarget = double.parse(
      (oldTarget + delta).clamp(30.0, 300.0).toStringAsFixed(1),
    );
    if (newTarget == oldTarget) return;

    final FitnessGoal oldGoal = userProvider.goal;
    final FitnessGoal newGoal = FitnessGoal.fromWeights(
      currentWeight: currentWeight,
      targetWeight: newTarget,
    );

    if (oldGoal == newGoal) {
      await userProvider.updateTargetWeight(newTarget);
      return;
    }

    final bool? confirmed = await _showPlanChangeWarningDialog(
      context: context,
      oldGoal: oldGoal,
      newGoal: newGoal,
      newTargetWeight: newTarget,
    );

    if (confirmed == true) {
      await userProvider.updateTargetWeight(newTarget);
    }
  }

  Future<bool?> _showPlanChangeWarningDialog({
    required BuildContext context,
    required FitnessGoal oldGoal,
    required FitnessGoal newGoal,
    required double newTargetWeight,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF14161A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: Colors.amberAccent.withValues(alpha: 0.6),
              width: 1.2,
            ),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Colors.amberAccent,
                size: 24,
              ),
              SizedBox(width: 8),
              Text(
                'Change Fitness Plan?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          content: RichText(
            text: TextSpan(
              style: const TextStyle(
                color: Color(0xFFE5E7EB),
                fontSize: 13.5,
                height: 1.4,
              ),
              children: [
                const TextSpan(text: 'Setting your target weight to '),
                TextSpan(
                  text: '${newTargetWeight.toStringAsFixed(1)} kg',
                  style: const TextStyle(
                    color: AppColors.contentColorNeon,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const TextSpan(text: ' will switch your plan from '),
                TextSpan(
                  text: oldGoal.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const TextSpan(text: ' to '),
                TextSpan(
                  text: newGoal.label,
                  style: const TextStyle(
                    color: Colors.amberAccent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const TextSpan(
                  text:
                      '.\n\nYour daily calorie & macro targets will recalculate automatically, while your food logs, weight history, and streak remain intact.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'CANCEL',
                style: TextStyle(
                  color: AppColors.mainTextColor1,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amberAccent,
                foregroundColor: const Color(0xFF14161A),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(
                'SWITCH PLAN',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();

    final double startWeight = userProvider.startWeight;
    final double currentWeight = userProvider.currentWeight;
    final double targetWeight = userProvider.targetWeight;
    final FitnessGoal goal = userProvider.goal;

    final double deltaFromStart = currentWeight - startWeight;
    final String deltaSign = deltaFromStart > 0 ? '+' : '';
    final String phaseLabel = _phaseShortLabel(goal);
    final double remaining = (currentWeight - targetWeight).abs();

    final String startRef =
        '${DateFormat('MMM d').format(userProvider.createdAt)} (Start)';
    final String weighInSubtitle =
        userProvider.lastWeighIn ?? 'Tap - / + to log weigh-in';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.hourglass_bottom_rounded,
                  color: AppColors.contentColorNeon,
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  'Weight Telemetry',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.contentColorNeon.withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                '$phaseLabel PHASE',
                style: const TextStyle(
                  color: AppColors.contentColorNeon,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Main Telemetry Card
        CardWidget(
          height: 365,
          color: AppColors.cardBackground,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Live Metric Header + Total Delta Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LIVE METRIC STATUS',
                        style: TextStyle(
                          color: AppColors.mainTextColor1,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Weigh-in Telemetry',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.contentColorNeon.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          goal == FitnessGoal.maintaining
                              ? Icons.trending_flat_rounded
                              : (deltaFromStart <= 0
                                  ? Icons.trending_down_rounded
                                  : Icons.trending_up_rounded),
                          size: 14,
                          color: AppColors.contentColorNeon,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$deltaSign${deltaFromStart.toStringAsFixed(1)} kg $phaseLabel',
                          style: const TextStyle(
                            color: AppColors.contentColorNeon,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // 2. Interactive Current Weight Box (- / +)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _StepperButton(
                      icon: Icons.remove_rounded,
                      onTap: () =>
                          context.read<UserProvider>().adjustWeight(-0.1),
                    ),
                    Column(
                      children: [
                        const Text(
                          'CURRENT WEIGHT',
                          style: TextStyle(
                            color: AppColors.mainTextColor1,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 2),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: currentWeight.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: AppColors.contentColorNeon,
                                  fontSize: 30,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const TextSpan(
                                text: ' KG',
                                style: TextStyle(
                                  color: AppColors.mainTextColor1,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          weighInSubtitle,
                          style: const TextStyle(
                            color: AppColors.mainTextColor1,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    _StepperButton(
                      icon: Icons.add_rounded,
                      onTap: () =>
                          context.read<UserProvider>().adjustWeight(0.1),
                    ),
                  ],
                ),
              ),

              // 3. Interactive Target Weight Box (- / +)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _StepperButton(
                      icon: Icons.remove_rounded,
                      onTap: () => _handleTargetWeightChange(
                        context,
                        userProvider,
                        -0.1,
                      ),
                    ),
                    Column(
                      children: [
                        const Text(
                          'TARGET GOAL',
                          style: TextStyle(
                            color: AppColors.mainTextColor1,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 2),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: targetWeight.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const TextSpan(
                                text: ' KG',
                                style: TextStyle(
                                  color: AppColors.mainTextColor1,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.flag_outlined,
                              size: 12,
                              color: AppColors.contentColorNeon,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              remaining <= 0.05
                                  ? 'Goal reached'
                                  : '${remaining.toStringAsFixed(1)} kg left',
                              style: const TextStyle(
                                color: AppColors.contentColorNeon,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    _StepperButton(
                      icon: Icons.add_rounded,
                      onTap: () => _handleTargetWeightChange(
                        context,
                        userProvider,
                        0.1,
                      ),
                    ),
                  ],
                ),
              ),

              // 4. Starting Baseline Strip
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'STARTING WEIGHT',
                          style: TextStyle(
                            color: AppColors.mainTextColor1,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          startRef,
                          style: const TextStyle(
                            color: AppColors.mainTextColor1,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${startWeight.toStringAsFixed(1)} kg',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}