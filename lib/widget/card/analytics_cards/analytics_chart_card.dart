import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/card/analytics_cards/analytics_models.dart';
import 'package:repsync/widget/card/card_widget.dart';

class AnalyticsChartCard extends StatefulWidget {
  const AnalyticsChartCard({
    super.key,
    required this.activeTab,
    required this.selectedMetric,
    required this.points,
    required this.targetValue,
    required this.selectedDays,
  });

  final AnalyticsTab activeTab;
  final NutritionMetric selectedMetric;
  final List<DailyMetricPoint> points;
  final double targetValue;
  final int selectedDays;

  @override
  State<AnalyticsChartCard> createState() => _AnalyticsChartCardState();
}

class _AnalyticsChartCardState extends State<AnalyticsChartCard> {
  int _selectedIndex = 0;

  @override
  void didUpdateWidget(covariant AnalyticsChartCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedIndex >= widget.points.length) {
      _selectedIndex = max(0, widget.points.length - 1);
    }
  }

  String _formatNumber(double val, {bool isWeight = false}) {
    if (isWeight) return val.toStringAsFixed(1);
    return NumberFormat('#,###').format(val.round());
  }

String _formatYAxisLabel(double val, {required bool isWeight}) {
    if (isWeight) return '${val.toStringAsFixed(1)}kg';
    if (val >= 1000) return '${(val / 1000).toStringAsFixed(1)}k';
    return val.round().toString();
  }

  @override
  Widget build(BuildContext context) {
    final bool isBodyweight = widget.activeTab == AnalyticsTab.bodyweight;
    final String unit = isBodyweight ? 'kg' : widget.selectedMetric.unit;

    // 1. Summary Header Calculations
    final loggedPoints = widget.points.where((p) => p.hasData).toList();
    double headlineValue = 0;
    double trendDelta = 0;

    if (isBodyweight) {
      headlineValue =
          widget.points.isNotEmpty ? widget.points.last.value : widget.targetValue;
      final firstVal =
          widget.points.isNotEmpty ? widget.points.first.value : headlineValue;
      trendDelta = headlineValue - firstVal;
    } else {
      headlineValue = loggedPoints.isEmpty
          ? 0
          : loggedPoints.fold(0.0, (s, p) => s + p.value) / loggedPoints.length;
      trendDelta = headlineValue - widget.targetValue;
    }

    // 2. Y-Axis Bounds (keeps target line centered near the middle)
    final double maxPointVal = widget.points.fold(
      widget.targetValue,
      (m, p) => max(m, p.value),
    );
    final double minPointVal = isBodyweight
        ? widget.points.fold(
            widget.targetValue,
            (m, p) => p.value > 0 ? min(m, p.value) : m,
          )
        : 0.0;

final double minY = isBodyweight
        ? max(0.0, double.parse((minPointVal - 1.5).toStringAsFixed(1)))
        : 0.0;
    final double maxY = isBodyweight
        ? double.parse(
            max(widget.targetValue + 1.5, maxPointVal + 1.5).toStringAsFixed(1),
          )
        : max(widget.targetValue * 1.4, maxPointVal * 1.15);

    final double rangeY = max(1.0, maxY - minY);
    final double targetRatio =
        ((widget.targetValue - minY) / rangeY).clamp(0.05, 0.95);

    // 3. Selected Bar Telemetry
    final int safeIndex = widget.points.isEmpty
        ? 0
        : _selectedIndex.clamp(0, widget.points.length - 1);
    final DailyMetricPoint? selectedPoint =
        widget.points.isNotEmpty ? widget.points[safeIndex] : null;

    return CardWidget(
      height: 465,
      color: AppColors.cardBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // HEADER: Title + Average/Current Value + Target Pill & Trend Delta
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isBodyweight
                          ? 'BODY COMPOSITION TELEMETRY'
                          : '${widget.selectedMetric.label.toUpperCase()} PACE MONITOR',
                      style: TextStyle(
                        color: AppColors.mainTextColor1,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: _formatNumber(
                              headlineValue,
                              isWeight: isBodyweight,
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          TextSpan(
                            text: isBodyweight ? ' kg (now)' : ' $unit/avg',
                            style: TextStyle(
                              color: AppColors.mainTextColor1,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.contentColorNeon.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.contentColorNeon.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      'TARGET: ${_formatNumber(widget.targetValue, isWeight: isBodyweight)} ${unit.toUpperCase()}',
                      style: TextStyle(
                        color: AppColors.contentColorNeon,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        trendDelta <= 0
                            ? Icons.trending_down_rounded
                            : Icons.trending_up_rounded,
                        size: 14,
                        color: AppColors.contentColorNeon,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isBodyweight
                            ? '${trendDelta >= 0 ? '+' : ''}${trendDelta.toStringAsFixed(1)} kg (${widget.selectedDays}d)'
                            : '${trendDelta >= 0 ? '+' : ''}${trendDelta.round()} $unit ${trendDelta <= 0 ? 'deficit' : 'surplus'}',
                        style: TextStyle(
                          color: AppColors.contentColorNeon,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // CHART AREA: Y-Axis + Scrollable Animated Bars + Dashed Target Line
          SizedBox(
            height: 255,
            child: Row(
              children: [
                // Y-Axis Labels
                SizedBox(
                  width: 38,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 14, bottom: 26),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatYAxisLabel(maxY, isWeight: isBodyweight),
                          style: TextStyle(
                            color: AppColors.mainTextColor1,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _formatYAxisLabel(
                            minY + rangeY * 0.66,
                            isWeight: isBodyweight,
                          ),
                          style: TextStyle(
                            color: AppColors.mainTextColor1,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _formatYAxisLabel(
                            minY + rangeY * 0.33,
                            isWeight: isBodyweight,
                          ),
                          style: TextStyle(
                            color: AppColors.mainTextColor1,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _formatYAxisLabel(minY, isWeight: isBodyweight),
                          style: TextStyle(
                            color: AppColors.mainTextColor1,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Plot Canvas
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      const double topPad = 16;
                      const double bottomLabelHeight = 26;
                      final double plotHeight =
                          constraints.maxHeight - topPad - bottomLabelHeight;
                      final double targetBottom =
                          bottomLabelHeight + (plotHeight * targetRatio);

                      final double barSlotWidth = widget.points.length <= 7
                          ? constraints.maxWidth / max(1, widget.points.length)
                          : 42.0;

                      return Stack(
                        children: [
                          // Subtle horizontal grid lines
                          Positioned.fill(
                            top: topPad,
                            bottom: bottomLabelHeight,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: List.generate(
                                4,
                                (_) => Divider(
                                  height: 1,
                                  color: Colors.white.withValues(alpha: 0.06),
                                ),
                              ),
                            ),
                          ),

                          // Interactive Animated Bars
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            reverse: widget.points.length > 7,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: List.generate(
                                widget.points.length,
                                (index) {
                                  final point = widget.points[index];
                                  final bool isSelected = index == safeIndex;
                                  final bool isToday =
                                      DateUtils.isSameDay(
                                        point.date,
                                        DateTime.now(),
                                      );

                                  final double normalized = point.value <= minY
                                      ? 0.03
                                      : ((point.value - minY) / rangeY)
                                          .clamp(0.03, 1.0);
                                  final double barHeight =
                                      plotHeight * normalized;

                                  final bool isOverTarget =
                                      !isBodyweight &&
                                      point.value > widget.targetValue;

                                  Color barColor;
                                  if (isBodyweight) {
                                    barColor = isToday
                                        ? const Color(0xFF34D399)
                                        : AppColors.contentColorNeon;
                                  } else if (isOverTarget) {
                                    barColor = const Color(0xFFE5989B);
                                  } else {
                                    barColor =
                                        widget.selectedMetric.accentColor;
                                  }

                                  if (!isSelected && !isToday) {
                                    barColor = barColor.withValues(alpha: 0.82);
                                  }

                                  return GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () =>
                                        setState(() => _selectedIndex = index),
                                    child: SizedBox(
                                      width: barSlotWidth,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          // Selected White Indicator Dot
                                          AnimatedOpacity(
                                            duration: const Duration(
                                              milliseconds: 180,
                                            ),
                                            opacity: isSelected ? 1.0 : 0.0,
                                            child: Container(
                                              width: 5,
                                              height: 5,
                                              margin: const EdgeInsets.only(
                                                bottom: 4,
                                              ),
                                              decoration: const BoxDecoration(
                                                color: Colors.white,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ),

                                          // Animated Bar
                                          TweenAnimationBuilder<double>(
                                            duration: const Duration(
                                              milliseconds: 350,
                                            ),
                                            curve: Curves.easeOutCubic,
                                            tween: Tween<double>(
                                              end: barHeight,
                                            ),
                                            builder: (context, animatedH, _) {
                                              return Container(
                                                width: min(
                                                  26,
                                                  barSlotWidth * 0.62,
                                                ),
                                                height: animatedH,
                                                decoration: BoxDecoration(
                                                  color: barColor,
                                                  borderRadius:
                                                      const BorderRadius.vertical(
                                                    top: Radius.circular(6),
                                                  ),
                                                  boxShadow: isSelected
                                                      ? [
                                                          BoxShadow(
                                                            color: barColor
                                                                .withValues(
                                                              alpha: 0.45,
                                                            ),
                                                            blurRadius: 10,
                                                          ),
                                                        ]
                                                      : null,
                                                ),
                                              );
                                            },
                                          ),

                                          // X-Axis Day Label
                                          SizedBox(
                                            height: bottomLabelHeight,
                                            child: Center(
                                              child: Text(
                                                isToday
                                                    ? 'TODAY'
                                                    : DateFormat('d')
                                                        .format(point.date),
                                                style: TextStyle(
                                                  color: isSelected
                                                      ? AppColors
                                                          .contentColorNeon
                                                      : AppColors
                                                          .mainTextColor1,
                                                  fontSize:
                                                      isToday ? 9.5 : 11,
                                                  fontWeight: isSelected ||
                                                          isToday
                                                      ? FontWeight.w800
                                                      : FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),

                          // Middle Dashed Target Line + Label
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: targetBottom,
                            child: IgnorePointer(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 2),
                                    child: Text(
                                      '${isBodyweight ? 'GOAL' : 'TARGET'}: ${_formatNumber(widget.targetValue, isWeight: isBodyweight)} ${unit.toUpperCase()}',
                                      style: TextStyle(
                                        color: AppColors.contentColorNeon,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  CustomPaint(
                                    size: const Size(double.infinity, 1.5),
                                    painter: _DashedLinePainter(
                                      color: AppColors.contentColorNeon,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // FOOTER: Selected Bar Details Pill
          if (selectedPoint != null)
            _SelectedDayFooter(
              point: selectedPoint,
              targetValue: widget.targetValue,
              isBodyweight: isBodyweight,
              unit: unit,
            ),
        ],
      ),
    );
  }
}

class _SelectedDayFooter extends StatelessWidget {
  const _SelectedDayFooter({
    required this.point,
    required this.targetValue,
    required this.isBodyweight,
    required this.unit,
  });

  final DailyMetricPoint point;
  final double targetValue;
  final bool isBodyweight;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final String dateLabel = DateFormat('MMM d (EEE)').format(point.date);
    final String formattedVal = isBodyweight
        ? '${point.value.toStringAsFixed(1)} kg'
        : '${NumberFormat('#,###').format(point.value.round())} $unit';

    late final String badgeText;
    late final Color badgeColor;

    if (isBodyweight) {
      final double diff = point.value - targetValue;
      if (diff.abs() < 0.1) {
        badgeText = 'Goal Reached';
        badgeColor = const Color(0xFF34D399);
      } else {
        badgeText =
            '${diff > 0 ? '+' : ''}${diff.toStringAsFixed(1)} kg to Target';
        badgeColor = const Color(0xFFE5989B);
      }
    } else {
      final bool isUnder = point.value <= targetValue;
      badgeText = isUnder ? 'Under Target' : 'Over Target';
      badgeColor = isUnder ? const Color(0xFF34D399) : const Color(0xFFE5989B);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.contentColorNeon,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            dateLabel,
            style: TextStyle(
              color: AppColors.mainTextColor1,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            formattedVal,
            style: TextStyle(
              color: AppColors.contentColorNeon,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              badgeText,
              style: TextStyle(
                color: badgeColor,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;

    const double dashWidth = 5;
    const double dashSpace = 4;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset(min(startX + dashWidth, size.width), 0),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}