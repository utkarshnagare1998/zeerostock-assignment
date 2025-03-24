import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:office_book_app/utils/constants/app_strings.dart';
import 'package:office_book_app/utils/constants/button_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/header_widget.dart';
import '../../bottom_nav_bar/bottom_nav_bar_static.dart';

class FirstScreen extends StatelessWidget {
  const FirstScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          const BackgroundImageWidget(
            imagePath: AppImages.firstScreenBgImage,
            mobileHeightFactor: 0.5,
            webHeight: 0.5,
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                20.height,
                const HeaderWidget(),
                50.height,
                SvgPicture.asset(AppImages.fingerPrint),
                40.height,
                Text(
                  AppStrings.onestopofficeText,
                  style: AppTextStyle.mediumNormalText
                      .copyWith(color: AppColors.whiteColor, fontSize: 15),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    PrimaryElevatedButton(
                      label: ButtonStrings.loginBtnText,
                      fontSize: 15,
                      iconPath: AppImages.coreArrowRight,
                      showIcon: true,
                      buttonColor: AppColors.parentBgColor,
                      onPressed: () {
                        LocalStorageKeyStrings.appNavKey.currentContext
                            ?.go(AppRouter.loginFields);
                      },
                    ),
                  ],
                ),
                20.height,
                const BottomNavBarStatic(
                  titleText: ButtonStrings.loginScreenText,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
