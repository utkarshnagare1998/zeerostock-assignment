import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../controller/leave_controller.dart';
import '../widget/custom_outdoor_duty_datepicked_field_widget.dart';

class ApplyOutdoorDutyRequestScreen extends StatelessWidget {
  const ApplyOutdoorDutyRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: GetBuilder<LeaveController>(
        id: LeaveController.outdoorDutyFormKey,
        builder: (controller) {
          return Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BackgroundImageWidget(
                    mobileHeightFactor: 0.25,
                    webHeight: 0.2,
                    imagePath: AppImages.dashboardScreenBgImage,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    controller.isHybridEditMode ? "Update your outdoor duty request" : "Submit your outdoor duty request",
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                      color: AppColors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700
                                    ),
                                  ),
                                  15.height,
                                  15.height,
                                  _buildLabel("Start Date", isRequired: true),
                                  8.height,
                                  CustomOutdoorDutyDatePickerField(
                                    id: 'startDate',
                                    hint: "Select start date",
                                    controller: controller,
                                  ),
                                  20.height,
                                  _buildLabel("End Date", isRequired: true),
                                  8.height,
                                  CustomOutdoorDutyDatePickerField(
                                    id: 'endDate',
                                    hint: "Select end date",
                                    controller: controller,
                                  ),
                                  20.height,
                                  _buildLabel("Reason", isRequired: true),
                                  8.height,
                                  CustomTextField(
                                    controller: controller.outdoorDutyReasonController,
                                    hintText: "Enter reason for outdoor duty request",
                                    maxLines: 4,
                                    border: true,
                                    errorText: controller.outdoorDutyReasonError.isNotEmpty ? controller.outdoorDutyReasonError : null,
                                    onChanged: (value) {
                                      controller.outdoorDutyReasonError = '';
                                      controller.update([LeaveController.outdoorDutyFormKey]);
                                    },
                                  ),
                                  
                                  Padding(
                                    padding: const EdgeInsets.only(top: 20.0),
                                    child: SafeArea(
                                      bottom: kIsWeb ? true : Platform.isAndroid,
                                      maintainBottomViewPadding: true,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          Expanded(
                                            child: PrimaryElevatedButton(
                                              label: "Cancel",
                                              onPressed: () => LocalStorageKeyStrings.appNavKey.currentContext!.pop(),
                                              buttonColor: AppColors.cardBackgroundColor,
                                              borderColor: AppColors.textGreyColor,
                                              textColor: AppColors.white,
                                            ),
                                          ),
                                          20.width,
                                          Expanded(
                                            child: PrimaryElevatedButton(
                                              label: controller.isHybridEditMode ? "Update" : "Save",
                                              onPressed: () {
                                                controller.submitOutdoorDutyRequest();
                                              },
                                              buttonColor: AppColors.parentBgColor,
                                              textColor: AppColors.white,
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
                    ),
                  ),
                ],
              ),
              Positioned(
                top: 20,
                left: 10,
                right: 20,
                child: HcNormalAppbarWidget(
                  title: controller.isHybridEditMode ? "Update Outdoor Duty" : "Apply Outdoor Duty",
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLabel(String label, {bool isRequired = false}) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: label,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (isRequired)
            const TextSpan(
              text: " *",
              style: TextStyle(color: Colors.red, fontSize: 16),
            ),
        ],
      ),
    );
  }
}
