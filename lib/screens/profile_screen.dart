import 'package:flutter/material.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/card/profile_cards/profile_control_card.dart';
import 'package:repsync/widget/card/profile_cards/profile_header_card.dart';
import 'package:repsync/widget/card/profile_cards/weight_change_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: const SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(15),
          child: Column(
            children: [
              ProfileHeaderCard(),
              SizedBox(height: 20),
              WeightTelemetryCard(),
              SizedBox(height: 20),
              ProfileControlCard(),
            ],
          ),
        ),
      ),
    );
  }
}