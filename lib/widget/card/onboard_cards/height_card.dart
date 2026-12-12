import 'package:flutter/material.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/button/selection_button.dart';
import 'package:repsync/widget/text/text_custom_styles.dart';
import 'package:syncfusion_flutter_sliders/sliders.dart';
import 'package:syncfusion_flutter_core/theme.dart';

class HeightCard extends StatelessWidget {
  const HeightCard({
    super.key,
    required this.heightCm,
    required this.onHeightChanged,
    required this.onUnitChanged,
    required this.measurmentUnit,
  });
  final double heightCm;
  final String measurmentUnit;
  final ValueChanged<double> onHeightChanged;
  final ValueChanged<String> onUnitChanged;
  // void _changeMeasurement(String measurement) {
  //   setState(() {
  //     _selectedMeasurement = measurement;
  //   });
  // }

  // void _changeHeight(double value) {
  //   setState(() {
  //    _value =  _selectedMeasurement == 'CM' ? value:value * 2.54;
  //   });
  // }

  String _formatInchesToFtIn(double totalInches) {
    int feet = totalInches ~/ 12;
    int inches = (totalInches % 12).round();
    return "$feet'$inches\"";
  }

  double _isCm(double value) {
    return measurmentUnit == 'CM' ? value : value / 2.54;
  }

  @override
  Widget build(BuildContext context) {
    const activeSliderColor = Color(0xFFC3F400);
    const trackSliderColor = Color(0xFF181A1F);
    const activeLabelColor = Color(0xFFC4C9AC);

    const Color activeBg = Color(0xFF282a2e);
    const Color activeText = Color(0XFFbbf400);
    const Color inactiveText = Color(0xFFc4c9ac);
    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 20, 15, 20),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  Icons.straighten,
                  color: AppColors.mainTextColor2,
                  size: 20,
                ),
                SizedBox(
                  width: 5,
                ),
                TextHeader1(label: 'Height'.toUpperCase()),
                Spacer(),
                Container(
                  width: 100,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(2.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: SelectionButton(
                            label: 'CM',
                            isSelected: measurmentUnit == 'CM',
                            activeText: activeText,
                            inactiveText: inactiveText,
                            activeBg: activeBg,
                            buttonWidth: 10,
                            buttonHeight: 30,
                            buttonRadius: 4,
                            textSize: 16,
                            onTap: () => onUnitChanged('CM'),
                          ),
                        ),
                        Expanded(
                          child: SelectionButton(
                            label: 'FT/IN',
                            isSelected: measurmentUnit == 'FT/IN',
                            activeText: activeText,
                            inactiveText: inactiveText,
                            activeBg: activeBg,
                            buttonWidth: 10,
                            buttonHeight: 30,
                            buttonRadius: 4,
                            textSize: 16,
                            onTap: () => onUnitChanged('FT/IN'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 10,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                TextNumberHeader(
                  label: heightCm.round().toString(),
                  textColor: Colors.white,
                  textSize: 30,
                ),
                SizedBox(
                  width: 5,
                ),
                TextHeader1(label: 'cm'),
                Spacer(),
                TextNumberHeader(
                  label: _formatInchesToFtIn(heightCm / 2.54),
                  textColor: Color(0xFF4edea3),
                ),
              ],
            ),
            Center(
              child: _buildSlider(
                activeSliderColor: activeSliderColor,
                trackSliderColor: trackSliderColor,
                activeLabelColor: activeLabelColor,
                min: _isCm(140),
                max: _isCm(220),
                value: _isCm(heightCm),
                interval: measurmentUnit == 'CM' ? 40 : 15,
                onChange: onHeightChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildSlider({
  required Color activeSliderColor,
  required Color trackSliderColor,
  required Color activeLabelColor,
  required double value,
  required double min,
  required double max,
  required ValueChanged<double> onChange,
  required double interval,
}) {
  return SfSliderTheme(
    data: SfSliderThemeData(
      activeTrackColor: activeSliderColor,
      inactiveTrackColor: trackSliderColor,
      thumbColor: activeSliderColor,
      thumbRadius: 10,
      activeTrackHeight: 10,
      inactiveTrackHeight: 10,
      labelOffset: const Offset(0, 12),
      activeLabelStyle: TextStyle(
        color: activeLabelColor,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      inactiveLabelStyle: TextStyle(
        color: activeLabelColor,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    ),
    child: SfSlider(
      min: min,
      max: max,
      value: value,
      onChanged: (value) => onChange(value),
      showLabels: true,
      interval: interval,
    ),
  );
}
