import 'package:flutter/material.dart';
import 'package:repsync/widget/button/normal_button.dart';
import 'package:repsync/widget/text/text_custom_styles.dart';

class WeightCard extends StatelessWidget {
  const WeightCard({
    super.key,
    required this.currentWeight,
    required this.targetWeight,
    required this.onCurrentWeightChanged,
    required this.onTargetWeightChanged,
  });
  final double currentWeight;
  final double targetWeight;
  final ValueChanged<double> onCurrentWeightChanged;
  final ValueChanged<double> onTargetWeightChanged;

  @override
  Widget build(BuildContext context) {
    const Color targetWeightColor = Color(0xFF4edea3);
    const Color weightColor = Colors.white;
    return Container(
      width: double.infinity,
      height: 230,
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
                  Icons.scale,
                  color: Color(0xFF10B981),
                  size: 20,
                ),
                SizedBox(
                  width: 5,
                ),
                TextHeader1(label: 'Bodyweight'.toUpperCase()),
                Spacer(),
                Container(
                  height: 25,
                  width: 120,
                  decoration: BoxDecoration(
                    color: Color(0xFF383e29),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Center(
                    child: Text(
                      'Deficit Focus'.toUpperCase(),
                      style: TextStyle(
                        color: Color(0xFFbbf400),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 5,
            ),
            Row(
              children: [
                BuildWeightCard(
                  title: 'current weight'.toUpperCase(),
                  value: currentWeight,
                  btnColor: const Color(0xFFCCFF00),
                  textColor: weightColor,
                  onChanged: onCurrentWeightChanged,
                ),
                SizedBox(
                  width: 10,
                ),
                BuildWeightCard(
                  title: 'Target Weight'.toUpperCase(),
                  value: targetWeight,
                  btnColor: targetWeightColor,
                  textColor: targetWeightColor,
                  onChanged: onTargetWeightChanged,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class BuildWeightCard extends StatelessWidget {
  const BuildWeightCard({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    required this.textColor,
    required this.btnColor,
  });
  final String title;
  final double value;
  final ValueChanged<double> onChanged;
  final Color textColor;
  final Color btnColor;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        width: 170,
        height: 150,
        decoration: BoxDecoration(
          color: Color(0xFF1a1c20),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(15, 20, 15, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextHeader1(
                label: title,
                textSize: 13,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  TextNumberHeader(
                    label: value.toString(),
                    textColor: textColor,
                    textSize: 30,
                  ),
                  SizedBox(
                    width: 5,
                  ),
                  TextHeader1(label: 'kg'),
                ],
              ),
              Row(
                children: [
                  NormalButton(
                    icon: Icons.remove,
                    onTap: (){
                      if(value >=40){
                        onChanged(value - 0.5);
                      }
                    },
                    width: 65,
                    height: 45,
                    btnColor: btnColor,
                  ),
                  Spacer(),
                  NormalButton(
                    icon: Icons.add,
                    onTap: (){
                      if(value <=240){
                        onChanged(value + 0.5);
                      }
                    },
                    width: 65,
                    height: 45,
                    btnColor: btnColor,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
