// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/material.dart';

// import '../../../utils/constants/app_colors.dart';
// import '../../../utils/themes/app_text_style.dart';

// class PassengerTileWidget extends StatelessWidget {
//   final String name;
//   final String location;
//   final String imageUrl;
//   final bool isOnboarded;
//   final String? onboardedTime;
//   final VoidCallback? onTap;

//   const PassengerTileWidget({
//     super.key,
//     required this.name,
//     required this.location,
//     required this.imageUrl,
//     this.isOnboarded = false,
//     this.onboardedTime,
//     this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.bottomBarBackColor,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       padding: const EdgeInsets.all(12),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 25,
//             backgroundImage: imageUrl.isNotEmpty 
//                 ? CachedNetworkImageProvider(imageUrl)
//                 : null,
//             child: imageUrl.isEmpty 
//                 ? const Icon(Icons.person, color: Colors.white)
//                 : null,
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   name,
//                   style: AppTextStyle.mediumNormalText.copyWith(
//                       color: Colors.white, fontWeight: FontWeight.bold),
//                 ),
//                 Text(
//                   location,
//                   style: AppTextStyle.mediumNormalText
//                       .copyWith(color: Colors.grey),
//                 ),
//                 // Show onboarded time when passenger is already onboarded (isOnboarded = true)
//                 if (isOnboarded && onboardedTime != null && onboardedTime!.isNotEmpty)
//                   Text(
//                     "Onboarded at $onboardedTime",
//                     style: AppTextStyle.mediumNormalText
//                         .copyWith(color: Colors.white70, fontSize: 12),
//                   ),
//               ],
//             ),
//           ),
//           const SizedBox(width: 12),
//           GestureDetector(
//             onTap: isOnboarded ? null : onTap, // Only clickable when not onboarded
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: BoxDecoration(
//                 color: isOnboarded
//                     ? Colors.grey.shade700 // Grey when already onboarded (disabled)
//                     : AppColors.parentBgColor, // Active color when can be onboarded
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Text(
//                 isOnboarded ? "Onboarded" : "Onboard", // Show correct text
//                 style: TextStyle(
//                   color: isOnboarded ? Colors.white70 : Colors.white,
//                   fontWeight: isOnboarded ? FontWeight.normal : FontWeight.bold,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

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
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.bottomBarBackColor,
            AppColors.bottomBarBackColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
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
                    ? AppColors.parentBgColor.withOpacity(0.5)
                    : Colors.white.withOpacity(0.2),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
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
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isOnboarded)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.parentBgColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.parentBgColor.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: AppColors.parentBgColor,
                              size: 12,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "Onboarded",
                              style: AppTextStyle.mediumNormalText.copyWith(
                                color: AppColors.parentBgColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                
                Row(
                  children: [
                    Icon(
                      Icons.route,
                      color: Colors.grey.shade400,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: Colors.grey.shade300,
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
                        color: AppColors.parentBgColor.withOpacity(0.7),
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "Onboarded at $onboardedTime",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.parentBgColor.withOpacity(0.8),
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
          
          // Action Button
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: isOnboarded ? null : onTap,
                borderRadius: BorderRadius.circular(25),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    gradient: isOnboarded
                        ? null
                        : LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.parentBgColor,
                              AppColors.parentBgColor.withOpacity(0.8),
                            ],
                          ),
                    color: isOnboarded ? Colors.grey.shade700 : null,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: isOnboarded 
                          ? Colors.grey.shade600
                          : AppColors.parentBgColor.withOpacity(0.3),
                      width: 1,
                    ),
                    boxShadow: isOnboarded
                        ? null
                        : [
                            BoxShadow(
                              color: AppColors.parentBgColor.withOpacity(0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isOnboarded ? Icons.check : Icons.person_add,
                        color: isOnboarded ? Colors.white60 : Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isOnboarded ? "Onboarded" : "Onboard",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: isOnboarded ? Colors.white60 : Colors.white,
                          fontWeight: isOnboarded ? FontWeight.w400 : FontWeight.w600,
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
      ),
    );
  }
}