import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:repsync/models/body_mass_index.dart';
import 'package:repsync/models/nutrition_target.dart';

class TelemetryCard extends StatelessWidget {
  const TelemetryCard({
    super.key,
    required this.bmi,
    required this.tdee
  });
  final BodyMassIndex bmi;
  final DailyNutritionTarget tdee;
  @override
  Widget build(BuildContext context) {
    String formattedNumber = NumberFormat('#,##0').format(tdee.totalCaloriesIntake.round());
    return Container(
      width: double.infinity,
      height: 130,
      decoration: BoxDecoration(
        color: Color(0xFF282a2e),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 20, 15, 20),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  Icons.analytics_outlined,
                  color: Color(0xFFCCFF00),
                  size: 20,
                ),
                SizedBox(
                  width: 5,
                ),
                Text(
                  'Telemetry Diagnostic'.toUpperCase(),
                  style: TextStyle(
                    color: Color(0xFFc4c9ac),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Spacer(),
                Container(
                  height: 20,
                  width: 90,
                  decoration: BoxDecoration(
                    color: Color(0xFF383e29),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      'Active Sync',
                      style: TextStyle(
                        color: Color(0xFFbbf400),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 10,
            ),
            Row(
              children: [
                Text(
                  'Estimated BMI',
                  style: TextStyle(
                    color: Color(0xFFc4c9ac),
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
                Spacer(),
                Text(
                  'Baseline Maintenance',
                  style: TextStyle(
                    color: Color(0xFFc4c9ac),
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ],
            ),

            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  bmi.bmiValue.toStringAsFixed(1),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 25,
                  ),
                ),
                SizedBox(
                  width: 5,
                ),
                Text(
                  bmi.calculateBmi.name,
                  style: TextStyle(
                    color: Color(0xFFbbf400),
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                ),
                Spacer(),
                Text(
                  formattedNumber,
                  style: TextStyle(
                    color: Color(0xFFc3f400),
                    fontWeight: FontWeight.bold,
                    fontSize: 25,
                  ),
                ),
                SizedBox(
                  width: 3,
                ),
                Text(
                  'kcal',
                  style: TextStyle(
                    color: Color(0xFFc4c9ac),
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                  textAlign: TextAlign.start,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
