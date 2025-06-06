import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_instance/get_instance.dart';
import 'package:get/state_manager.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/visitor/controller/image_upload_controller.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../constants/app_colors.dart';
import '../constants/app_images.dart';
import '../navigation/route_manager.dart';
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
        scaffoldKey.currentState?.openDrawer();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          20.height,
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  GetStorage()
                          .read(LocalStorageKeyStrings.userName.toString())
                          ?.toString()
                          .capitalizeFirst() ??
                      "Raosaheb Ghuge",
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
              Text(
                "${GetStorage().read(LocalStorageKeyStrings.roleName.toString())?.toString().capitalizeFirst() ?? "Team Leader,"} ,",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              5.width,
              Expanded(
                child: Text(
                  GetStorage()
                          .read(LocalStorageKeyStrings.clientName.toString())
                          ?.toString()
                          .capitalizeFirst() ??
                      " Bhanudas Dere English Medium SchoolBhanudas Dere English Medium School",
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

  /// Builds a notification icon with badge showing count
  Widget _buildNotificationIcon(BuildContext context, String asset, int count) {
    return Stack(
      children: [
        InkWell(
          onTap: () {
            LocalStorageKeyStrings.appNavKey.currentContext
                ?.push(AppRouter.notificationScreen);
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
                LocalStorageKeyStrings.appNavKey.currentContext
                    ?.push(AppRouter.notificationScreen);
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

  /// Creates a circular profile image
  Widget _buildProfileImage() {
    final ImageUploadController imageUploadController =
        Get.find<ImageUploadController>();

    return GetBuilder<ImageUploadController>(
        id: "profileImage",
        builder: (controller) {
          String profileImageUrl = imageUploadController.uploadedImageUrl;
         
          return InkWell(
            onTap: () {
              LocalStorageKeyStrings.appNavKey.currentContext
                  ?.push(AppRouter.profileScreen);
            },
            child: Container(
              height: 28,
              width: 28,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.antiAlias,
              child: profileImageUrl != null && profileImageUrl.isNotEmpty
                  ? (profileImageUrl.startsWith('http')
                      ? Image.network(profileImageUrl, fit: BoxFit.cover)
                      : Image.file(File(profileImageUrl), fit: BoxFit.cover))
                  : Image.network(
                      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSAzBE_P3rPclK8gJnC-y1Mq7kNOvyL8yUHlg&s",
                      fit: BoxFit.cover,
                    ),
            ),
          );
        });
  }
}
