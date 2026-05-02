import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../controller/leave_controller.dart';

class CancelOutdoorDutyScreen extends StatelessWidget {
  final String requestId;

  const CancelOutdoorDutyScreen({
    super.key,
    required this.requestId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: GetBuilder<LeaveController>(
        id: LeaveController.outdoorDutyCancelFormKey,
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
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Cancel Outdoor Duty Request",
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                      color: AppColors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700
                                    ),
                                  ),
                                  5.height,
                                  Text(
                                    "Provide a reason to cancel this outdoor duty request.",
                                    style: AppTextStyle.smallNormalText.copyWith(
                                      color: AppColors.textGreyColor,
                                    ),
                                  ),
                                  20.height,
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildReadOnlyField(
                                          "Start Date",
                                          controller.outdoorDutyStartDate != null
                                              ? DateTimeConversion.formatBackendDateWithIST(controller.outdoorDutyStartDate!.toIso8601String())
                                              : "-",
                                        ),
                                      ),
                                      15.width,
                                      Expanded(
                                        child: _buildReadOnlyField(
                                          "End Date",
                                          controller.outdoorDutyEndDate != null
                                              ? DateTimeConversion.formatBackendDateWithIST(controller.outdoorDutyEndDate!.toIso8601String())
                                              : "-",
                                        ),
                                      ),
                                    ],
                                  ),
                                  20.height,
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: "Cancel Reason",
                                          style: AppTextStyle.mediumNormalText.copyWith(
                                            color: AppColors.textGreyColor,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const TextSpan(
                                          text: " *",
                                          style: TextStyle(color: Colors.red, fontSize: 16),
                                        ),
                                      ],
                                    ),
                                  ),
                                  8.height,
                                  CustomTextField(
                                    controller: controller.outdoorDutyCancelReasonController,
                                    hintText: "Enter reason for cancelling this request",
                                    maxLines: 4,
                                    border: true,
                                    errorText: controller.outdoorDutyCancelReasonError.isEmpty ? null : controller.outdoorDutyCancelReasonError,
                                    onChanged: (val) {
                                      controller.outdoorDutyCancelReasonError = '';
                                      controller.update([LeaveController.outdoorDutyCancelFormKey]);
                                    },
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
                  title: "Cancel Outdoor Duty",
                ),
              ),
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: SafeArea(
                  bottom: true,
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: PrimaryElevatedButton(
                          label: "Cancel",
                          onPressed: () => context.pop(),
                          buttonColor: Colors.transparent,
                          borderColor: AppColors.textGreyColor,
                          textColor: AppColors.white,
                        ),
                      ),
                      20.width,
                      Expanded(
                        child: PrimaryElevatedButton(
                          label: "Update",
                          onPressed: () => controller.submitCancelOutdoorDutyRequest(requestId),
                          buttonColor: AppColors.parentBgColor,
                          textColor: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.textGreyColor,
            fontSize: 14,
          ),
        ),
        8.height,
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.textGreyColor.withValues(alpha: 0.3)),
          ),
          child: Text(
            value,
            style: AppTextStyle.mediumHeader.copyWith(
              color: AppColors.textGreyColor, 
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}
