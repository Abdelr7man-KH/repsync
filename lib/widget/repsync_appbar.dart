import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:repsync/providers/user_provider.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/resources/paths/resource_path.dart';

class RepSyncAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onProfileTap;

  const RepSyncAppBar({
    super.key,
    required this.title,
    this.onProfileTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(70);

  @override
  Widget build(BuildContext context) {
    const neonAccent = Color(0xFFC3F400);
    const darkBackground = AppColors.primary;

    final userProvider = context.watch<UserProvider>();
    final account = userProvider.googleAccount;
    final int streakCount = userProvider.streak;
    final String? photoUrl = account?.photoUrl;
    final String displayName = account?.displayName ?? 'R';

    return AppBar(
      backgroundColor: darkBackground,
      shadowColor: const Color(0xFF0d0f12).withValues(alpha: 0.5),
      elevation: 1,
      toolbarHeight: 70,
      titleSpacing: 16,
      title: Row(
        children: [
          // 1. App Logo
          SvgPicture.asset(
            ResourcePath.logo,
            width: 36,
            height: 36,
            colorFilter: const ColorFilter.mode(
              Color(0xFFC4C9AC),
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(width: 12),

          // 2. Title Section (REPSYNC + Current Screen Name)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'REPSYNC',
                style: TextStyle(
                  color: neonAccent,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        // 3. Live Streak Counter Chip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF1E2025),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.local_fire_department,
                color: neonAccent,
                size: 20,
              ),
              const SizedBox(width: 6),
              Text(
                '$streakCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),

        // 4. User Profile Avatar
        GestureDetector(
          onTap: onProfileTap,
          child: Container(
            padding: const EdgeInsets.all(1.5),
            decoration: const BoxDecoration(
              color: neonAccent,
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFF1E2025),
              backgroundImage:
                  (photoUrl != null && photoUrl.isNotEmpty)
                      ? NetworkImage(photoUrl)
                      : null,
              child: (photoUrl == null || photoUrl.isEmpty)
                  ? Text(
                      displayName.isNotEmpty
                          ? displayName[0].toUpperCase()
                          : 'R',
                      style: const TextStyle(
                        color: neonAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(width: 16),
      ],
    );
  }
}