import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:repsync/models/nutrition_target.dart';
import 'package:repsync/providers/log_provider.dart';
import 'package:repsync/providers/user_provider.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/widget/card/card_widget.dart';

class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({super.key});

  String _protocolLabel(FitnessGoal goal) {
    switch (goal) {
      case FitnessGoal.cutting:
        return 'CUTTINg';
      case FitnessGoal.maintaining:
        return 'MAINTAIN';
      case FitnessGoal.bulking:
        return 'BULKING';
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final logProvider = context.watch<LogProvider>();

    final account = userProvider.googleAccount;
    final target = userProvider.userArgs?.nutritionTarget;

    final String name = account?.displayName ?? 'RepSync Athlete';
    final String? photoUrl = account?.photoUrl;
    final int age = target?.age ?? 0;
    final int heightCm = target?.height.round() ?? 0;
    final String sex = target?.gender == Gender.female ? 'FEMALE' : 'MALE';
    final String protocol = _protocolLabel(userProvider.goal);

    final int targetCal = target?.targetCalories.round() ?? 0;
    final int adherencePct = targetCal > 0
        ? ((logProvider.totalCalories / targetCal) * 100).clamp(0, 100).round()
        : 0;

    return CardWidget(
      height: 365,
      color: AppColors.cardBackground,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 1. Profile Picture with Neon Border & Badge
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.contentColorNeon,
                    width: 2,
                  ),
                  color: AppColors.primary,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: photoUrl != null && photoUrl.isNotEmpty
                      ? Image.network(photoUrl, fit: BoxFit.cover)
                      : Center(
                          child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : 'R',
                            style: const TextStyle(
                              color: AppColors.contentColorNeon,
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                ),
              ),
              Positioned(
                bottom: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.contentColorNeon,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    size: 16,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),

          // 2. Name + Verified Check + Subtitle
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.verified_rounded,
                    color: AppColors.contentColorNeon,
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'MODE • $protocol',
                style: const TextStyle(
                  color: AppColors.mainTextColor1,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),

          // 3. Streak / Best / Today's Pacing Strip
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatColumn(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: AppColors.contentColorNeon,
                  title: 'STREAK',
                  value: '${userProvider.streak}',
                  unit: 'd',
                  subtitle: 'Active Run',
                ),
                _StatColumn(
                  icon: Icons.military_tech_rounded,
                  iconColor: AppColors.proteinColor,
                  title: 'BEST',
                  value: '${userProvider.bestStreak}',
                  unit: 'd',
                  subtitle: 'Personal Record',
                ),
                _StatColumn(
                  icon: Icons.speed_rounded,
                  iconColor: AppColors.carbColor,
                  title: 'TODAY',
                  value: '$adherencePct',
                  unit: '%',
                  subtitle: 'Target Pace',
                ),
              ],
            ),
          ),

          // 4. Age, Sex & Stature Pills
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _InfoPill(
                    icon: Icons.cake_outlined,
                    label: 'Age: $age',
                  ),
                  const SizedBox(width: 8),
                  _InfoPill(
                    icon: sex == 'FEMALE'
                        ? Icons.female_rounded
                        : Icons.male_rounded,
                    label: 'Gender: $sex',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _InfoPill(
                icon: Icons.height_rounded,
                label: 'Height: $heightCm cm',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.unit,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final String unit;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: iconColor),
            const SizedBox(width: 4),
            Text(
              title,
              style: TextStyle(
                color: iconColor,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              TextSpan(
                text: unit,
                style: const TextStyle(
                  color: AppColors.mainTextColor1,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.mainTextColor1,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.contentColorNeon),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}