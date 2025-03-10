// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:camera/camera.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_nav_bar_static.dart';
import 'package:office_book_app/utils/constants/app_strings.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../controller/scanner_controller.dart';

class ScannerScreen extends StatelessWidget {
  const ScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize the controller
    final ScannerController controller = Get.find<ScannerController>();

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
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    IconButton(
                      icon:
                          const Icon(Icons.arrow_back_ios, color: Colors.white),
                      onPressed: () {
                        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
                      },
                    ),
                    const Spacer(),
                    Text(AppStrings.officeText,
                        style: AppTextStyle.largeHeader.copyWith(
                            color: AppColors.whiteColor,
                            fontSize: 34,
                            fontWeight: FontWeight.bold)),
                    Text(
                      AppStrings.bookText,
                      style: AppTextStyle.largeHeader.copyWith(
                          color: AppColors.black,
                          fontSize: 34,
                          fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    50.width,
                  ],
                ),
                const Spacer(),
                SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GetBuilder<ScannerController>(
                        id: ScannerController.cameraViewId,
                        builder: (controller) {
                          return Text(
                            controller.capturedImage == null
                                ? AppStrings.sTANDSTILLText
                                : AppStrings.cAPTUREDText,
                            style: AppTextStyle.largeHeader.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          );
                        },
                      ),
                      20.height,
                      LayoutBuilder(
                        builder: (context, constraints) {
                          double size =
                              (constraints.maxWidth * 0.8).clamp(100.0, 400.0);

                          return Center(
                            child: Container(
                              width: size,
                              height: size,
                              decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: GetBuilder<ScannerController>(
                                id: ScannerController.cameraViewId,
                                builder: (controller) {
                                  if (controller.capturedImage != null) {
                                    return Image.file(
                                      controller.capturedImage!,
                                      fit: BoxFit.cover,
                                    );
                                  } else if (controller.isCameraInitialized) {
                                    return AspectRatio(
                                      aspectRatio: controller
                                          .cameraController!.value.aspectRatio,
                                      child: CameraPreview(
                                          controller.cameraController!),
                                    );
                                  } else {
                                    return const Center(
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                      ),
                                    );
                                  }
                                },
                              ),
                            ),
                          );
                        },
                      ),
                      30.height,
                      GetBuilder<ScannerController>(
                        id: ScannerController.captureButtonId,
                        builder: (controller) {
                          return Column(
                            children: [
                              InkWell(
                                onTap: controller.takePicture,
                                child: SvgPicture.asset(
                                  AppImages.fingerPrint,
                                  color: AppColors.white,
                                ),
                              ),
                              if (controller.isCapturing) ...[
                                10.height,
                                const CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                10.height,
                const BottomNavBarStatic(
                  titleText: AppStrings.scannerScreenText,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
