import 'package:flutter/material.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/card/card_widget.dart';
import 'package:repsync/widget/text/text_custom_styles.dart';

class BiometricCard extends StatelessWidget {
  const BiometricCard({super.key,required this.currentBMI,required this.targetBMI});
  final double currentBMI;
  final double targetBMI;
  @override
  Widget build(BuildContext context) {
    return CardWidget(
      height: 250,
      color: AppColors.cardBackground,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Icon(
                Icons.broken_image_outlined,
                color: AppColors.contentColorCyan,
                size: 25,
              ),
              SizedBox(
                width: 10,
              ),
              Text(
                'Biometric\nTelemtry',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  height: 1.15,
                ),
              ),
              Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 25),
                child: TextHeader1(label: 'CURRENT'),
              ),
              SizedBox(
                width: 10,
              ),
              Text(
                'BMI\n${currentBMI.toStringAsFixed(1)}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  height: 1.15,
                ),
              ),
            ],
          ),
          SizedBox(
            height: 30,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Icon(
                Icons.circle,
                color: AppColors.mainTextColor2,
                size: 10,
              ),
              SizedBox(
                width: 5,
              ),
              Text(
                'Your Target',
                style: TextStyle(
                  color: AppColors.mainTextColor1,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(
                width: 10,
              ),
              Icon(
                Icons.circle,
                color: Colors.white,
                size: 10,
              ),
              SizedBox(
                width: 5,
              ),
              Text(
                'Current',
                style: TextStyle(
                  color: AppColors.mainTextColor1,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(
            height: 10,
          ),
          SegmentedRangeBar(
            currentValue: double.parse(currentBMI.toStringAsFixed(1)),
            goalValue: double.parse(targetBMI.toStringAsFixed(1)),
          ),
          SizedBox(
            height: 20,
          ),
          Row(
            children: [
              Icon(
                Icons.circle,
                color: AppColors.mainTextColor2,
                size: 12,
              ),
              SizedBox(
                width: 5,
              ),
              Text('Target Healthy Range: 18.5 - 24.9',style: TextStyle(color: AppColors.mainTextColor1,fontSize: 15,letterSpacing: -0.5),),
              Spacer(),
              Text('Target BMI ${double.parse(targetBMI.toStringAsFixed(1))}',style: TextStyle(color: AppColors.mainTextColor2,fontSize: 15,letterSpacing: -0.5,fontWeight: FontWeight.w600),),
            ],
          ),
        ],
      ),
    );
  }
}

class SegmentedRangeBar extends StatelessWidget {
  final double minValue;
  final double maxValue;
  final double goalValue;
  final double currentValue;

  const SegmentedRangeBar({
    super.key,
    this.minValue = 15.0,
    this.maxValue = 35,
    this.goalValue = 25,
    this.currentValue = 26,
  });

  @override
  Widget build(BuildContext context) {
    const double barHeight = 12.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. MULTI-COLOR SEGMENTED BAR TRACK
        ClipRRect(
          borderRadius: BorderRadius.circular(barHeight / 2),
          child: SizedBox(
            height: barHeight,
            child: Row(
              children: [
                // Underweight / Low
                Expanded(
                  flex: 35,
                  child: Container(color: Color(0xFF145337)),
                ),
                // Normal / Optimal
                Expanded(
                  flex: 65,
                  child: Container(color: Color(0xFF00A86B)),
                ),
                // Overweight / High
                Expanded(
                  flex: 50,
                  child: Container(color: Color(0xFF88B000)),
                ),
                // Obese / Extreme
                Expanded(
                  flex: 50,
                  child: Container(color: Color(0xFF8B0000)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),

        // 2. DYNAMIC POINTER INDICATORS
        LayoutBuilder(
          builder: (context, constraints) {
            final double trackWidth = constraints.maxWidth;

            // Calculate percentage locations (0.0 to 1.0)
            final double goalRatio =
                ((goalValue - minValue) / (maxValue - minValue)).clamp(
                  0.0,
                  1.0,
                );
            final double currentRatio =
                ((currentValue - minValue) / (maxValue - minValue)).clamp(
                  0.0,
                  1.0,
                );

            return SizedBox(
              height: 35, // Height for triangles + text
              width: trackWidth,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // GOAL Pointer (Green Triangle + GOAL 24.1)
                  _buildPointer(
                    positionX: trackWidth * goalRatio,
                    label: '$goalValue',
                    color: AppColors.mainTextColor2,
                  ),

                  // CURRENT Pointer (White Triangle + 26.7)
                  _buildPointer(
                    positionX: trackWidth * currentRatio,
                    label: '$currentValue',
                    color: Colors.white,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  // Helper widget to draw upward triangle and value label
  Widget _buildPointer({
    required double positionX,
    required String label,
    required Color color,
  }) {
    const double pointerWidth = 80.0; // Width reserved for label alignment

    return Positioned(
      left:
          positionX -
          (pointerWidth / 2), // Center pointer at calculated position
      top: 0,
      child: SizedBox(
        width: pointerWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Upward Triangle Arrow
            CustomPaint(
              size: const Size(10, 6),
              painter: TrianglePainter(color: color),
            ),
            const SizedBox(height: 4),
            // Value Label
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Custom Painter for Upward Pointer Triangle
class TrianglePainter extends CustomPainter {
  final Color color;

  TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(size.width / 2, 0) // Top center tip
      ..lineTo(0, size.height) // Bottom left
      ..lineTo(size.width, size.height) // Bottom right
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
