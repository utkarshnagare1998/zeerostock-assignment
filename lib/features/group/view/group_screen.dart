import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/header_widget.dart';
import '../widget/custom_group_card_widget.dart';

class GroupScreen extends StatelessWidget {
  const GroupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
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
                      const FooterWidget(getStart: true),
                    ],
                  ),
                ),
              )
            ],
          ),
               // ignore: prefer_const_constructors
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: const HeaderWidget(),
            ),
        ]),
      ),
    );
  }
}
