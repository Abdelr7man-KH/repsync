import 'package:flutter/material.dart';
import 'package:repsync/resources/colors/appcolors.dart';

class SelectionButton extends StatelessWidget {
  const SelectionButton({
    super.key,
    required this.label,
    required this.isSelected,
    this.activeText = const Color(0XFF161e00),
    this.inactiveText = const Color(0XFFc4c9ac),
    this.activeBg = AppColors.contentColorNeon,
    required this.onTap,
    this.buttonWidth = 60,
    this.buttonHeight = 48,
    this.buttonRadius = 1,
    this.textSize = 18,
  });
  final String label;
  final bool isSelected;
  final Color activeBg;
  final Color activeText;
  final Color inactiveText;
  final VoidCallback onTap;
  final double buttonWidth;
  final double buttonHeight;
  final double buttonRadius;
  final double textSize;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: buttonWidth,
        height: buttonHeight,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(buttonRadius),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? activeText : inactiveText,
            fontWeight: FontWeight.bold,
            fontSize: textSize,
          ),
        ),
      ),
    );
  }
}
