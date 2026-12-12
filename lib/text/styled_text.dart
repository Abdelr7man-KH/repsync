import 'package:flutter/material.dart';
enum Weight{
  bold(FontWeight.bold),
  normal(FontWeight.normal);
  final FontWeight weight;
  const Weight(this.weight);
}
class StyledText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color fontColor;
  final Weight fontWeight;
  const StyledText({
    super.key,
    required this.text,
    required this.fontSize,
    required this.fontColor,
    required this.fontWeight
  });

  @override
  Widget build(BuildContext context) {
    return(
      Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          color: fontColor,
          fontWeight: fontWeight.weight
        )
      )
    );
  }
}
