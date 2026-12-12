import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:repsync/database/repsync_database.dart';
import 'package:repsync/providers/log_provider.dart';
import 'package:repsync/providers/user_provider.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/card/analytics_cards/analytics_chart_card.dart';
import 'package:repsync/widget/card/analytics_cards/analytics_models.dart';
import 'package:repsync/widget/card/analytics_cards/analytics_selelctor_header.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  AnalyticsTab _activeTab = AnalyticsTab.nutrition;
  NutritionMetric _selectedMetric = NutritionMetric.calories;
  int _selectedDays = 7;

  bool _isLoading = true;
  Map<String, Map<String, double>> _nutritionHistory = {};
  Map<String, double> _weightHistory = {};

  LogProvider? _logProvider;
  UserProvider? _userProvider;
  int _lastKnownCalories = -1;
  double _lastKnownWeight = -1;

  @override
  void initState() {
    super.initState();
    _fetchAnalyticsData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final logProv = context.read<LogProvider>();
    if (_logProvider != logProv) {
      _logProvider?.removeListener(_onDataChanged);
      _logProvider = logProv;
      _lastKnownCalories = logProv.totalCalories;
      _logProvider!.addListener(_onDataChanged);
    }

    final userProv = context.read<UserProvider>();
    if (_userProvider != userProv) {
      _userProvider?.removeListener(_onDataChanged);
      _userProvider = userProv;
      _lastKnownWeight = userProv.currentWeight;
      _userProvider!.addListener(_onDataChanged);
    }
  }

  void _onDataChanged() {
    final currentCalories = _logProvider?.totalCalories ?? 0;
    final currentWeight = _userProvider?.currentWeight ?? 0;

    if (currentCalories != _lastKnownCalories ||
        currentWeight != _lastKnownWeight) {
      _lastKnownCalories = currentCalories;
      _lastKnownWeight = currentWeight;
      _fetchAnalyticsData();
    }
  }

  @override
  void dispose() {
    _logProvider?.removeListener(_onDataChanged);
    _userProvider?.removeListener(_onDataChanged);
    super.dispose();
  }

  DateTime _effectiveStartDate(DateTime createdAt) {
    final today = DateUtils.dateOnly(DateTime.now());
    final accountStart = DateUtils.dateOnly(createdAt);
    final rawStart = today.subtract(Duration(days: _selectedDays - 1));
    return rawStart.isBefore(accountStart) ? accountStart : rawStart;
  }

  Future<void> _fetchAnalyticsData() async {
    final userProvider = context.read<UserProvider>();
    final uid = userProvider.uid;
    if (uid == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    setState(() => _isLoading = true);

    final today = DateUtils.dateOnly(DateTime.now());
    final startDate = _effectiveStartDate(userProvider.createdAt);

    final nutrition = await RepsyncDatabase.instance.getNutritionHistory(
      userId: uid,
      startDate: startDate,
      endDate: today,
    );

    final weights = await RepsyncDatabase.instance.getWeightHistory(
      userId: uid,
      endDate: today,
    );

    if (!mounted) return;
    setState(() {
      _nutritionHistory = nutrition;
      _weightHistory = weights;
      _isLoading = false;
    });
  }

  double _getTargetForMetric(UserProvider userProvider) {
    final target = userProvider.userArgs?.nutritionTarget;
    if (_activeTab == AnalyticsTab.bodyweight) {
      return userProvider.targetWeight;
    }

    switch (_selectedMetric) {
      case NutritionMetric.calories:
        return target?.targetCalories.toDouble() ?? 2000;
      case NutritionMetric.protein:
        return target?.totalProteinIntake.toDouble() ?? 150;
      case NutritionMetric.carbs:
        return target?.totalCarbCalories.toDouble() ?? 200;
      case NutritionMetric.fats:
        return target?.totalFatsIntake.toDouble() ?? 65;
      case NutritionMetric.fibers:
        return target?.totalFiberIntake.toDouble() ?? 30;
    }
  }

  String _metricKey(NutritionMetric metric) {
    switch (metric) {
      case NutritionMetric.calories:
        return 'calories';
      case NutritionMetric.protein:
        return 'protein';
      case NutritionMetric.carbs:
        return 'carbs';
      case NutritionMetric.fats:
        return 'fat';
      case NutritionMetric.fibers:
        return 'fiber';
    }
  }

  List<DailyMetricPoint> _buildSeries(UserProvider userProvider) {
    final today = DateUtils.dateOnly(DateTime.now());
    final startDate = _effectiveStartDate(userProvider.createdAt);
    final int dayCount = today.difference(startDate).inDays + 1;

    // Seed carry-forward weight from earliest known entry or startWeight
    double lastKnownWeight = userProvider.startWeight;
    for (final entry in _weightHistory.entries) {
      final entryDate = DateTime.parse(entry.key);
      if (entryDate.isBefore(startDate)) {
        lastKnownWeight = entry.value;
      }
    }

    final List<DailyMetricPoint> points = [];
    for (int i = 0; i < dayCount; i++) {
      final day = startDate.add(Duration(days: i));
      final dateKey = DateFormat('yyyy-MM-dd').format(day);

      if (_activeTab == AnalyticsTab.bodyweight) {
        final loggedWeight = _weightHistory[dateKey];
        if (loggedWeight != null) {
          lastKnownWeight = loggedWeight;
        }
        points.add(
          DailyMetricPoint(
            date: day,
            value: lastKnownWeight,
            hasData: loggedWeight != null,
          ),
        );
      } else {
        final dayMacros = _nutritionHistory[dateKey];
        final double val = dayMacros?[_metricKey(_selectedMetric)] ?? 0.0;
        points.add(
          DailyMetricPoint(
            date: day,
            value: val,
            hasData: dayMacros != null && val > 0,
          ),
        );
      }
    }
    return points;
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final points = _buildSeries(userProvider);
    final targetValue = _getTargetForMetric(userProvider);

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              AnalyticsSelectorHeader(
                activeTab: _activeTab,
                selectedMetric: _selectedMetric,
                selectedDays: _selectedDays,
                onSelectMetric: (metric) {
                  setState(() {
                    _activeTab = AnalyticsTab.nutrition;
                    _selectedMetric = metric;
                  });
                },
                onSelectBodyweight: () {
                  setState(() => _activeTab = AnalyticsTab.bodyweight);
                },
                onSelectDays: (days) {
                  if (days == _selectedDays) return;
                  setState(() => _selectedDays = days);
                  _fetchAnalyticsData();
                },
              ),
              const SizedBox(height: 16),
              if (_isLoading)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 80),
                  child: CircularProgressIndicator(
                    color: AppColors.contentColorNeon,
                  ),
                )
              else
                AnalyticsChartCard(
                  activeTab: _activeTab,
                  selectedMetric: _selectedMetric,
                  points: points,
                  targetValue: targetValue,
                  selectedDays: _selectedDays,
                ),
            ],
          ),
        ),
      ),
    );
  }
}