import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:get/instance_manager.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/profile/controller/resignation_controller.dart';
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
        Map<String, String> getLocationAndDepartment(User? user) {
          if (user?.userLocationDepartment == null ||
              user!.userLocationDepartment!.isEmpty) {
            return {'location': '-', 'department': '-'};
          }

          final locationDept = user.userLocationDepartment!.first;

          return {
            'location': locationDept.location?.name ?? '-',
            'department': locationDept.department?.name ?? '-',
          };
        }

        return SafeArea(
          bottom: true,
          top: false,
          child: Scaffold(
            body:  GetBuilder<ProfileController>(
                id: ProfileController.profileUserDataWidgetKey,
                builder: (_) {
                  return GetBuilder<ImageUploadController>(
                      id: "profileImage",
                      builder: (imageController) {
                        final profileImageUrl = GetStorage()
                            .read(LocalStorageKeyStrings.profileImage);
                        return BackgroundProfileWidget(
                      gender: profileController.profileUserDataResponse?.user?.gender,
                          backgroundImageUrl: profileImageUrl,
                       firstName: profileController.profileUserDataResponse?.user?.firstName,
                        lastName: profileController.profileUserDataResponse?.user?.lastName,
                          headerWidget: Padding(
                        padding: const EdgeInsets.only( top: 30 , right: 20, left: 20,bottom: 20),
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
                                    if ((profileImageUrl ?? '')
                                        .toString()
                                        .trim()
                                        .isNotEmpty) ...[
                                      InkWell(
                                        onTap: () async {
                                          final shouldRemove =
                                              await showDialog<bool>(
                                            context: context,
                                            builder: (dialogContext) =>
                                                buildRemoveImageDialogue(
                                                    context),
                                          );
                                          if (shouldRemove == true) {
                                            await profileController
                                                .removeProfilePhoto();
                                          }
                                        },
                                        child: const Icon(
                                          Icons.close,
                                          color: AppColors.white,
                                          size: 22,
                                        ),
                                      ),
                                      10.width,
                                    ],
                                    InkWell(
                                      onTap: () => profileController
                                          .showImagePickerDialog(
                                              LocalStorageKeyStrings
                                                  .appNavKey.currentContext!),
                                      child: SvgPicture.asset(
                                          AppImages.cameraIcon),
                                    ),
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
                                                    roleName.capitalizeFirst() ?? '-',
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

                                                  final locationDeptData =
                                                  getLocationAndDepartment(profileData.user);
                                                  return InformationContainerWidget(
                                                    phonenumbervalue:
                                                    profileData.user?.phone ?? '-',
                                                datebirthvalue: DateTimeConversion
                                                            .formatDateStringProfile(
                                                  profileData.user?.dateOfBirth
                                                              ?.toString() ??
                                                          '-',
                                                    ),
                                                attendanceType: profileController.getAttendanceType(profileData.user?.userHrmsConfiguration),
                                                emailvalue: profileData.user?.email ?? '-',
                                                locationvalue: locationDeptData['location']!,
                                                deptvalue: locationDeptData['department']!
                                                        .capitalizeFirst(),
                                                managervalue: currentMapping?.managers !=
                                                            null
                                                        ? "${currentMapping!.managers!.firstName.toString().capitalizeFirst() ?? ''} ${currentMapping.managers!.lastName.toString().capitalizeFirst() ?? ''}"
                                                            .trim()
                                                        : '-',
          
                                                joiningDatevalue:
                                                    DateTimeConversion.formatDateString(
                                                        currentMapping?.joiningDate
                                                                    ?.toString() ??
                                                                '-'),
          
                                                empIdvalue: currentMapping?.employeeId
                                                            ?.toString() ??
                                                        '-',
          
                                                statusLabel: profileData.user?.status ?? '-',
          
                                                name: profileData.user?.userEmergencyContacts
                                                                ?.isNotEmpty ==
                                                            true
                                                    ? profileData.user!
                                                        .userEmergencyContacts![0]
                                                                .name ??
                                                            '-'
                                                        : '-',
                                                relationship: profileData.user!
                                                                .userEmergencyContacts
                                                                ?.isNotEmpty ==
                                                            true
                                                    ? profileData.user!
                                                        .userEmergencyContacts![0]
                                                                .relationship ??
                                                            '-'
                                                        : '-',
                                                phoneNo: profileData.user!.userEmergencyContacts
                                                                ?.isNotEmpty ==
                                                            true
                                                    ? profileData.user!
                                                        .userEmergencyContacts![0]
                                                                .phoneNumber ??
                                                            '-'
                                                        : '-',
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
                      });
                }),
          ),
        );
      },
    );
  }
}

Widget buildRemoveImageDialogue(BuildContext context) {
  return Dialog(
    insetPadding: const EdgeInsets.symmetric(horizontal: 36),
    child: Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color:AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          10.height,
          Text(
            'Remove photo?',
            style: AppTextStyle.mediumHeader.copyWith(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          6.height,
          Text(
            'Do you want to remove profile photo?',
            textAlign: TextAlign.center,
            style: AppTextStyle.mediumHeader.copyWith(
              color: AppColors.white.withOpacity(0.75),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          14.height,
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 34,
                  child: OutlinedButton(
                    onPressed: () =>LocalStorageKeyStrings.appNavKey.currentContext?.pop(),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: AppColors.white.withOpacity(0.25),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: AppTextStyle.mediumHeader.copyWith(
                        color: AppColors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
              8.width,
              Expanded(
                child: SizedBox(
                  height: 34,
                  child: ElevatedButton(
                    onPressed: () => LocalStorageKeyStrings.appNavKey.currentContext?.pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.parentBgColor,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Remove',
                      style: AppTextStyle.mediumHeader.copyWith(
                        color: AppColors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
