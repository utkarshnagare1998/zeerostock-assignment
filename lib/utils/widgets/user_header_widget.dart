import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/visitor/controller/image_upload_controller.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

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
    return InkWell(
      onTap: () {
        try {
          scaffoldKey.currentState?.openDrawer();
        } catch (e) {
          LoggerService.log("Error opening drawer: $e");
          // Fallback: try to open drawer using context
          try {
            Scaffold.of(context).openDrawer();
          } catch (e2) {
            LoggerService.log("Fallback drawer open failed: $e2");
          }
        } 
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!kIsWeb) 30.height,
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SvgPicture.asset(AppImages.appUserHeaderImageIcon),
              4.width,
              Expanded(
                child: Text(
                  _getSafeUserName(),
                  style: AppTextStyle.largeHeader.copyWith(
                    color: AppColors.black,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              _buildNotificationIcon(
                context,
                AppImages.bellIcon,
                0,
              ),
              10.width,
              _buildProfileImage(),
            ],
          ),
          Row(
            children: [
              50.width,
              Text(
                "${_getdesignationName()},",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Expanded(
                child: Text(
                  _getSafeClientName(),
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          3.height,
        ],
      ),
    );
  }

  /// Safe method to get user name with fallback
  String _getSafeUserName() {
    try {
      final storage = GetStorage();
      final userName = storage.read(LocalStorageKeyStrings.userName.toString());
      if (userName != null && userName.toString().isNotEmpty) {
        return userName.toString().toString().capitalizeEachWord() ?? userName.toString();
      }
    } catch (e) {
      LoggerService.log("Error reading user name: $e");
    }
    return "Welcome User";
  }

  /// Safe method to get role name with fallback
  String _getSafeRoleName() {
    try {
      final storage = GetStorage();
      final roleName = storage.read(LocalStorageKeyStrings.roleName.toString());
      if (roleName != null && roleName.toString().isNotEmpty) {
        return roleName.toString() ?? roleName.toString();
      }
    } catch (e) {
      LoggerService.log("Error reading role name: $e");
    }
    return "User";
  }
  String _getdesignationName() {
    try {
      final storage = GetStorage();
      final designationName =
          storage.read(LocalStorageKeyStrings.designationName.toString());
      if (designationName != null && designationName.toString().isNotEmpty) {
        return designationName.toString() ?? designationName.toString();
      }
    } catch (e) {
      LoggerService.log("Error reading designationName name: $e");
    }
    return "User";
  }

  /// Safe method to get client name with fallback
  String _getSafeClientName() {
    try {
      final storage = GetStorage();
      final clientName =
          storage.read(LocalStorageKeyStrings.clientName.toString());
      if (clientName != null && clientName.toString().isNotEmpty) {
        return clientName.toString() ?? clientName.toString();
      }
    } catch (e) {
      LoggerService.log("Error reading client name: $e");
    }
    return "Office Book App";
  }

  /// Builds a notification icon with badge showing count
  Widget _buildNotificationIcon(BuildContext context, String asset, int count) {
    return Stack(
      children: [
        InkWell(
          onTap: () {
            try {
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push(AppRoutes.notificationScreen);
            } catch (e) {
              LoggerService.log("Error navigating to notifications: $e");
              // Fallback navigation
              try {
                Navigator.of(context).pushNamed(AppRoutes.notificationScreen);
              } catch (e2) {
                LoggerService.log("Fallback notification navigation failed: $e2");
              }
            }
          },
          child: SvgPicture.asset(
            asset,
            height: 28,
            width: 28,
          ),
        ),
        if (count > 0)
          Positioned(
            right: 0,
            top: 0,
            child: InkWell(
              onTap: () {
                try {
                  LocalStorageKeyStrings.appNavKey.currentContext
                      ?.push(AppRoutes.notificationScreen);
                } catch (e) {
                  LoggerService.log("Error navigating to notifications from badge: $e");
                  try {
                    Navigator.of(context)
                        .pushNamed(AppRoutes.notificationScreen);
                  } catch (e2) {
                    LoggerService.log("Fallback badge navigation failed: $e2");
                  }
                }
              },
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 16,
                  minHeight: 16,
                ),
                child: Text(
                  count > 99 ? '99+' : count.toString(),
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Creates a circular profile image with safe controller access
  Widget _buildProfileImage() {
    return _buildSafeProfileImage();
  }

  /// Safe profile image builder that handles controller initialization
  Widget _buildSafeProfileImage() {
    ImageUploadController? controller;

    try {
      // Try to find existing controller
      controller = Get.find<ImageUploadController>();
    } catch (e) {
      LoggerService.log("ImageUploadController not found: $e");
      // Try to create and put controller
      try {
        controller = Get.put(ImageUploadController());
      } catch (e2) {
        LoggerService.log("Failed to create ImageUploadController: $e2");
        // Return fallback image
        return _buildDefaultProfileLogo();
      }
    }

    // If we have a controller, use GetBuilder
    if (controller != null) {
      return GetBuilder<ImageUploadController>(
        init: controller,
        id: "profileImage",
        builder: (ctrl) {
          try {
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

  /// Builds the actual profile image content
  Widget _buildProfileImageContent(String? profileImageUrl) {
    return InkWell(
      onTap: () {
        try {
          LocalStorageKeyStrings.appNavKey.currentContext
              ?.push(AppRoutes.profileScreen);
        } catch (e) {
          LoggerService.log("Error navigating to profile: $e");
          // Fallback navigation
          try {
            // You can use context from the build method or find it differently
            final context = Get.context;
            if (context != null) {
              Navigator.of(context).pushNamed(AppRoutes.profileScreen);
            }
          } catch (e2) {
            LoggerService.log("Fallback profile navigation failed: $e2");
          }
        }
      },
      child: Container(
        height: 28,
        width: 28,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
        ),
        clipBehavior: Clip.antiAlias,
        child: _buildImageWidget(profileImageUrl),
      ),
    );
  }

  /// Builds the image widget with proper error handling
  Widget _buildImageWidget(String? profileImageUrl) {
    try {
      if (profileImageUrl != null && profileImageUrl.isNotEmpty) {
        if (profileImageUrl.startsWith('http')) {
          return Image.network(
            profileImageUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              LoggerService.log("Network image error: $error");
              return _buildDefaultProfileLogo();
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              );
            },
          );
        } else {
          // Local file
          final file = File(profileImageUrl);
          if (file.existsSync()) {
            return Image.file(
              file,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                LoggerService.log("File image error: $error");
                return _buildDefaultProfileLogo();
              },
            );
          }
        }
      }
    } catch (e) {
      LoggerService.log("Error building image widget: $e");
    }

    return _buildDefaultProfileLogo();
  }

  /// Builds default profile logo (replaces the old default image)
  Widget _buildDefaultProfileLogo() {
    return InkWell(
      onTap: () {
        LocalStorageKeyStrings.appNavKey.currentContext
            ?.push(AppRoutes.profileScreen);
      },
      child: Container(
        height: 28,
        width: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [
              AppColors.parentBgColor.withOpacity(0.8),
              AppColors.parentBgColor.withOpacity(0.6),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: AppColors.backgroundColor.withOpacity(0.4),
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            _getUserInitials(),
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.black,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  /// Gets user initials for the profile logo
  String _getUserInitials() {
    try {
      final userName = _getSafeUserName();
      if (userName == "Welcome User") {
        return "OB"; // Office Book initials as fallback
      }

      final words = userName.trim().split(' ');
      if (words.length >= 2) {
        return (words[0][0] + words[1][0]).toUpperCase();
      } else if (words.isNotEmpty && words[0].isNotEmpty) {
        return words[0].substring(0, 1).toUpperCase();
      }
    } catch (e) {
      LoggerService.log("Error getting user initials: $e");
    }
    return "OB"; // Office Book initials as fallback
  }
}
