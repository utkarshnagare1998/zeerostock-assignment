import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_nav_bar_static.dart';
import 'package:office_book_app/utils/constants/button_strings.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/header_widget.dart';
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
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    GroupCustomWidget(
                      title: "Bhanudas Dere English Medium School",
                      subtitle: "Karhe Ghat, Sangmaner",
                      path: AppImages.akarTextAlignLeft,
                      onTap: () {
                        LocalStorageKeyStrings.appNavKey.currentContext
                            ?.go(AppRouter.dashboardScreen);
                        debugPrint("Tapped!");
                      },
                    ),
                    const Spacer(),
                    const BottomNavBarStatic(
                      titleText: ButtonStrings.groupScreenText,
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
        // ignore: prefer_const_constructors
        Padding(
          padding: const EdgeInsets.only(
              left: 20.0, bottom: 20.0, right: 20, top: 40),
          child: const HeaderWidget(),
        ),
      ]),
    );
  }
}
