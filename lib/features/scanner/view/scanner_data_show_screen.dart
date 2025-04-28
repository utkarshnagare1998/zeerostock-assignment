import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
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
    final String? imageFilePath = imageData?['imageFilePath'];
    final String name = imageData?['name'] ?? 'UNKNOWN';
    final String position = imageData?['position'] ?? 'EMPLOYEE';
    final String status = imageData?['status'] ?? 'In Office';
    final String message = imageData?['message'] ?? 'You are marked present now';
    
    // Format date
    final dateString = imageData?['date'] ?? DateTime.now().toString();
    final DateTime date = DateTime.parse(dateString);
    final String formattedDate = DateFormat('d MMMM, yyyy').format(date);
    
    // Format time
    final timeString = imageData?['time'] ?? DateTime.now().toString();
    final DateTime time = DateTime.parse(timeString);
    final String formattedTime = DateFormat('HH:mm').format(time);
    
    final ScannerController scannerController = Get.find<ScannerController>();
    
    // Start timer for camera restart
    Future.delayed(const Duration(seconds: 3), () {
      scannerController.backScreenFunction();
    });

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
                        if (imageFilePath != null && imageFilePath.isNotEmpty) ...[
                          20.height,
                            LayoutBuilder(
                            builder: (context, constraints) {
                              double size = constraints.maxWidth * 0.4;
                              return SizedBox(
                                width: size,
                                height: size,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Image.file(
                                    File(imageFilePath),
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        color: Colors.grey,
                                        child: const Center(
                                          child: Text(
                                            'Error loading image',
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
                          name,
                          style: AppTextStyle.largeHeader.copyWith(
                              fontSize: 43,
                              color: AppColors.white,
                              fontWeight: FontWeight.w900),
                        ),
                        10.height,
                        Text(
                          position,
                          style: AppTextStyle.largeHeader.copyWith(
                              fontSize: 16,
                              color: AppColors.white,
                              fontWeight: FontWeight.w500),
                        ),
                        40.height,
                        Text(
                          formattedDate,
                          style: AppTextStyle.largeHeader.copyWith(
                              fontSize: 18,
                              color: AppColors.white,
                              fontWeight: FontWeight.bold),
                        ),
                        10.height,
                        Text(
                          formattedTime,
                          style: AppTextStyle.largeHeader.copyWith(
                              fontSize: 63,
                              color: AppColors.white,
                              fontWeight: FontWeight.bold),
                        ),
                        20.height,
                        PrimaryElevatedButton(
                          label: status,
                          onPressed: () {},
                          buttonColor: AppColors.parentBgColor,
                        ),
                        20.height,
                        PrimaryElevatedButton(
                          label: message,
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