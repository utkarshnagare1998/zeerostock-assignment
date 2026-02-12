import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/dashboard/controller/break_adjustment_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:office_book_app/utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/constants/app_strings.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/footer_widget.dart';
import 'package:office_book_app/utils/widgets/hc_normal_appbar_widget.dart';

import '../../../utils/date_conversion.dart';

class BreakAdjustmentWidget extends StatelessWidget {
  const BreakAdjustmentWidget({super.key});

  @override
  Widget build(BuildContext context) {

    final String? managerName =
        GetStorage().read(LocalStorageKeyStrings.searchManagerName);
    final String managerDisplayText =
        (managerName != null && managerName.trim().isNotEmpty)
            ? managerName
            : "Manager not assigned";

    return SafeArea(
      bottom: true,
      top: false,
      child: Scaffold(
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
                  child: GetBuilder<BreakAdjustmentController>(
                    builder: (controller) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Attendance Adjustment",
                              style: AppTextStyle.largeHeader.copyWith(
                                color: AppColors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            5.height,
                            Text(
                             DateTimeConversion.formatBackendDateWithIST(controller.dateController.text),

                              style: AppTextStyle.largeHeader.copyWith(
                                color: AppColors.textGreyColor,

                                fontSize: 18,
                                fontWeight: FontWeight.w400,
                              ),
                            ),

                            19.height,

                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _buildLabel("BREAK TIME"),
                                      5.height,
                                      _buildTimePickerField(
                                        context: context,
                                        label: "",
                                        time: controller.breakStartTime,
                                        onTap: () => controller.pickBreakStartTime(context),
                                        errorMessage: controller.breakStartTimeError,
                                      ),
                                    ],
                                  ),
                                ),
                                15.width,
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _buildLabel("RESUMED TIME"),
                                      5.height,
                                      _buildTimePickerField(
                                        context: context,
                                        label: "",
                                        time: controller.resumedTime,
                                        onTap: () => controller.pickResumedTime(context),
                                        errorMessage: controller.resumedTimeError,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            30.height,

                            CustomTextField(
                              hintText: "Enter reason...",
                              labelText: "Reason for break adjustment",
                              controller: controller.reasonController,
                              maxLines: 3,
                              border: true,
                              onChanged: (val) =>
                                  controller.update(), 
                            ),
                            20.height,

                            Row(
                              children: [
                                _buildLabel("Upload documents (Optional)"),
                                4.width,
                                Text(
                                  "(PDF, Excel, Images)",
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: AppColors.textGreyColor.withOpacity(0.5),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            5.height,
                            SizedBox(
                              width: double.infinity,
                              child: PrimaryElevatedButton(
                                label: controller.attachmentFileNames.isNotEmpty
                                    ? "${controller.attachmentFileNames.length} file(s) selected"
                                    : "Select File",
                                onPressed: controller.isUploading
                                    ? null
                                    : controller.pickAttachment,
                                borderColor: AppColors.textGreyColor,
                                fontSize: 14,
                                textColor: AppColors.white,
                              ),
                            ),
                            if (controller.isUploading) ...[
                              10.height,
                              LinearProgressIndicator(
                                value: controller.uploadProgress,
                                backgroundColor: Colors.grey[800],
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                    AppColors.parentBgColor),
                              ),
                            ],
                            if (controller.localAttachmentPaths.isNotEmpty) ...[
                              10.height,
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: List.generate(
                                  controller.attachmentFileNames.length,
                                  (index) {
                                    final fileName =
                                        controller.attachmentFileNames[index];
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: AppColors.bottomBarBackColor,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: AppColors.textGreyColor
                                              .withOpacity(0.4),
                                        ),
                                      ),
                                      constraints:
                                          const BoxConstraints(maxWidth: 150),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              fileName,
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                              softWrap: false,
                                              style: AppTextStyle.hintStyle.copyWith(
                                                color: AppColors.white,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                          6.width,
                                          InkWell(
                                            onTap: () =>
                                                controller.removeAttachment(index),
                                            child: const Icon(Icons.close,
                                                color: Colors.white, size: 16),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],

                            15.height,

                            _buildLabel("Manager"),
                            5.height,
                            _buildReadOnlyField(
                                managerDisplayText),
                            30.height,

                            SizedBox(
                              width: double.infinity,
                              child: PrimaryElevatedButton(
                                label: "Apply",
                                onPressed: controller.submitAdjustment,
                                buttonColor: AppColors.parentBgColor,
                                textColor: Colors.black,
                              ),
                            ),
                            20.height,
                            const FooterWidget(
                                getStart: false, showBottomNavBar: false),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            Positioned(
              top: 40,
              left: 20,
              right: 20,
              child: HcNormalAppbarWidget(
                title: 'Break Adjustment',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: AppTextStyle.smallNormalText.copyWith(
        color: AppColors.textGreyColor,
        fontSize: 15,
      ),
    );
  }

  Widget _buildReadOnlyField(String text, ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.textGreyColor.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              text,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimePickerField({
    required BuildContext context,
    required String label,
    required TimeOfDay? time,
    required VoidCallback onTap,
    String? errorMessage,
  }) {
    final hasError = errorMessage != null && errorMessage.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2D3A),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.textGreyColor.withOpacity(0.4),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    time != null ? time.format(context).split(" ")[0] : "--:--",
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: time == null
                          ? AppColors.textGreyColor
                          : AppColors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Text(
                      AppStrings.amText,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: time != null && time.period == DayPeriod.am
                            ? AppColors.parentBgColor
                            : Colors.grey,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.0),
                      child: Text("|", style: TextStyle(color: Colors.grey)),
                    ),
                    Text(
                      AppStrings.pmText,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: time != null && time.period == DayPeriod.pm
                            ? AppColors.parentBgColor
                            : Colors.grey,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (hasError) ...[
          4.height,
          Text(
            errorMessage,
            style: AppTextStyle.smallNormalText.copyWith(
              color: Colors.red[300],
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}