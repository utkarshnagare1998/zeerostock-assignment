// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_nav_bar_static.dart';
import 'package:office_book_app/features/scanner/controller/scanner_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/buttons/primary_elevated_button.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/header_widget.dart';

class ScannerDataShowScreen extends StatelessWidget {
  const ScannerDataShowScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ScannerController scannerController = Get.find<ScannerController>();
    scannerController.backScreenFunction();
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          const BackgroundImageWidget(
            imagePath: AppImages.firstScreenBgImage,
            mobileHeightFactor: 0.5,
            webHeight: 0.6,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  30.height,
                  const HeaderWidget(),
                  const Spacer(),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          double size = constraints.maxWidth * 0.4;
                          return Container(
                            width: size,
                            height: size,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(30),
                              child: Image.network(
                                "https://img.freepik.com/free-photo/attractive-caucasian-businesswoman_144627-247.jpg",
                                width: 90,
                                height: 90,
                                fit: BoxFit.cover,
                              ),
                            ),
                          );
                        },
                      ),
                      20.height,
                      Text(
                        "SEEMA PUROHIT",
                        style: AppTextStyle.largeHeader.copyWith(
                            fontSize: 43,
                            color: AppColors.black,
                            fontWeight: FontWeight.w900),
                      ),
                      10.height,
                      Text(
                        "MANAGER",
                        style: AppTextStyle.largeHeader.copyWith(
                            fontSize: 16,
                            color: AppColors.black,
                            fontWeight: FontWeight.w500),
                      ),
                      100.height,
                      Text(
                        "10 March, 2025",
                        style: AppTextStyle.largeHeader.copyWith(
                            fontSize: 18,
                            color: AppColors.white,
                            fontWeight: FontWeight.bold),
                      ),
                      10.height,
                      Text(
                        "10:00",
                        style: AppTextStyle.largeHeader.copyWith(
                            fontSize: 63,
                            color: AppColors.white,
                            fontWeight: FontWeight.bold),
                      ),
                      20.height,
                      PrimaryElevatedButton(
                        label: "In Office",
                        onPressed: () {},
                        buttonColor: AppColors.parentBgColor,
                      ),
                      20.height,
                      PrimaryElevatedButton(
                        label: "You are marked present now",
                        onPressed: () {},
                        buttonColor: AppColors.white,
                        textColor: AppColors.black,
                      ),
                      30.height,
                      Text(
                        "Restarting Camera in 3 s",
                        style: AppTextStyle.largeHeader.copyWith(
                            fontSize: 14,
                            color: AppColors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Spacer(),
                  10.height,
                  const BottomNavBarStatic(
                    titleText: "Scanner data screen ...",
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
