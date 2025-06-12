import 'package:flutter/material.dart';

import '../../../utils/constants/app_colors.dart';

class PassengerTileWidget extends StatelessWidget {
  final String name;
  final String location;
  final String imageUrl;
  final bool isOnboarded;
  final String? onboardedTime;
  final VoidCallback? onTap;

  const PassengerTileWidget({
    super.key,
    required this.name,
    required this.location,
    required this.imageUrl,
    this.isOnboarded = false,
    this.onboardedTime,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundImage: NetworkImage(imageUrl),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
                Text(
                  location,
                  style: const TextStyle(color: Colors.grey),
                ),
                if (isOnboarded && onboardedTime != null)
                  Text(
                    "Onboarded at $onboardedTime",
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isOnboarded
                    ? AppColors.parentBgColor
                    : Colors.grey.shade700,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isOnboarded ? "Onboarded" : "Onboard",
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
