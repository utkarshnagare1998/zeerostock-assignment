import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/profile/repo/profile_repo.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/header_widget.dart';
import '../controller/group_controller.dart';
import '../widget/custom_group_card_widget.dart';

class GroupScreen extends StatelessWidget {
  GroupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileRepo profileRepo = ProfileRepo();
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
                        return const Center(child: CircularProgressIndicator());
                      }
                      return (controller
                                  .groupDataResponse?.clients?.isNotEmpty ??
                              false)
                          ? ListView.builder(
                              padding: EdgeInsets.zero,
                              physics: const BouncingScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: controller
                                      .groupDataResponse?.clients?.length ??
                                  0,
                              itemBuilder: (context, index) {
                                final group = controller
                                    .groupDataResponse?.clients?[index];

                                if (group?.primaryContact?.isEmpty ?? true) {
                                  return const SizedBox();
                                }

                                final orgnDetails = group!.orgnDetails!.first;

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8.0),
                                  child: GroupCustomWidget(
                                    title:
                                        orgnDetails.orgnName?.toString() ?? "",
                                    subtitle:
                                        orgnDetails.address?.toString() ?? "",
                                    path: AppImages.akarTextAlignLeft,
                                    onTap: () async {
                                      final clientId = group.id?.toString();
                                      final response = await profileRepo
                                          .getProfileUserData();
                                      if (response != null) {
                                        if (clientId != null) {
                                          debugPrint(clientId);
                                          GetStorage().write(
                                              LocalStorageKeyStrings.clientId,
                                              clientId);
                                          GetStorage().write(
                                              LocalStorageKeyStrings.clientName,
                                              orgnDetails.orgnName);
                                          GetStorage().write(
                                              LocalStorageKeyStrings.isLogin,
                                              true);
                                          LocalStorageKeyStrings
                                              .appNavKey.currentContext
                                              ?.go(AppRouter.dashboardScreen);
                                          debugPrint(
                                              "Tapped on ${orgnDetails.orgnName ?? ""}!");
                                        }
                                      } else {
                                        ToastServices.error("Error",
                                            "Somethings Went's Wrong , Please Try Aftersome Time !");
                                      }
                                    },
                                  ),
                                );
                              },
                            )
                          : const Center(child: Text("No Groups Available"));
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
