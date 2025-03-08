// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_nav_bar_static.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/navigation/route_manager.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/header_widget.dart';

class ScannerScreen extends StatelessWidget {
  const ScannerScreen({super.key});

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
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                30.height,
                const HeaderWidget(),
                const Spacer(),
                SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "STAND STILL",
                        style: AppTextStyle.largeHeader.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      20.height,
                      LayoutBuilder(
                        builder: (context, constraints) {
                          double size = constraints.maxWidth * 0.8;
                          return Container(
                            width: size,
                            height: size,
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(20),
                            ),
                          );
                        },
                      ),
                      30.height,
                      InkWell(
                        onTap: () {
                          LocalStorageKeyStrings.appNavKey.currentContext
                              ?.push(AppRouter.scnnerDataShowScreen);
                        },
                        child: SvgPicture.asset(
                          AppImages.fingerPrint,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                10.height,
                const BottomNavBarStatic(
                  titleText: "Scanner screen ...",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
