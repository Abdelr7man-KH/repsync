import 'dart:math';
import 'package:flutter/material.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/card/card_widget.dart';
import 'package:repsync/widget/text/text_custom_styles.dart';

Widget _buildIconButton({
  required IconData icon,
  required Color color,
  required VoidCallback onPressed,
}) {
  return Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: const Color(0xff282a2e),
      borderRadius: BorderRadius.circular(5),
    ),
    child: IconButton(
      onPressed: onPressed,
      icon: Icon(
        icon,
        color: color,
        size: 30,
      ),
    ),
  );
}

class LogCard extends StatefulWidget {
  const LogCard({
    super.key,
    required this.foodName,
    required this.numCal,
    required this.time,
    required this.meal,
    required this.onPressed,
    this.protein = 0,
    this.carbs = 0,
    this.fats = 0,
    this.fiber = 0,
  });

  final String foodName;
  final String numCal;
  final String time;
  final String meal;
  final int protein;
  final int carbs;
  final int fats;
  final int fiber;
  final void Function() onPressed;

  @override
  State<LogCard> createState() => _LogCardState();
}

class _LogCardState extends State<LogCard> {
  bool _isExpanded = false;

  Future<bool?> showDeleteConfirmationDialog({
    required BuildContext context,
    required String foodName,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF14161A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFF282A30), width: 1),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFFFB4AB),
                size: 24,
              ),
              SizedBox(width: 8),
              Text(
                'Delete Entry?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: RichText(
            text: TextSpan(
              style: const TextStyle(
                color: Color(0xFFC4C9AC),
                fontSize: 15,
                height: 1.4,
              ),
              children: [
                const TextSpan(text: 'Are you sure you want to remove '),
                TextSpan(
                  text: foodName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const TextSpan(text: ' from your intake history?'),
              ],
            ),
          ),
          actions: [
            // Cancel Button
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(
                'CANCEL',
                style: TextStyle(
                  color: Color(0xFFC4C9AC),
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            // Confirm Delete Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(0xFFFFB4AB).withValues(alpha: 0.15),
                foregroundColor: const Color(0xFFFFB4AB),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: Color(0xFFFFB4AB), width: 1),
                ),
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                'DELETE',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const titleStyle = TextStyle(
      fontSize: 18,
      color: Colors.white,
      fontWeight: FontWeight.w700,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // Measure wrapped text height so the card expands to fit any meal length
        final double availableTextWidth = max(
          120.0,
          constraints.maxWidth - 142.0,
        );
        final textPainter = TextPainter(
          text: TextSpan(text: widget.foodName, style: titleStyle),
          textDirection: Directionality.of(context),
        )..layout(maxWidth: availableTextWidth);

        final bool hasOverflow = textPainter.computeLineMetrics().length > 1;
        final double extraHeight = hasOverflow
            ? max(0.0, textPainter.height - 35.0) + 10.0
            : 0.0;
        final double targetHeight = 245.0 + (_isExpanded ? extraHeight : 0.0);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (!hasOverflow && !_isExpanded) return;
            setState(() => _isExpanded = !_isExpanded);
          },
          child: TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            tween: Tween<double>(end: targetHeight),
            builder: (context, animatedHeight, _) {
              return CardWidget(
                height: animatedHeight,
                color: AppColors.cardBackground,
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              widget.foodName,
                              style: titleStyle,
                              overflow: _isExpanded
                                  ? TextOverflow.visible
                                  : TextOverflow.ellipsis,
                              maxLines: _isExpanded ? null : 1,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            width: 100,
                            height: 35,
                            decoration: BoxDecoration(
                              color: const Color(0xff282a2e),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Center(
                              child: RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: widget.numCal,
                                      style: const TextStyle(
                                        color: AppColors.contentColorNeon,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const TextSpan(
                                      text: ' kcal',
                                      style: TextStyle(
                                        color: AppColors.contentColorNeon,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 16,
                            color: AppColors.mainTextColor1,
                          ),
                          const SizedBox(width: 3),
                          TextHeader1(label: '${widget.meal} • ${widget.time}'),
                          if (hasOverflow) ...[
                            const SizedBox(width: 6),
                            AnimatedRotation(
                              turns: _isExpanded ? 0.5 : 0.0,
                              duration: const Duration(milliseconds: 220),
                              child: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: AppColors.contentColorNeon,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 15),
                      _MacroBreakdownBar(
                        protein: widget.protein,
                        carbs: widget.carbs,
                        fats: widget.fats,
                        fiber: widget.fiber,
                      ),
                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _buildIconButton(
                            icon: Icons.delete_outline,
                            color: const Color(0xFFffb4ab),
                            onPressed: () async {
                              final bool? isConfirmed =
                                  await showDeleteConfirmationDialog(
                                context: context,
                                foodName: widget.foodName,
                              );
                              if (isConfirmed == true) {
                                widget.onPressed();
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _BuildVerticalDivider extends StatelessWidget {
  final Color color = const Color(0xFF282A30);

  const _BuildVerticalDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: color,
    );
  }
}

class _MacroBreakdownBar extends StatelessWidget {
  final int protein;
  final int carbs;
  final int fats;
  final int fiber;

  const _MacroBreakdownBar({
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.fiber,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(5),
      ),
      child: IntrinsicHeight(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildMetricItem(
                  value: '${protein}g',
                  label: 'PROTEIN',
                  labelColor: const Color(0xFFC3F400),
                ),
              ),
              const _BuildVerticalDivider(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildMetricItem(
                  value: '${carbs}g',
                  label: 'CARBS',
                  labelColor: const Color(0xFF34D399),
                ),
              ),
              const _BuildVerticalDivider(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildMetricItem(
                  value: '${fats}g',
                  label: 'FATS',
                  labelColor: const Color(0xFF67E8F9),
                ),
              ),
              const _BuildVerticalDivider(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildMetricItem(
                  value: '${fiber}g',
                  label: 'FIBER',
                  labelColor: const Color(0xFFC4C9AC),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricItem({
    required String value,
    required String label,
    required Color labelColor,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: labelColor,
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }
}