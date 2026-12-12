import 'package:flutter/material.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/card/card_widget.dart';
import 'package:repsync/widget/text/text_custom_styles.dart';

class MacroCard extends StatelessWidget {
  const MacroCard({
    super.key,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatsGrams,
    required this.fiberGrams,
    required this.totalCalories,
  });
  final int proteinGrams;
  final int carbsGrams;
  final int fatsGrams;
  final int fiberGrams;
  final int totalCalories;
  @override
  Widget build(BuildContext context) {
    final int proKcal = proteinGrams * 4;
    final int choKcal = carbsGrams * 4;
    final int fatKcal = fatsGrams * 9;
    final int fibKcal = fiberGrams * 2; // ~2 kcal per gram of fiber

    final int proPct = ((proKcal / totalCalories) * 100).round();
    final int choPct = ((choKcal / totalCalories) * 100).round();
    final int fatPct = ((fatKcal / totalCalories) * 100).round();
    final int fibPct = ((fibKcal / totalCalories) * 100).round();

    return CardWidget(
      height: 520,
      color: AppColors.cardBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextHeader1(label: 'CALORIC SPLIT'),
          TextHeader2(
            label: 'Macro Distribution',
            textColor: Colors.white,
          ),
          SizedBox(
            height: 10,
          ),
          Row(
            children: [
              _buildBarSegment(flex: proPct, color: AppColors.proteinColor),
              SizedBox(
                width: 2,
              ),
              _buildBarSegment(flex: choPct, color: AppColors.carbColor),
              SizedBox(
                width: 2,
              ),
              _buildBarSegment(flex: fatPct, color: AppColors.fatColor),
              SizedBox(
                width: 2,
              ),
              _buildBarSegment(flex: fibPct, color: AppColors.fiberColor),
            ],
          ),
          SizedBox(
            height: 20,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMacroDetails(
                label: 'PRO',
                precent: proPct.toString(),
                color: AppColors.proteinColor,
              ),
              _buildMacroDetails(
                label: 'CHO',
                precent: choPct.toString(),
                color: AppColors.carbColor,
              ),
              _buildMacroDetails(
                label: 'FAT',
                precent: fatPct.toString(),
                color: AppColors.fatColor,
              ),
              _buildMacroDetails(
                label: 'FIB',
                precent: fibPct.toString(),
                color: AppColors.fiberColor,
              ),
            ],
          ),
          SizedBox(
            height: 20,
          ),
          BuildMacroCard(
            icon: Icons.fitness_center,
            label: 'Protein',
            details: 'Meat, Eggs, etc',
            number: proteinGrams.toString(),
            macroDetails: '$proKcal kcal • $proPct%',
            bgColor: Color(0xff505b2e),
            textColor: AppColors.proteinColor,
          ),
          SizedBox(
            height: 5,
          ),
          BuildMacroCard(
            icon: Icons.flash_on_outlined,
            label: 'Carbohydrates',
            details: 'Potatoes, Rice, etc',
            number: carbsGrams.toString(),
            macroDetails: '$choKcal kcal • $choPct%',
            bgColor: Color(0xff364f55),
            textColor: AppColors.carbColor,
          ),
          SizedBox(
            height: 5,
          ),
          BuildMacroCard(
            icon: Icons.water_drop_outlined,
            label: 'Healthy Fats',
            details: 'Olive oil, Avocado, etc',
            number: fatsGrams.toString(),
            macroDetails: '$fatKcal kcal • $fatPct%',
            bgColor: Color(0xff2d4a43),
            textColor: AppColors.fatColor,
          ),
          SizedBox(height: 5,),
          BuildMacroCard(
            icon: Icons.eco_outlined,
            label: 'Fibers',
            details: 'Cucumbers, Lentils, etc',
            number: fiberGrams.toString(),
            macroDetails: '$fibKcal kcal • $fibPct%',
            bgColor: Color(0xFF333539),
            textColor: Colors.white,
          ),
        ],
      ),
    );
  }
}

Widget _buildBarSegment({required int flex, required Color color}) {
  return Expanded(
    flex: flex,
    child: Container(
      height: 17,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    ),
  );
}

Widget _buildMacroDetails({
  required String label,
  required String precent,
  required Color color,
}) {
  return Row(
    children: [
      Icon(
        Icons.circle,
        size: 13,
        color: color,
      ),
      const SizedBox(
        width: 6,
      ),
      Text(
        '$label $precent%',
        style: TextStyle(
          color: AppColors.mainTextColor1,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  );
}

class BuildMacroCard extends StatelessWidget {
  const BuildMacroCard({
    super.key,
    required this.icon,
    required this.label,
    required this.details,
    required this.number,
    required this.macroDetails,
    required this.bgColor,
    required this.textColor,
  });
  final IconData icon;
  final String label;
  final String details;
  final String number;
  final String macroDetails;
  final Color bgColor;
  final Color textColor;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10),
      width: double.infinity,
      height: 73,
      decoration: BoxDecoration(
        color: Color(0xFF333539),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(3),
            ),
            child: Center(
              child: Icon(
                icon,
                color: textColor,
              ),
            ),
          ),
          SizedBox(
            width: 5,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextHeader2(
                label: label,
                textColor: Colors.white,
              ),
              TextHeader1(
                label: details,
                textSize: 12,
              ),
            ],
          ),
          Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  TextNumberHeader(
                    label: number,
                    textColor: textColor,
                    textSize: 25,
                  ),
                  Text(
                    'g',
                    style: TextStyle(
                      color: AppColors.mainTextColor1,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              TextHeader1(
                label: macroDetails,
                textSize: 12,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
