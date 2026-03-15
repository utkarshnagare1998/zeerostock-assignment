import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/dashboard/controller/invalid_attendance_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/buttons/primary_outlined_button.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';

class InvalidAttendanceScreen extends StatelessWidget {
  final String attendanceId;
  final String date;
  final bool isEditMode;
  final String? requestId;
  final String? reason;

  const InvalidAttendanceScreen({
    super.key,
    required this.attendanceId,
    this.date = '',
    this.isEditMode = false,
    this.requestId,
    this.reason,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InvalidAttendanceController>(
      initState: (_) {
        Get.find<InvalidAttendanceController>().initialize(
          id: attendanceId,
          date: date,
          isEdit: isEditMode,
          reqId: requestId,
          reason: reason,
        );
      },
      dispose: (_) {
        Get.delete<InvalidAttendanceController>();
      },
      builder: (controller) {
        return SafeArea(
          bottom: true,
          top: false,
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            drawer: const CustomDrawer(),
            backgroundColor: AppColors.backgroundColor,
            body: Stack(
              children: [
                Column(
                  children: [
                    const BackgroundImageWidget(
                      mobileHeightFactor: 0.25,
                      webHeight: 0.2,
                      imagePath: AppImages.dashboardScreenBgImage,
                    ),
                    Expanded(
                      child: Form(
                        key: controller.formKey,
                        child: Column(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    /// Date Field
                                    Row(
                                      children: [
                                        Text(
                                          'Date ',
                                          style: AppTextStyle.smallNormalText.copyWith(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.white,
                                          ),
                                        ),
                                        Text(
                                          '*',
                                          style: AppTextStyle.smallNormalText.copyWith(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.redColorDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                    8.height,
                                    CustomTextField(
                                      border: true,
                                      controller: controller.dateController,
                                      hintText: 'Select date',
                                      readOnly: true,
                                      suffixIcon: const Icon(
                                        Icons.calendar_today,
                                        color: AppColors.greyTextColor,
                                      ),
                                    ),
                                    20.height,

                                    /// Reason Field
                                    Row(
                                      children: [
                                        Text(
                                          'Reason ',
                                          style: AppTextStyle.smallNormalText.copyWith(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.white,
                                          ),
                                        ),
                                        Text(
                                          '*',
                                          style: AppTextStyle.smallNormalText.copyWith(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.redColorDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                    8.height,
                                    CustomTextField(
                                      border: true,
                                      controller: controller.reasonController,
                                      hintText: 'Enter reason details',
                                      readOnly: false,
                                      maxLines: 4,
                                      validator: (value) {
                                        if (value == null || value.trim().isEmpty) {
                                          return 'Please enter reason';
                                        }
                                        if (value.trim().length < 3) {
                                          return 'Reason must be at least 3 characters';
                                        }
                                        return null;
                                      },
                                    ),
                                    40.height,
                                  ],
                                ),
                              ),
                            ),
                            SafeArea(
                              bottom: kIsWeb ? true : Platform.isAndroid,
                              maintainBottomViewPadding: true,
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                child: Row(
                                        
                                
                                  children: [
                                    Expanded(
                                      child: SizedBox(
                                       
                                        child: PrimaryElevatedButton(
                                          label: controller.isEditMode ? 'Update' : 'Save',
                                          onPressed: () => controller.submitRequest(context),
                                          buttonColor: AppColors.parentBgColor,
                                          borderRadius: 10,
                                          height: 50,
                                        ),
                                      ),
                                    ),
                                    16.height,
                                    5.width,
                                    Expanded(
                                      child: SizedBox(
                                       
                                        child: PrimaryOutlinedButton(
                                          onPressed: () {
                                            LocalStorageKeyStrings.appNavKey.currentContext?.pop();
                                          },
                                          borderColor: AppColors.greyTextColor,
                                          textColor: AppColors.textGreyColor,
                                          borderRadius: 10,
                                
                                          label: 'Cancel',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: 40,
                  left: 10,
                  right: 10,
                  child: HcNormalAppbarWidget(
                    title: 'Invalid Attendance',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
