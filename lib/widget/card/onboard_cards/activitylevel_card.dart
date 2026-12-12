import 'package:flutter/material.dart';
import 'package:repsync/models/nutrition_target.dart';
import 'package:repsync/widget/text/text_custom_styles.dart';

class ActivityLevelCard extends StatelessWidget {
  const ActivityLevelCard({
    super.key,
    required this.activityMultiplier,
    required this.onChanged,
  });

  final double activityMultiplier;
  final ValueChanged<double> onChanged;

  // void _selectActivity(double multiplier){
  //   setState(() {
  //     _selectedMultiplier = multiplier;
  //     print(multiplier);
  //   });
  // }
  @override
  Widget build(BuildContext context) {
    const activeBg = Color(0xFF333539);
    const activeSymbol = Color(0xFFc3f400);
    return Container(
      width: double.infinity,
      height: 350,
      decoration: BoxDecoration(
        color: Color(0xFF1e2024),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 20, 15, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.bolt_outlined,
                  color: Color(0xFF10B981),
                  size: 20,
                ),
                SizedBox(
                  width: 5,
                ),
                TextHeader1(label: 'Physical Load'.toUpperCase()),
                Spacer(),
                TextHeader1(label: 'PAL Multiplier'),
              ],
            ),
            SizedBox(
              height: 10,
            ),
            ...ActivityLevel.values.map(
              (activity) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: BuildActivitySelectionButtons(
                  onTap: () => onChanged(activity.multiplier),
                  icon: activity.icon,
                  isSelected: activityMultiplier == activity.multiplier,
                  label: activity.title,
                  description: activity.shortDescription,
                  multiplier: activity.multiplier,
                  activeBg: activeBg,
                  activeSymbol: activeSymbol,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BuildActivitySelectionButtons extends StatelessWidget {
  const BuildActivitySelectionButtons({
    super.key,
    required this.icon,
    required this.onTap,
    required this.isSelected,
    required this.label,
    required this.description,
    required this.multiplier,
    required this.activeBg,
    required this.activeSymbol,
  });
  final IconData icon;
  final VoidCallback onTap;
  final bool isSelected;
  final String label;
  final String description;
  final double multiplier;
  final Color activeBg;
  final Color activeSymbol;
  @override
  Widget build(BuildContext context) {
    const inactiveBg = Color(0xFF1a1c20);
    const inactiveSymbol = Color(0xFFc4c9ac);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: 50,
        decoration: BoxDecoration(
          color: isSelected ? activeBg : inactiveBg,
          borderRadius: BorderRadius.circular(5),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: isSelected ? activeBg : inactiveBg, // Glow color
                    blurRadius: 20, // Spread of glow blur
                    spreadRadius: 2,
                  ),
                ]
              : [],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(5, 5, 5, 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? activeSymbol : inactiveSymbol,
                size: 25,
              ),
              SizedBox(
                width: 5,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(
                      color: Color(0xFFc4c9ac),
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              Spacer(),
              Text(
                '${multiplier}x',
                style: TextStyle(
                  color: isSelected ? activeSymbol : inactiveSymbol,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
