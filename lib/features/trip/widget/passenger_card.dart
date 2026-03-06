import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class PassengerTileWidget extends StatelessWidget {
  final String name;
  final String location;
  final String imageUrl;
  final bool isOnboarded;
  final bool isOffboarded; // New parameter for offboarded status
  final String? onboardedTime;
  final String? offboardedTime; // New parameter for offboarded time
  final VoidCallback? onTap;

  const PassengerTileWidget({
    super.key,
    required this.name,
    required this.location,
    required this.imageUrl,
    this.isOnboarded = false,
    this.isOffboarded = false, // Default to false
    this.onboardedTime,
    this.offboardedTime, // Add offboarded time parameter
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.bottomBarBackColor,
            AppColors.bottomBarBackColor.withValues(alpha:0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: Colors.white.withValues(alpha:0.1),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
      child: Row(
        children: [
          // Profile Image with improved styling
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isOnboarded 
                    ? AppColors.parentBgColor.withValues(alpha:0.5)
                    : isOffboarded
                        ? Colors.grey.withValues(alpha:0.3)
                        : Colors.white.withValues(alpha:0.2),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha:0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: imageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: imageUrl,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      color: isOffboarded ? Colors.grey.withValues(alpha:0.5) : null,
                      colorBlendMode: isOffboarded ? BlendMode.overlay : null,
                      placeholder: (context, url) => Container(
                        color: Colors.grey.shade300,
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.parentBgColor,
                            ),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey.shade400,
                        child: const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    )
                  : Container(
                      color: Colors.grey.shade400,
                      child: const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 16),
          
          // Passenger Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: isOffboarded 
                              ? Colors.grey.shade400 
                              : Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    // Show status badge for offboarded passengers
                    if (isOffboarded) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha:0.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "Offboarded",
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: Colors.grey.shade400,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
               6.height,
                Row(
                  children: [
                    Icon(
                      Icons.route,
                      color: isOffboarded 
                          ? Colors.grey.shade500 
                          : Colors.grey.shade400,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: isOffboarded 
                              ? Colors.grey.shade500 
                              : Colors.grey.shade300,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                
                // Show onboarded time when passenger is already onboarded
                if (isOnboarded && onboardedTime != null && onboardedTime!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        color: AppColors.parentBgColor.withValues(alpha:0.7),
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "Onboarded at $onboardedTime",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.parentBgColor.withValues(alpha:0.8),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
                
                // Show offboarded time when passenger is offboarded
                if (isOffboarded && offboardedTime != null && offboardedTime!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        color: Colors.grey.shade500,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "Offboarded at $offboardedTime",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: Colors.grey.shade500,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          
          // Conditional Action Button - Hide for offboarded passengers
          if (!isOffboarded) ...[
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(25),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      gradient: isOnboarded
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.orange.shade600,
                                Colors.orange.shade700,
                              ],
                            )
                          : LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.parentBgColor,
                                AppColors.parentBgColor.withValues(alpha:0.8),
                              ],
                            ),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: isOnboarded 
                            ? Colors.orange.shade400.withValues(alpha:0.3)
                            : AppColors.parentBgColor.withValues(alpha:0.3),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isOnboarded 
                              ? Colors.orange.shade400.withValues(alpha:0.3)
                              : AppColors.parentBgColor.withValues(alpha:0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isOnboarded ? Icons.person_remove : Icons.person_add,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isOnboarded ? "Offboard" : "Onboard",
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}