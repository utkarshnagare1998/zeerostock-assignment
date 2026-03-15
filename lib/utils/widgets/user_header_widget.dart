import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/visitor/controller/image_upload_controller.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../features/profile/controller/profile_controller.dart';
import '../constants/app_colors.dart';
import '../constants/app_images.dart';
import '../logger_service.dart';
import '../navigation/app_routes.dart';
import '../themes/app_text_style.dart';
import 'package:go_router/go_router.dart';

class UserHeaderWidget extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;

  const UserHeaderWidget({
    super.key,
    required this.scaffoldKey,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!kIsWeb) 40.height,
        // Main header row
        Row(
          children: [
            // Menu button with animation
            _buildMenuButton(context),
            16.width,
            // User info section
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Greeting and name
                  _buildGreetingSection(),
                  4.height,
                  // Designation and company
                  _buildSubtitleSection(),
                ],
              ),
            ),
            // Action buttons
            _buildActionButtons(context),
          ],
        ),
      ],
    );
  }

  Widget _buildMenuButton(BuildContext context) {
    return InkWell(
      onTap: () {
        try {
          scaffoldKey.currentState?.openDrawer();
        } catch (e) {
          LoggerService.log("Error opening drawer: $e");
          try {
            Scaffold.of(context).openDrawer();
          } catch (e2) {
            LoggerService.log("Fallback drawer open failed: $e2");
          }
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha:0.3),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha:0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: SvgPicture.asset(
          AppImages.appUserHeaderImageIcon,
          height: 24,
          width: 24,
          colorFilter: ColorFilter.mode(
            AppColors.black.withValues(alpha:0.7),
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }

  Widget _buildGreetingSection() {
    return Row(
      children: [
        // Greeting text
        Text(
          _getGreeting(),
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.black.withValues(alpha:0.6),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        4.width,
        // Animated emoji
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 800),
          builder: (context, value, child) {
            return Transform.scale(
              scale: 0.8 + (value * 0.2),
              child: Text(
                _getGreetingEmoji(),
                style: const TextStyle(fontSize: 16),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSubtitleSection() {
    return Row(
      children: [
        // User name with enhanced styling
        Expanded(
          child: Text(
            _getSafeUserName(),
            style: AppTextStyle.largeHeader.copyWith(
              color: AppColors.black,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        // Notification button
        _buildNotificationButton(context),
        12.width,
        // Profile image
        _buildProfileImage(),
      ],
    );
  }

  Widget _buildNotificationButton(BuildContext context) {
    return InkWell(
      onTap: () {
        try {
          LocalStorageKeyStrings.appNavKey.currentContext
              ?.push(AppRoutes.notificationScreen);
        } catch (e) {
          LoggerService.log("Error navigating to notifications: $e");
          try {
            Navigator.of(context).pushNamed(AppRoutes.notificationScreen);
          } catch (e2) {
            LoggerService.log("Fallback notification navigation failed: $e2");
          }
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha:0.3),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha:0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            SvgPicture.asset(
              AppImages.bellIcon,
              height: 24,
              width: 24,
              colorFilter: ColorFilter.mode(
                AppColors.black.withValues(alpha:0.7),
                BlendMode.srcIn,
              ),
            ),
            // Notification badge
            // Positioned(
            //   right: 0,
            //   top: 0,
            //   child: Container(
            //     height: 8,
            //     width: 8,
            //     decoration: BoxDecoration(
            //       color: Colors.red,
            //       shape: BoxShape.circle,
            //       border: Border.all(
            //         color: Colors.white,
            //         width: 1.5,
            //       ),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileImage() {
    return _buildSafeProfileImage();
  }

Widget _buildProfileImageContent(String? profileImageUrl) {
  final controller = Get.find<ProfileController>();
  
  return InkWell(
    onTap: () {
      try {
        LocalStorageKeyStrings.appNavKey.currentContext
            ?.push(AppRoutes.profileScreen);
      } catch (e) {
        LoggerService.log("Error navigating to profile: $e");
        try {
          final context = Get.context;
          if (context != null) {
            Navigator.of(context).pushNamed(AppRoutes.profileScreen);
          }
        } catch (e2) {
          LoggerService.log("Fallback profile navigation failed: $e2");
        }
      }
    },
    borderRadius: BorderRadius.circular(20),
    child: GetBuilder<ProfileController>(
      id: ProfileController.profileUserDataWidgetKey,
      builder: (_) {
        return SizedBox(
          height: 40,
          width: 40,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha:0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white,
                    width: 2.5,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: _buildImageWidget(profileImageUrl),
              ),
              if (controller.isUserAvailabilityEnabled)
                Positioned(
                  right: 2,
                  bottom: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _getAvailabilityColor(),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}
  Widget _buildImageWidget(String? profileImageUrl) {
    try {
      // Get the controller to check for file image
      ImageUploadController? controller;
      try {
        controller = Get.find<ImageUploadController>();
      } catch (e) {
        LoggerService.log("Controller not found in _buildImageWidget: $e");
      }

      // Priority 1: Show file image if available (for instant preview)
      if (controller?.currentImageFile != null) {
        return ClipOval(
          child: Image.file(
            controller!.currentImageFile!,
            width: 50,
            height: 50,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              LoggerService.log("File image error: $error");
              return _buildDefaultProfileContent();
            },
          ),
        );
      }

      // Priority 2: Show network image if available
      if (profileImageUrl != null && profileImageUrl.isNotEmpty) {
        if (profileImageUrl.startsWith('http')) {
          return ClipOval(
            child: Image.network(
              profileImageUrl,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                LoggerService.log("Network image error: $error");
                return _buildDefaultProfileContent();
              },
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.parentBgColor,
                    ),
                  ),
                );
              },
            ),
          );
        } else {
          final file = File(profileImageUrl);
          if (file.existsSync()) {
            return ClipOval(
              child: Image.file(
                file,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  LoggerService.log("File image error: $error");
                  return _buildDefaultProfileContent();
                },
              ),
            );
          }
        }
      }
    } catch (e) {
      LoggerService.log("Error building image widget: $e");
    }

    // Priority 3: Show default profile content
    return _buildDefaultProfileContent();
  }

Widget _buildSafeProfileImage() {
  ImageUploadController? controller;

  try {
    controller = Get.find<ImageUploadController>();
  } catch (e) {
    LoggerService.log("ImageUploadController not found: $e");
    try {
      controller = Get.put(ImageUploadController());
    } catch (e2) {
      LoggerService.log("Failed to create ImageUploadController: $e2");
      return _buildDefaultProfileLogo();
    }
  }

  if (controller != null) {
    return GetBuilder<ImageUploadController>(
      init: controller,
      id: "profileImage",
      builder: (ctrl) {
        try {
          // Show loading indicator if uploading
          if (ctrl.isLoading) {
            return Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.withValues(alpha:0.3),
                border: Border.all(
                  color: Colors.white,
                  width: 2.5,
                ),
              ),
              child: const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.parentBgColor,
                  ),
                ),
              ),
            );
          }

          return _buildProfileImageContent(ctrl.uploadedImageUrl);
        } catch (e) {
          LoggerService.log("Error building profile image content: $e");
          return _buildDefaultProfileLogo();
        }
      },
    );
  } else {
    return _buildDefaultProfileLogo();
  }
}

Widget _buildDefaultProfileLogo() {
  final controller = Get.find<ProfileController>();
  
  return InkWell(
    onTap: () {
      LocalStorageKeyStrings.appNavKey.currentContext
          ?.push(AppRoutes.profileScreen);
    },
    borderRadius: BorderRadius.circular(20),
    child: GetBuilder<ProfileController>(
      id: ProfileController.profileUserDataWidgetKey,
      builder: (_) {
        return SizedBox(
          height: 40,
          width: 40,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      AppColors.parentBgColor.withValues(alpha:0.9),
                      AppColors.parentBgColor.withValues(alpha:0.7),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha:0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white,
                    width: 2.5,
                  ),
                ),
                child: _buildDefaultProfileContent(),
              ),
              if (controller.isUserAvailabilityEnabled)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _getAvailabilityColor(),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}

Widget _buildDefaultProfileContent() {
  return Container(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        colors: [
          AppColors.parentBgColor.withValues(alpha:0.9),
          AppColors.parentBgColor.withValues(alpha:0.7),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Center(
      child: Text(
        _getUserInitials(),
        style: AppTextStyle.mediumNormalText.copyWith(
          color: AppColors.black,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );
}

  // Helper methods
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return "Good Morning";
    } else if (hour < 17) {
      return "Good Afternoon";
    } else {
      return "Good Evening";
    }
  }

  String _getGreetingEmoji() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return "🌅";
    } else if (hour < 17) {
      return "☀️";
    } else {
      return "🌙";
    }
  }

  String _getSafeUserName() {
    try {
      final storage = GetStorage();
      final userName = storage.read(LocalStorageKeyStrings.userName.toString());
      if (userName != null && userName.toString().isNotEmpty) {
        return userName.toString().capitalizeEachWord();
      }
    } catch (e) {
      LoggerService.log("Error reading user name: $e");
    }
    return "Welcome User";
  }

  // String _getdesignationName() {
  //   try {
  //     final storage = GetStorage();
  //     final designationName =
  //         storage.read(LocalStorageKeyStrings.designationName.toString());
  //     if (designationName != null && designationName.toString().isNotEmpty) {
  //       return designationName.toString();
  //     }
  //   } catch (e) {
  //     LoggerService.log("Error reading designationName name: $e");
  //   }
  //   return "User";
  // }

  // String _getSafeClientName() {
  //   try {
  //     final storage = GetStorage();
  //     final clientName =
  //         storage.read(LocalStorageKeyStrings.clientName.toString());
  //     if (clientName != null && clientName.toString().isNotEmpty) {
  //       return clientName.toString();
  //     }
  //   } catch (e) {
  //     LoggerService.log("Error reading client name: $e");
  //   }
  //   return "Office Book App";
  // }

  String _getUserInitials() {
    try {
      final userName = _getSafeUserName();
      if (userName == "Welcome User") {
        return "OB";
      }

      final words = userName.trim().split(' ');
      if (words.length >= 2) {
        return (words[1][0] + words[2][0]).toUpperCase();
      } else if (words.isNotEmpty && words[0].isNotEmpty) {
        return words[0].substring(0, 1).toUpperCase();
      }
    } catch (e) {
      LoggerService.log("Error getting user initials: $e");
    }
    return "OB";
  }

  Color _getAvailabilityColor() {
    try {
      final availability = GetStorage().read('user_availability') ?? 1;
      
      switch (availability) {
        case 1: 
          return Colors.green;
        case 0:
          return Colors.grey;
        case 2: 
          return Colors.orange;
        case 3: 
          return Colors.red;
        default:
          return Colors.green;
      }
    } catch (e) {
      LoggerService.log("Error getting availability color: $e");
      return Colors.green;
    }
  }
}
