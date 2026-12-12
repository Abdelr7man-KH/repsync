import 'package:flutter/material.dart';
import 'package:repsync/widget/button/selection_button.dart';
import 'package:repsync/widget/text/text_custom_styles.dart';

class GenderCard extends StatefulWidget {
  const GenderCard({
    super.key,
    required this.genderSelection,
    required this.onChange,
  });
  final String genderSelection;
  final ValueChanged<String>? onChange;
  @override
  State<StatefulWidget> createState() => _GenderCardState();
}

class _GenderCardState extends State<GenderCard> {
  late String _selectedGender;
  @override
  void initState() {
    super.initState();
    _selectedGender = widget.genderSelection;
  }

  void _selectGender(String gender) {
    setState(() => _selectedGender = gender);
    widget.onChange?.call(gender);
  }

  @override
  Widget build(BuildContext context) {
    const activeBgColor = Color(0xFFC3F400); // Bright neon green
    const activeTextColor = Color(0xFF1E2025); // Dark text on active
    const inactiveTextColor = Colors.white70;
    const containerBgColor = Color(0xFF1e2024); // Light text on inactive
    return Container(
      height: 100,
      width: 185,
      decoration: BoxDecoration(
        color: containerBgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 15, 10, 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                TextHeader1(label: 'Gender'.toUpperCase()),
                Spacer(),
                Icon(
                  Icons.wc,
                  color: Color(0xFFc4c9ac),
                  size: 20,
                ),
              ],
            ),
            SizedBox(
              height: 5,
            ),
            Container(
              width: 185,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(8, 4, 8, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: SelectionButton(
                        label: 'M',
                        isSelected: _selectedGender == 'M',
                        activeBg: activeBgColor,
                        activeText: activeTextColor,
                        inactiveText: inactiveTextColor,
                        onTap: () => _selectGender('M'),
                      ),
                    ),
                    Expanded(
                      child: SelectionButton(
                        label: 'F',
                        isSelected: _selectedGender == 'F',
                        activeBg: activeBgColor,
                        activeText: activeTextColor,
                        inactiveText: inactiveTextColor,
                        onTap: () => _selectGender('F'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}