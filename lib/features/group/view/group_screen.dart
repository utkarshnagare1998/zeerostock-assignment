import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/header_widget.dart';
import '../../shimmer/group_simmer_loadder.dart';
import '../controller/group_controller.dart';
import '../widget/custom_group_card_widget.dart';

class GroupScreen extends StatelessWidget {
  const GroupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(children: [
        Column(
          children: [
            const BackgroundImageWidget(
              mobileHeightFactor: 0.2,
              webHeight: 0.2,
              imagePath: AppImages.loginScreenBgImage,
            ),
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: GetBuilder<GroupController>(
                          id: GroupController
                              .grupShimmerKey, 
                          builder: (controller) {
                            return controller.isLoading
                                ? const GroupShimmerEffect()
                                : GroupCustomWidget(
                                    title:
                                        "Bhanudas Dere English Medium School",
                                    subtitle: "Karhe Ghat, Sangmaner",
                                    path: AppImages.akarTextAlignLeft,
                                    onTap: () {
                                      LocalStorageKeyStrings
                                          .appNavKey.currentContext
                                          ?.go(AppRouter.dashboardScreen);
                                      debugPrint("Tapped!");
                                    },
                                  );
                          },
                        ),
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 20, bottom: 20),
                    child: FooterWidget(getStart: false),
                  ),
                ],
              ),
            )
          ],
        ),
        const Padding(
          padding: EdgeInsets.only(
              left: 20.0, bottom: 20.0, right: 20, top: 40),
          child: HeaderWidget(),
        ),
      ]),
    );
  }
}
