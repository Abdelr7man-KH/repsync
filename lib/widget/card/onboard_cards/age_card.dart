import 'package:flutter/material.dart';
import 'package:repsync/widget/button/normal_button.dart';
import 'package:repsync/widget/text/text_custom_styles.dart';

class AgeCard extends StatelessWidget {
  const AgeCard({super.key, required this.age, required this.onChanged});

  final int age;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      width: 185,
      decoration: BoxDecoration(
        color: Color(0xFF1e2024),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 15, 10, 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                TextHeader1(label: 'Age'.toUpperCase()),
                Spacer(),
                Icon(
                  Icons.date_range_outlined,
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
                    NormalButton(
                      icon: Icons.remove,
                      onTap: () {
                        if (age > 1) {
                          onChanged(age - 1);
                        }
                      },
                    ),
                    Spacer(),
                    Text(
                      age.toString(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Spacer(),
                    NormalButton(
                      icon: Icons.add,
                      onTap: () => onChanged(age + 1),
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
