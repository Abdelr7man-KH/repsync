import 'package:flutter/material.dart';
import 'package:repsync/resources/colors/appcolors.dart';

class SimpleIconButton extends StatelessWidget {
  const SimpleIconButton({
    super.key,
    required this.onTap,
    required this.icon,
    this.height = 55,
    this.width = 55,
    this.btnColor = AppColors.mainTextColor3,
    this.iconColor = AppColors.contentColorLightDark,
  });
  final VoidCallback onTap;
  final IconData icon;
  final double height;
  final double width;
  final Color btnColor;
  final Color iconColor;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: btnColor,
        borderRadius: BorderRadius.circular(5),
        // boxShadow: [BoxShadow(
        //   color: btnColor,
        //   blurRadius: 0,
        //   spreadRadius: 0
        // )]
      ),
      child: InkWell(
        onTap: onTap,
        child: Icon(icon,color: iconColor,size: 40,),
      ),
    );
  }
}
