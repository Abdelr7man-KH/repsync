import 'package:flutter/material.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/card/analytics_cards/analytics_models.dart';

class AnalyticsSelectorHeader extends StatelessWidget {
  const AnalyticsSelectorHeader({
    super.key,
    required this.activeTab,
    required this.selectedMetric,
    required this.selectedDays,
    required this.onSelectMetric,
    required this.onSelectBodyweight,
    required this.onSelectDays,
  });

  final AnalyticsTab activeTab;
  final NutritionMetric selectedMetric;
  final int selectedDays;
  final ValueChanged<NutritionMetric> onSelectMetric;
  final VoidCallback onSelectBodyweight;
  final ValueChanged<int> onSelectDays;

  static const List<int> _ranges = [7, 14, 30, 90];

  @override
  Widget build(BuildContext context) {
    final bool isNutrition = activeTab == AnalyticsTab.nutrition;

    return Column(
      children: [
        // 1. Top Segmented Switcher: [ Calories ▾ | Bodyweight ]
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              // Left Tab: Dropdown Button for Calories / Protein / Fibers / Fats / Carbs
              Expanded(
                child: PopupMenuButton<NutritionMetric>(
                  color: AppColors.cardBackground,
                  offset: const Offset(0, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: AppColors.contentColorNeon.withValues(alpha: 0.35),
                    ),
                  ),
                  onSelected: onSelectMetric,
                  itemBuilder: (context) => NutritionMetric.values.map((metric) {
                    final bool isCurrent =
                        isNutrition && metric == selectedMetric;
                    return PopupMenuItem<NutritionMetric>(
                      value: metric,
                      child: Row(
                        children: [
                          Icon(
                            metric.icon,
                            size: 18,
                            color: isCurrent
                                ? AppColors.contentColorNeon
                                : Colors.white70,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            metric.label,
                            style: TextStyle(
                              color: isCurrent
                                  ? AppColors.contentColorNeon
                                  : Colors.white,
                              fontWeight: isCurrent
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isNutrition
                          ? AppColors.contentColorNeon
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          selectedMetric.icon,
                          size: 18,
                          color: isNutrition ? Colors.black : Colors.white70,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          selectedMetric.label,
                          style: TextStyle(
                            color: isNutrition ? Colors.black : Colors.white70,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 20,
                          color: isNutrition ? Colors.black : Colors.white70,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Right Tab: Bodyweight
              Expanded(
                child: GestureDetector(
                  onTap: onSelectBodyweight,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    height: 44,
                    decoration: BoxDecoration(
                      color: !isNutrition
                          ? AppColors.contentColorNeon
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.hourglass_bottom_rounded,
                          size: 18,
                          color: !isNutrition ? Colors.black : Colors.white70,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Bodyweight',
                          style: TextStyle(
                            color: !isNutrition ? Colors.black : Colors.white70,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. Timeframe Chips (7D, 14D, 30D, 90D) + LIVE TELEMETRY Badge
        Row(
          children: [
            ..._ranges.map((days) {
              final bool isSelected = selectedDays == days;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: GestureDetector(
                  onTap: () => onSelectDays(days),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.contentColorNeon
                          : AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${days}D',
                      style: TextStyle(
                        color: isSelected
                            ? Colors.black
                            : AppColors.mainTextColor1,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              );
            }),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.contentColorNeon,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.contentColorNeon
                              .withValues(alpha: 0.6),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'LIVE TELEMETRY',
                    style: TextStyle(
                      color: AppColors.mainTextColor1,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}