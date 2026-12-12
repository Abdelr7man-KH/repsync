import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:repsync/providers/log_provider.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/button/normal_button.dart';
import 'package:repsync/widget/card/dashboard_cards/date_selection_card.dart';
import 'package:repsync/widget/card/dashboard_cards/macronutrient_card.dart';
import 'package:repsync/widget/card/dashboard_cards/status_card.dart';
import 'package:repsync/widget/card/log_intake_cards/log_history_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<StatefulWidget> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final logProvider = context.watch<LogProvider>();

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              const DateSelectionCard(),
              const SizedBox(height: 20),
              const StatusCard(),
              const SizedBox(height: 20),
              ConfirmButton(
                icon: Icons.add_circle_outline_outlined,
                label: 'LOG INTAKE',
                onTap: () {
                  context.go('/log-intake');
                },
              ),
              const SizedBox(height: 20),
              const MacronutrientCard(),
              const SizedBox(height: 20),
              if (logProvider.isLoading)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: CircularProgressIndicator(
                    color: AppColors.contentColorNeon,
                  ),
                )
              else
                LogHistoryCard(
                  logs: logProvider.todayLog,
                  onDelete: (mealType, log) {
                    context.read<LogProvider>().deleteLog(mealType, log);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}