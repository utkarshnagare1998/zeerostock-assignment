import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../constants/app_colors.dart';
import '../constants/app_images.dart';
import '../navigation/route_manager.dart';
import '../themes/app_text_style.dart';
import 'package:go_router/go_router.dart';

class UserHeaderWidget extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;

  const UserHeaderWidget({super.key, required this.scaffoldKey});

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
                child: Text(GetStorage().read(LocalStorageKeyStrings.userName.toString())??"Raosaheb Ghuge",
                    style: AppTextStyle.largeHeader.copyWith(
                        color: AppColors.black,
                        fontSize: 34,
                        fontWeight: FontWeight.bold)),
              ),
              _buildIcon(
                context,
                AppImages.bellIcon,
              ),
              10.width,
              _buildProfileImage(),
            ],
          ),
          Row(
            children: [
              Text(
                "Team Leader,",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.whiteColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              5.width,
              Expanded(
                child: Text(
                  GetStorage().read(LocalStorageKeyStrings.clientName.toString())?? " Bhanudas Dere English Medium SchoolBhanudas Dere English Medium School",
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

  /// Builds an action icon with navigation
  Widget _buildIcon(BuildContext context, String asset) {
    return InkWell(
      onTap: () {
        LocalStorageKeyStrings.appNavKey.currentContext?.push(AppRouter.notificationScreen);
      },
      child: SvgPicture.asset(
        asset,
        height: 28,
        width: 28,
      ),
    );
  }

  /// Creates a circular profile image
  Widget _buildProfileImage() {
    return InkWell(
      onTap: (){
        LocalStorageKeyStrings.appNavKey.currentContext?.push(AppRouter.profileScreen);
      },
      child: Container(
        height: 28,
        width: 28,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          image: DecorationImage(
            image: NetworkImage(
                "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSAzBE_P3rPclK8gJnC-y1Mq7kNOvyL8yUHlg&s"),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
