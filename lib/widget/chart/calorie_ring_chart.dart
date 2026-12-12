import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:repsync/resources/colors/appcolors.dart';

class CalorieRingChart extends StatelessWidget {
  final int consumedCalories;
  final int targetCalories;
  final double minGoalRatio;
  final double maxGoalRatio;
  final double size;
  final double strokeWidth;
  final Color activeColor;
  final Color trackColor;

  const CalorieRingChart({
    super.key,
    required this.consumedCalories,
    required this.targetCalories,
    this.minGoalRatio = 0.85,
    this.maxGoalRatio = 1.10,
    this.size = 135,
    this.strokeWidth = 13,
    this.activeColor = AppColors.contentColorNeon,
    this.trackColor = const Color(0xFF2E3136),
  });

  Color _getRingColor() {
    if (targetCalories <= 0) return activeColor;

    final double ratio = consumedCalories / targetCalories;

    if (ratio < minGoalRatio - 0.25) {
      return Colors.redAccent; // Danger: far below goal window
    } else if (ratio < minGoalRatio) {
      return Colors.amberAccent; // Warning: approaching goal window
    } else if (ratio <= maxGoalRatio) {
      return activeColor; // Optimal: streak-qualified zone
    } else if (ratio <= maxGoalRatio + 0.10) {
      return Colors.orangeAccent; // Warning: up to 10% above goal ceiling
    } else {
      return Colors.redAccent; // Danger: > 10% above goal ceiling
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isOverTarget =
        targetCalories > 0 && consumedCalories > targetCalories;
    final int displayCalories = (targetCalories - consumedCalories)
        .abs()
        .clamp(0, 99999);
    final double progress = targetCalories > 0
        ? (consumedCalories / targetCalories).clamp(0.0, 1.0)
        : 0.0;
    final formatter = NumberFormat('#,###');
    final ringColor = _getRingColor();

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: progress),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, animatedProgress, _) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: animatedProgress,
                  strokeWidth: strokeWidth,
                  strokeCap: StrokeCap.round,
                  backgroundColor: trackColor,
                  valueColor: AlwaysStoppedAnimation<Color>(ringColor),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formatter.format(displayCalories),
                    style: TextStyle(
                      color: ringColor,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isOverTarget ? 'KCAL OVER' : 'KCAL LEFT',
                    style: const TextStyle(
                      color: Color(0xFFD1D5DB),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}