import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/constants/app_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../../utils/constants/app_colors.dart';
import '../controllers/splash_controller.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SplashController splashController = Get.find<SplashController>();
    splashController.navigateToOnboarding(context);

    return Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              50.height,
              Row(
                children: [
                  Text("1.",
                      style: AppTextStyle.largeHeader.copyWith(
                          color: AppColors.white,
                          fontSize: 27,
                          fontWeight: FontWeight.w800)),
                ],
              ),
              // 20.height,
              // const Row(
              //   children: [
              //     Expanded(
              //         child: Divider(
              //       color: AppColors.parentBgColor,
              //     ))
              //   ],
              // ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(AppStrings.officeText,
                          style: AppTextStyle.largeHeader.copyWith(
                              color: AppColors.whiteColor,
                              fontSize: 38,
                              fontWeight: FontWeight.bold)),
                      Text(
                        AppStrings.bookText,
                        style: AppTextStyle.largeHeader.copyWith(
                            color: AppColors.parentBgColor,
                            fontSize: 38,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  10.height,
                  Text(AppStrings.byBaapCompanyText,
                      style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.textGreyColor, fontSize: 15))
                ],
              ),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SvgPicture.asset(AppImages.verticalDotsLogo),
                  20.width,
                  Expanded(
                    child: Text(AppStrings.breservedBaapCompanyText,
                        style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.textGreyColor, fontSize: 15)),
                  )
                ],
              )
            ],
          ),
        ));
  }
}
