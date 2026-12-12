import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:repsync/resources/colors/appcolors.dart';

class TextHeader1 extends StatelessWidget {
  const TextHeader1({
    super.key,
    required this.label,
    this.textSize = 14,
    this.textColor = AppColors.mainTextColor1,
  });
  final String label;
  final double textSize;
  final Color textColor;
  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        fontSize: textSize,
      ),
    );
  }
}
class TextHeader2 extends StatelessWidget {
  const TextHeader2({
    super.key,
    required this.label,
    this.textSize = 25,
    this.textColor = AppColors.mainTextColor1,
  });
  final String label;
  final double textSize;
  final Color textColor;
  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        fontSize: textSize,
      ),
    );
  }
}
class TextNumberHeader extends StatelessWidget {
  const TextNumberHeader({
    super.key,
    required this.label,
    required this.textColor,
    this.textSize = 25,
  });
  final String label;
  final Color textColor;
  final double textSize;
  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        fontSize: textSize,
        letterSpacing: -0.5
      ),
    );
  }
}

class TextFieldNumberHeader extends StatelessWidget {
  const TextFieldNumberHeader({
    super.key,
    required this.controller,
    required this.textColor,
    this.textSize = 1,
  });
  final Color textColor;
  final double textSize;
  final TextEditingController controller;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 45,
      height: 40,
      child: TextField(
        maxLength: 3,
        keyboardType: TextInputType.number,
        inputFormatters: <TextInputFormatter>[
          FilteringTextInputFormatter.digitsOnly,
        ],
        decoration: InputDecoration(
          enabledBorder: InputBorder.none,
          counterText: '',
        ),
        controller: controller,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 23,
        ),
      ),
    );
  }
}
