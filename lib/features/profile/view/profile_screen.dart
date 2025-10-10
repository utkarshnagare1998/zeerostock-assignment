import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:get/instance_manager.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/visitor/controller/image_upload_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/background_profile_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../controller/profile_controller.dart';
import '../model/profile_user_model.dart';
import '../repo/profile_repo.dart';
import '../widgets/imformation_container_widget.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find<ProfileController>();
    final ProfileRepo service = ProfileRepo();
    String userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
    String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final roleName = GetStorage()
                      .read(LocalStorageKeyStrings.roleName)
                      .toString();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      profileController.getAllProfileUserData();
      service.getAdmissionUserData(clientId: clientId, userId: userId);
    });

    return GetBuilder<ProfileController>(
      id: ProfileController.profileUserDataWidgetKey,
      builder: (controller) {
        final profileData = controller.profileUserDataResponse;
        
        // Helper function to get current user mapping for specific client
        UserMapping? getCurrentUserMapping(
            String clientId, List<UserMapping> userMappings) {
          if (userMappings.isEmpty) return null;

          try {
            return userMappings.firstWhere(
              (mapping) => mapping.clientId == clientId,
            );
          } catch (e) {
            // If no match found, return first mapping as fallback
            return userMappings.first;
          }
        }

        return Scaffold(
          body:  GetBuilder<ProfileController>(
              id: ProfileController.profileUserDataWidgetKey,
              builder: (context) {
                return GetBuilder<ImageUploadController>(
                    id: "profileImage",
                    builder: (context) {
                      return BackgroundProfileWidget(
                        gender: profileController.profileUserDataResponse?.user?.gender,
                    backgroundImageUrl: GetStorage().read(LocalStorageKeyStrings.profileImage),
                        headerWidget: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              InkWell(
                            onTap: () =>
                                LocalStorageKeyStrings.appNavKey.currentContext?.pop(),
                                child: SvgPicture.asset(
                                  AppImages.backArrowIosIcon,
                                  height: 20,
                                  width: 20,
                                ),
                              ),
                              Row(
                                children: [
                                  InkWell(
                                onTap: () => controller.showImagePickerDialog(LocalStorageKeyStrings.appNavKey.currentContext!),
                                child: SvgPicture.asset(AppImages.cameraIcon),
                                  ),
                                  //15.width,
                                  // GestureDetector(
                                  //   onTap: () {
                                  // final userId = controller.profileUserDataResponse?.user?.id;
                                  //     LoggerService.log("user id $userId");

                                  //     if (userId != null) {
                                  //   controller.navigateToEditProfile(userId.toString());
                                  //     } else {
                                  //       LoggerService.log(
                                  //           "Error: userId is null - profile data not loaded");
                                  //       ToastServices.error("Error",
                                  //           "Profile data is loading. Please try again.");
                                  //     }
                                  //   },
                                  //   child: Container(
                                  //     padding: const EdgeInsets.all(8),
                                  //     decoration: BoxDecoration(
                                  //       color: AppColors.white.withOpacity(0.2),
                                  //       shape: BoxShape.circle,
                                  //     ),
                                  //     child: const Icon(
                                  //       Icons.edit,
                                  //       color: AppColors.white,
                                  //       size: 20,
                                  //     ),
                                  //   ),
                                  // ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        bodyWidget: controller.isLoading
                            ? const Center(
                                child: CircularProgressIndicator(
                                color: AppColors.parentBgColor,
                              ))
                            : profileData == null
                                ? const DataNotFoundButtonWidget()
                                : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: SingleChildScrollView(
                                          child: Column(
                                            children: [
                                              Center(
                                                child: Column(
                                                  children: [
                                                    Text(
                                                      "${profileData.user?.firstName?.toString().capitalizeFirst() ?? ''} ${profileData.user?.lastName.toString().capitalizeFirst() ?? ''}",
                                                  style: AppTextStyle.veryLargeHeader
                                                          .copyWith(
                                                        color: AppColors.white,
                                                        fontSize: 25,
                                                    fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                    Text(
                                                      roleName.capitalizeFirst() ?? '--',
                                                      style: AppTextStyle
                                                          .mediumHeader
                                                          .copyWith(
                                                        color: AppColors.white,
                                                      ),
                                                    ),
                                                    const Divider(),
                                                  ],
                                                ),
                                              ),
                                              Builder(builder: (context) {
                                                // Get current user mapping for the client
                                                final currentMapping =
                                                getCurrentUserMapping(clientId,
                                                    profileData.user?.userMappings ?? []);

                                                return InformationContainerWidget(
                                                  phonenumbervalue:
                                                  profileData.user?.phone ?? '--',
                                              datebirthvalue: DateTimeConversion
                                                          .formatDateStringProfile(
                                                    profileData.user?.dateOfBirth
                                                            ?.toString() ??
                                                        '',
                                                  ),
                                              emailvalue: profileData.user?.email ?? '--',
                                                  // Location from current user mapping
                                              locationvalue:
                                                  currentMapping?.location?.name ??
                                                      '--',
                                                  // Department from current user mapping
                                              deptvalue:
                                                  currentMapping?.department?.name.toString().capitalizeFirst() ??
                                                      '--',
                                                  // Manager from current user mapping
                                              managervalue: currentMapping?.managers !=
                                                          null
                                                      ? "${currentMapping!.managers!.firstName.toString().capitalizeFirst() ?? ''} ${currentMapping.managers!.lastName.toString().capitalizeFirst() ?? ''}"
                                                          .trim()
                                                      : '--',

                                              joiningDatevalue:
                                                  DateTimeConversion.formatDateString(
                                                      currentMapping?.joiningDate
                                                                  ?.toString() ??
                                                              '--'),

                                              empIdvalue: currentMapping?.employeeId
                                                          ?.toString() ??
                                                      '--',

                                              statusLabel: profileData.user?.status ?? '--',

                                              name: profileData.user?.userEmergencyContacts
                                                              ?.isNotEmpty ==
                                                          true
                                                  ? profileData.user!
                                                          .userEmergencyContacts![0]
                                                              .name ??
                                                          '--'
                                                      : '--',
                                              relationship: profileData.user!
                                                              .userEmergencyContacts
                                                              ?.isNotEmpty ==
                                                          true
                                                  ? profileData.user!
                                                          .userEmergencyContacts![0]
                                                              .relationship ??
                                                          '--'
                                                      : '--',
                                              phoneNo: profileData.user!.userEmergencyContacts
                                                              ?.isNotEmpty ==
                                                          true
                                                  ? profileData.user!
                                                          .userEmergencyContacts![0]
                                                              .phoneNumber ??
                                                          '--'
                                                      : '--',
                                                );
                                              }),
                                              10.height,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                      );
                }
              );
            }
          ),
        );
      },
    );
  }
}
