import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:repsync/providers/log_provider.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/card/card_widget.dart';
import 'package:repsync/widget/text/text_custom_styles.dart';

class DateSelectionCard extends StatelessWidget {
  const DateSelectionCard({super.key});

  Future<void> _pickDate(
    BuildContext context,
    DateTime currentSelected,
    DateTime minDate,
  ) async {
    final now = DateTime.now();
    final safeInitial = currentSelected.isBefore(minDate)
        ? minDate
        : (currentSelected.isAfter(now) ? now : currentSelected);

    final picked = await showDatePicker(
      context: context,
      initialDate: safeInitial,
      firstDate: minDate, // Blocks dates before account creation
      lastDate: now,      // Blocks future dates
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.contentColorNeon,
              onPrimary: Colors.black,
              surface: AppColors.cardBackground,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && context.mounted) {
      context.read<LogProvider>().changeDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final logProvider = context.watch<LogProvider>();
    final selectedDate = logProvider.selectedDate;
    final canGoPrevious = logProvider.canGoPrevious;
    final canGoNext = logProvider.canGoNext;

    return CardWidget(
      height: 100,
      color: AppColors.cardBackground,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.max,
        children: [
          _buildIconButton(
            icon: Icons.arrow_back_ios_rounded,
            isEnabled: canGoPrevious,
            onPressed: canGoPrevious
                ? () => context.read<LogProvider>().previousDay()
                : null,
          ),
          const SizedBox(width: 20),
          IconButton(
            onPressed: () =>
                _pickDate(context, selectedDate, logProvider.minDate),
            icon: Icon(
              Icons.date_range_rounded,
              color: AppColors.contentColorNeon,
              size: 25,
            ),
          ),
          TextHeader2(
            label: DateFormat(' EEEE\n MMM d, y').format(selectedDate),
            textSize: 20,
            textColor: Colors.white,
          ),
          const SizedBox(width: 20),
          _buildIconButton(
            icon: Icons.arrow_forward_ios_rounded,
            isEnabled: canGoNext,
            onPressed: canGoNext
                ? () => context.read<LogProvider>().nextDay()
                : null,
          ),
        ],
      ),
    );
  }
}

Widget _buildIconButton({
  required IconData icon,
  required void Function()? onPressed,
  bool isEnabled = true,
}) {
  return Container(
    width: 35,
    height: 35,
    decoration: BoxDecoration(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(5),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(5),
      onTap: onPressed,
      child: Icon(
        icon,
        size: 25,
        color: isEnabled ? Colors.white : Colors.white24,
      ),
    ),
  );
}