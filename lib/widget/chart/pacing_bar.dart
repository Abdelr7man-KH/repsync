import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PacingBar extends StatelessWidget {
  final int consumed;
  final int target;
  final Color barColor;
  final Color accentTextColor;
  final Color trackColor;

  const PacingBar({
    super.key,
    required this.consumed,
    required this.target,
    this.barColor = const Color(0xFFC3F400),
    this.accentTextColor = const Color(0xFF34D399),
    this.trackColor = const Color(0xFF2E3136),
  });

  @override
  Widget build(BuildContext context) {
    const mutedText = Color(0xFF9CA3AF);
    final formatter = NumberFormat('#,###');
    final double progress = target > 0
        ? (consumed / target).clamp(0.0, 1.0)
        : 0.0;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: progress),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, animatedProgress, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  formatter.format(consumed),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.0,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '/ ${formatter.format(target)}',
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: animatedProgress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(10),
              backgroundColor: trackColor,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
            const SizedBox(height: 12),
            // RichText(
            //   text: TextSpan(
            //     children: [
            //       const TextSpan(
            //         text: 'PACING TARGET ',
            //         style: TextStyle(
            //           color: mutedText,
            //           fontSize: 11,
            //           fontWeight: FontWeight.w800,
            //           letterSpacing: 0.6,
            //         ),
            //       ),
            //       TextSpan(
            //         text: '$percentageMet% Met',
            //         style: TextStyle(
            //           color: accentTextColor,
            //           fontSize: 14,
            //           fontWeight: FontWeight.w800,
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
          ],
        );
      },
    );
  }
}
