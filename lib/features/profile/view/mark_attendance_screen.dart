import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../controller/profile_controller.dart';
import '../widgets/attendance_bottom_sheet_widget.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';

class MarkAttendanceScreen extends StatelessWidget {
  const MarkAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find<ProfileController>();

    if (!profileController.isMarkAttendanceInitialized) {
      profileController.isMarkAttendanceInitialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        profileController.initializeMarkAttendanceScreen();
      });
    }

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          profileController.resetMarkAttendanceFlag();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Stack(
          children: [
            const Column(
              children: [
                BackgroundImageWidget(
                  mobileHeightFactor: 0.25,
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),
              ],
            ),
            Column(
              children: [
                Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets.only(top: 20, left: 20, right: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HcNormalAppbarWidget(title: 'Mark Attendance'),
                        20.height,
                        
                        Text(
                          "USERS",
                          style: AppTextStyle.mediumHeader.copyWith(
                            fontSize: 15,
                            color: AppColors.white,
                          ),
                        ),
                        20.height,
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppColors.bottomBarBackColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.1),
                            ),
                          ),
                          child: TextField(
                            controller: profileController.searchController,
                            style: const TextStyle(color: Colors.white),
                            onChanged: (value) =>
                                profileController.searchUsers(value),
                            decoration: InputDecoration(
                              icon: const Icon(Icons.search,
                                  color: AppColors.textGreyColor),
                              hintText: "Search users...",
                              hintStyle: AppTextStyle.smallNormalText.copyWith(
                                color: AppColors.textGreyColor,
                              ),
                              border: InputBorder.none,
                              suffixIcon: profileController
                                      .searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear,
                                          color: Colors.white),
                                      onPressed: () {
                                        profileController.searchController
                                            .clear();
                                        profileController.searchUsers("");
                                      },
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        20.height,
                        Expanded(
                          child: GetBuilder<ProfileController>(
                            id: ProfileController.allUsersWidgetKey,
                            builder: (controller) {

                              if (controller.isUsersLoading &&
                                  controller.allUsers.isEmpty) {
                                return const Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.parentBgColor,
                                  ),
                                );
                              }

                              if (controller.allUsers.isEmpty &&
                                  !controller.isUsersLoading) {
                                return const Center(
                                  child: DataNotFoundButtonWidget(
                                    title: "No users found",
                                    des: "",
                                  ),
                                );
                              }

                              return RefreshIndicator(
                                onRefresh: controller.refreshUsers,
                                color: AppColors.parentBgColor,
                                child: ListView.separated(
                                  itemCount: controller.allUsers.length,
                                  padding: const EdgeInsets.only(bottom: 20),
                                  separatorBuilder: (context, index) =>
                                      12.height,
                                  itemBuilder: (context, index) {
                                    final user = controller.allUsers[index];

                                    return InkWell(
                                      onTap: () {
                                        controller
                                            .selectUserForAttendance(user);
                                        CommonBottomSheet.show(
                                          body:
                                              const AttendanceBottomSheetWidget(),
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color:
                                                Colors.white.withOpacity(0.1),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Stack(
                                              children: [
                                                CircleAvatar(
                                                  backgroundColor:
                                                      AppColors.cardBackgroundColor,
                                                      
                                                  child: Text(
                                                    profileController.getNanes(user.firstName,
                                                        user.lastName),
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                    
                                                  ),
                                                ),
                                                Positioned(
                                                  right: 0,
                                                  bottom: 0,
                                                  child: Container(
                                                    width: 11,
                                                    height: 11,
                                                    decoration: BoxDecoration(
                                                      color: controller.getAvailabilityColor(
                                                        user.userMappings.isNotEmpty
                                                            ? user.userMappings.first.userAvailability
                                                            : null,
                                                      ),
                                                      shape: BoxShape.circle,
                                                     
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            15.width,
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    [
                                                      user.firstName,
                                                      user.middleName
                                                                  ?.isNotEmpty ==
                                                              true
                                                          ? user.middleName
                                                          : null,
                                                      user.lastName,
                                                    ]
                                                        .whereType<String>()
                                                        .join(' '),
                                                    style: AppTextStyle
                                                        .mediumHeader
                                                        .copyWith(
                                                      color: Colors.white,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                  
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: FooterWidget(getStart: false),
                ),
                20.height,
              ],
            ),
          ],
        ),
      ),
    );
  }
}
