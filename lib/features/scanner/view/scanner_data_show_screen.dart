import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/scanner/controller/scanner_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/buttons/primary_elevated_button.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/header_widget.dart';

class ScannerDataShowScreen extends StatelessWidget {
  final Map<String, dynamic>? imageData;

  const ScannerDataShowScreen({super.key, this.imageData});

  @override
  Widget build(BuildContext context) {
    final String? imageUrl = imageData?['imageUrl'];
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
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // **Fixed Header**
                const HeaderWidget(),
                // **Scrollable Content**
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        40.height,                        
                        if (imageUrl != null && imageUrl.isNotEmpty) ...[
                          20.height,
                            LayoutBuilder(
                            builder: (context, constraints) {
                              double size = constraints.maxWidth * 0.4;
                              return SizedBox(
                                width: size,
                                height: size,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Image.network(
                                    imageUrl,
                                    fit: BoxFit.cover,
                                    loadingBuilder: (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return Center(
                                        child: CircularProgressIndicator(
                                          value: loadingProgress.expectedTotalBytes != null
                                              ? loadingProgress.cumulativeBytesLoaded / 
                                                loadingProgress.expectedTotalBytes!
                                              : null,
                                          color: Colors.white,
                                        ),
                                      );
                                    },
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        color: Colors.grey,
                                        child: const Center(
                                          child: Text(
                                            'Error loading network image',
                                            style: TextStyle(color: Colors.white),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                        20.height,
                        Text(
                          "SEEMA PUROHIT",
                          style: AppTextStyle.largeHeader.copyWith(
                              fontSize: 43,
                              color: AppColors.white,
                              fontWeight: FontWeight.w900),
                        ),
                        10.height,
                        Text(
                          "MANAGER",
                          style: AppTextStyle.largeHeader.copyWith(
                              fontSize: 16,
                              color: AppColors.white,
                              fontWeight: FontWeight.w500),
                        ),
                        40.height,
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
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}