import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/pagination/pagination_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/notification_service/notification_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/mic/device_helper.dart';
import '../../../utils/widgets/header_widget.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../bottom_nav_bar/repo/bottom_bar_repo.dart';
import '../../profile/repo/profile_repo.dart';
import '../../login/controller/login_controller.dart';
import '../controller/group_controller.dart';
import '../widget/custom_group_card_widget.dart';

class GroupScreen extends StatelessWidget {
  const GroupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileRepo profileRepo = ProfileRepo();
    final NotificationService notificationService = NotificationService();
    final BottomNavBarController bottomNavBarController =
        BottomNavBarController();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          Column(
            children: [
              const BackgroundImageWidget(
                mobileHeightFactor: 0.2,
                webHeight: 0.2,
                imagePath: AppImages.loginScreenBgImage,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(
                      left: 16, right: 16, bottom: 16, top: 8.0),
                  child: Column(
                    children: [
                      // Search Filter Widget
                      GetBuilder<GroupController>(
                        id: GroupController.groupDataWidgetKey,
                        builder: (controller) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10.0),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: TextField(
                              style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.white, fontSize: 18),
                              cursorColor: AppColors.parentBgColor,
                              controller: controller.searchController,
                              onChanged: controller.onSearchChanged,
                              decoration: InputDecoration(
                                hintText: 'Search organizations...',
                                hintStyle:
                                    AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.white,
                                  fontSize: 14,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: AppColors.parentBgColor,
                                  size: 24,
                                ),
                                suffixIcon: controller.searchQuery.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.clear,
                                          color: AppColors.parentBgColor,
                                          size: 20,
                                        ),
                                        onPressed: controller.clearSearch,
                                      )
                                    : null,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                // filled: true,
                                // fillColor: Colors.white.withOpacity(0.3),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      // Groups List
                      Expanded(
                        child: GetBuilder<GroupController>(
                          id: GroupController.groupDataWidgetKey,
                          builder: (controller) {
                            if (controller.isLoading) {
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.parentBgColor,
                                ),
                              );
                            }

                            final clients =
                                controller.groupDataResponse?.clients;

                            if (clients == null) {
                              return const Center(
                                child: Text('No data available'),
                              );
                            }

// Filter out any null or invalid clients
                            final validClients = clients
                                .where((client) =>
                                    client != null &&
                                    client.orgnDetails != null &&
                                    client.orgnDetails!.isNotEmpty)
                                .toList();

                                    if (validClients.isEmpty) {
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.business_outlined,
                                      size: 64,
                                      color: Colors.grey.shade400,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      "No valid organizations found",
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }


                            return RefreshIndicator.adaptive(
                              color: AppColors.parentBgColor,
                              backgroundColor: AppColors.cardBackgroundColor,
                              onRefresh: () =>
                                  controller.getAllGroupData(isRefresh: true),
                              child: PaginationWidget(
                                totalRecords: controller.totalRecords,
                                itemCount: validClients.length,
                                pageSize: controller.pageSize,
                                fetchData: (page, limit) async {
                                  await controller.loadMoreGroups();
                                },
                                itemBuilder: (context, index) {
                                  final group = validClients[index];
                                  final orgnDetails = group.orgnDetails!.first;

                                  // Skip entries with empty organization name
                                  if (orgnDetails.orgnName == null ||
                                      orgnDetails.orgnName!.isEmpty) {
                                    return const SizedBox();
                                  }

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 8.0),
                                      child: GroupCustomWidget(
                                          title: orgnDetails.orgnName ?? "",
                                          subtitle: orgnDetails.address ?? "",
                                          path: orgnDetails.logo,
                                          isNetworkImage: true,
                                          onTap: () async {
                                            showLoadingDialog();
                                            try {
                                              final String? clientId = group.id;
                                              final String userId = GetStorage()
                                                  .read(LocalStorageKeyStrings
                                                      .loggedInUserId)
                                                  .toString();
                                              final String? oldClientId =
                                                  GetStorage().read(
                                                      LocalStorageKeyStrings
                                                          .clientId);

                                              if (oldClientId != null &&
                                                  oldClientId != "null" &&
                                                  oldClientId.isNotEmpty &&
                                                  oldClientId != clientId) {
                                            

                                                final Map<String, dynamic>
                                                    offlinePayload =
                                                    await DeviceHelper()
                                                        .generateAvailabilityPayload(
                                                  userId,
                                                  4,
                                                );

                                                await profileRepo
                                                  .userAvailability(oldClientId,
                                                      userId, offlinePayload);
                                           
                                              }

                                              final bottomBarRepo =
                                                  BottomRepoImpl();
                                              final dateFormatResult =
                                                  await bottomBarRepo
                                                .dateformatDeviceCheck(clientId);
                                      await controller.getCheckDeviceData(clientId: clientId);

                                              final response = await profileRepo
                                                  .getProfileUserData(
                                                      clientId: clientId);
                                              await profileRepo
                                                  .getAdmissionUserData(
                                                clientId: clientId,
                                                userId: userId,
                                              );

                                      String? token = await notificationService.getDeviceToken();

                                              if (response != null) {
                                                GetStorage().write(
                                                    LocalStorageKeyStrings
                                                        .clientId,
                                                    clientId);
                                                GetStorage().write(
                                                    LocalStorageKeyStrings
                                                        .clientName,
                                                    orgnDetails.orgnName);
                                                GetStorage().write(
                                                    LocalStorageKeyStrings
                                                        .isLogin,
                                                    true);

                                                final Map<String, dynamic>
                                                    availablePayload =
                                                    await DeviceHelper()
                                                        .generateAvailabilityPayload(
                                                  userId,
                                                  1,
                                                );

                                                final bool success =
                                                    await profileRepo
                                                        .userAvailability(
                                                            clientId!,
                                                            userId,
                                                            availablePayload);

                                                if (success) {
                                                  GetStorage().write(
                                                      'user_availability', 1);
                                                
                                                }

                                                bottomNavBarController
                                                    .handleGroupSwitch();
                                                await bottomNavBarController
                                                    .fetchBottomNavData(
                                                      navigateAfterFetch: true);
                                                await bottomNavBarController
                                                    .refreshAllControllers();

                                        await controller.saveFirebaseToken(token ?? "");
                                                hideLoadingDialog();

                                              } else {
                                                hideLoadingDialog();
                                                ToastServices.error("Error",
                                                    "Something went wrong, please try again later!");
                                              }
                                            } catch (e) {
                                              hideLoadingDialog();
                                              ToastServices.error("Error",
                                                  "An unexpected error occurred.");
                                            }
                                          }));
                                },
                                shimmer: const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: CircularProgressIndicator(
                                        color: AppColors.parentBgColor),
                                  ),
                                ),
                                noResultFound: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.search_off,
                                        size: 64,
                                        color: Colors.grey.shade400,
                                      ),
                                      16.height,
                                      Text(
                                        controller.searchQuery.isNotEmpty
                                            ? "No organizations found for '${controller.searchQuery}'"
                                            : "No Groups Available",
                                        style: AppTextStyle.hintStyle.copyWith(
                                          fontSize: 16,
                                          color: Colors.grey.shade600,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      if (controller
                                          .searchQuery.isNotEmpty) ...[
                                        20.height,
                                        PrimaryElevatedButton(
                                          onPressed: controller.clearSearch,
                                          label: "Clear Search",
                                          borderRadius: 16,
                                          buttonColor: AppColors.parentBgColor,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding:
                EdgeInsets.only(left: 20.0, bottom: 20.0, right: 20, top: 40),
            child: HeaderWidget(),
          ),
        ],
      ),
    );
  }
}