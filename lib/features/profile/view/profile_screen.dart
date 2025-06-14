import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/profile/repo/profile_repo.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/background_profile_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../controller/profile_controller.dart';
import '../model/profile_user_model.dart';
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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      profileController.getAllProfileUserData();
      service.getAdmissionUserData(clientId: clientId, userId: userId);
    });

    return GetBuilder<ProfileController>(
      id: ProfileController.profileUserDataWidgetKey,
      builder: (controller) {
        final profileData = controller.profileUserDataResponse;
        String getRoleNameForClient(
            String clientId, List<UserMapping> userMappings) {
          final matchedMapping = userMappings.firstWhere(
            (mapping) => mapping.client!.id == clientId,
            orElse: () => UserMapping(),
          );
          return matchedMapping.role?.name ?? 'Unknown';
        }

        return Scaffold(
          body: BackgroundProfileWidget(
            backgroundImageUrl: profileData?.profileImage,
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
                        onTap: () => controller.showImagePickerDialog(context),
                        child: SvgPicture.asset(AppImages.cameraIcon),
                      ),
                      15.width,
                      GestureDetector(
                        onTap: () {
                          final userId = controller.profileUserDataResponse?.id;
                          print("user id $userId");

                          if (userId != null) {
                            controller.navigateToEditProfile(userId.toString());
                          } else {
                            print(
                                "Error: userId is null - profile data not loaded");
                            // Optionally show a toast or loading indicator
                            ToastServices.error("Error",
                                "Profile data is loading. Please try again.");
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.edit,
                            color: AppColors.white,
                            size: 20,
                          ),
                        ),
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
                              physics: const BouncingScrollPhysics(),
                              child: Column(
                                children: [
                                  Center(
                                    child: Column(
                                      children: [
                                        Text(
                                          "${profileData.firstName ?? ''} ${profileData.lastName ?? ''}",
                                          style: AppTextStyle.veryLargeHeader
                                              .copyWith(
                                            color: AppColors.white,
                                            fontSize: 25,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          getRoleNameForClient(clientId,
                                              profileData.userMappings ?? []),
                                          style: AppTextStyle.mediumHeader
                                              .copyWith(
                                            color: AppColors.white,
                                          ),
                                        ),
                                        const Divider(),
                                      ],
                                    ),
                                  ),
                                  InformationContainerWidget(
                                    phonenumbervalue: profileData.phone ?? '--',
                                    datebirthvalue: DateTimeConversion
                                        .formatDateStringProfile(profileData
                                                .dateOfBirth
                                                ?.toString() ??
                                            '--'),
                                    emailvalue: profileData.email ?? '--',
                                    locationvalue: profileData.userMappings!
                                            .firstWhere(
                                              (e) =>
                                                  e.clientId ==
                                                  GetStorage().read(
                                                      LocalStorageKeyStrings
                                                          .clientId),
                                              orElse: () => profileData
                                                  .userMappings!.first,
                                            )
                                            .location
                                            ?.name
                                            .toString() ??
                                        "--",
                                    deptvalue:
                                        profileData.officialInformation !=
                                                    null &&
                                                profileData.officialInformation!
                                                    .isNotEmpty
                                            ? profileData
                                                    .officialInformation![0]
                                                    .department
                                                    ?.name
                                                    .toString()
                                                    .toString() ??
                                                '--'
                                            : '--',
                                    managervalue:
                                        profileData.officialInformation !=
                                                    null &&
                                                profileData.officialInformation!
                                                    .isNotEmpty
                                            ? profileData
                                                    .officialInformation![0]
                                                    .manager
                                                    ?.name
                                                    .toString() ??
                                                '--'
                                            : '--',
                                    joiningDatevalue:
                                        DateTimeConversion.formatDateString(
                                                profileData.createdAt
                                                    .toString()) ??
                                            "--",
                                    empIdvalue: "--",
                                    statusLabel: profileData.status ?? '--',
                                    name: profileData.userEmergencyContacts !=
                                                null &&
                                            profileData.userEmergencyContacts!
                                                .isNotEmpty
                                        ? profileData
                                                .userEmergencyContacts![0].name
                                                .toString()
                                                .toString() ??
                                            '--'
                                        : '--',
                                    relationship:
                                        profileData.userEmergencyContacts !=
                                                    null &&
                                                profileData
                                                    .userEmergencyContacts!
                                                    .isNotEmpty
                                            ? profileData
                                                    .userEmergencyContacts![0]
                                                    .relationship
                                                    .toString()
                                                    .toString() ??
                                                '--'
                                            : '--',
                                    phoneNo:
                                        profileData.userEmergencyContacts !=
                                                    null &&
                                                profileData
                                                    .userEmergencyContacts!
                                                    .isNotEmpty
                                            ? profileData
                                                    .userEmergencyContacts![0]
                                                    .phoneNumber
                                                    .toString()
                                                    .toString() ??
                                                '--'
                                            : '--',
                                  ),
                                  10.height,
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
          ),
        );
      },
    );
  }
}
