import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import 'package:office_book_app/features/profile/repo/profile_repo.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../../utils/notification_service/notification_service.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/header_widget.dart';
import '../controller/group_controller.dart';
import '../widget/custom_group_card_widget.dart';

class GroupScreen extends StatelessWidget {
 const GroupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileRepo profileRepo = ProfileRepo();
      final NotificationService notificationService = NotificationService();
      final BottomNavBarController bottomNavBarController=BottomNavBarController();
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
                  padding: const EdgeInsets.all(20.0),
                  child: GetBuilder<GroupController>(
                    id: GroupController.groupDataWidgetKey,
                    builder: (controller) {
                      if (controller.isLoading) {
                        return const Center(
                            child: CircularProgressIndicator(
                          color: AppColors.parentBgColor,
                        ));
                      }
                      // Check if we have clients data
                      final clients = controller.groupDataResponse?.clients;

                      if (clients == null || clients.isEmpty) {
                        return const Center(child: Text("No Groups Available"));
                      }

                      // Filter out any null or invalid clients
                      final validClients = clients
                          .where((client) =>
                              client != null &&
                              client.orgnDetails != null &&
                              client.orgnDetails!.isNotEmpty)
                          .toList();

                      if (validClients.isEmpty) {
                        return const Center(child: Text("No Groups Available"));
                      }

                      return ListView.builder(
                        padding: EdgeInsets.zero,
                        physics: const BouncingScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: validClients.length,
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
                                final clientId = group.id;
                                final userId=GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
                                final response =
                              await profileRepo.getProfileUserData(clientId: clientId);
                              await profileRepo.getAdmissionUserData(clientId: clientId,userId: userId);
                          // String? token= await  "";
                          //      await controller.saveFirebaseToken(token.toString());
                                if (response != null) {
                                  if (clientId != null) {
                                   await bottomNavBarController.fetchBottomNavData();
                                    GetStorage().write(
                                        LocalStorageKeyStrings.clientId,
                                        clientId);
                                    GetStorage().write(
                                        LocalStorageKeyStrings.clientName,
                                        orgnDetails.orgnName);
                                    GetStorage().write(
                                        LocalStorageKeyStrings.isLogin, true);
                                    LocalStorageKeyStrings
                                        .appNavKey.currentContext
                                        ?.go(AppRouter.dashboardScreen);
                                  }
                                } else {
                                  ToastServices.error("Error",
                                      "Something Went Wrong, Please Try Again Later!");
                                }
                              },
                            ),
                          );
                        },
                      );
                    },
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
