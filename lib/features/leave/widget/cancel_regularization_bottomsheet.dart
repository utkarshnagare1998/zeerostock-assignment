import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/leave/controller/cancel_regularization_controller.dart';
import 'package:office_book_app/features/leave/model/regularization_response_model.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:office_book_app/utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';

class CancelRegularizationBottomsheet extends StatelessWidget {
  final RegularizationData regularizationData;

  const CancelRegularizationBottomsheet({
    Key? key,
    required this.regularizationData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CancelRegularizationController());
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Padding(
        padding:  EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom,),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      "Cancel Regularization Request",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => controller.closeBottomsheet(context),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.textGreyColor.withValues(alpha:0.3),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: AppColors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
              20.height,
        
              _buildReadOnlyField(
                label: "Name",
                value: controller.getUserFullName(),
              ),
              16.height,
        
              _buildReadOnlyField(
                label: "Date",
                value: DateTimeConversion.formatDateStringsWithIST(
                    regularizationData.date),
              ),
              16.height,
              Row(
                children: [
                  Expanded(
                    child: _buildReadOnlyField(
                      label: "In Time",
                      value: DateTimeConversion.formatTimeStringWithIST(
                          regularizationData.inTime),
                    ),
                  ),
                  16.width,
                  Expanded(
                    child: _buildReadOnlyField(
                      label: "Out Time",
                      value: DateTimeConversion.formatTimeStringWithIST(
                          regularizationData.outTime),
                    ),
                  ),
                ],
              ),
              16.height,
              if (regularizationData.approverNames != null &&
                  regularizationData.approverNames!.isNotEmpty)
                Column(
                  children: [
                    _buildReadOnlyField(
                      label: "Approver",
                      value: regularizationData.approverNames!.join(", "),
                    ),
                    16.height,
                  ],
                ),
              GetBuilder<CancelRegularizationController>(
                id: CancelRegularizationController.cancelReasonWidgetKey,
                builder: (controller) {
                  return CustomTextField(
                    hintText: "Enter Cancel reason",
                    controller: controller.cancelReasonController,
                    labelText: "Reason for Cancellation",
                    border: true,
                    maxLines: 4,
                    keyboardType: TextInputType.multiline,
                    errorText: controller.cancelReasonError,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter cancel reason';
                      }
                      return null;
                    },
                  );
                },
              ),
              24.height,
              SafeArea(
                bottom: true,
                child: Row(
                  children: [
                    Expanded(
                      child: PrimaryElevatedButton(
                        label: "Cancel",
                        onPressed: () => controller.closeBottomsheet(context),
                        buttonColor: AppColors.cardBackgroundColor,
                        borderColor: AppColors.redColorDark,
                        textColor: AppColors.redColorDark,
                      ),
                    ),
                     16.width,
                    Expanded(
                      child: PrimaryElevatedButton(
                        label: "Apply",
                        onPressed: () => controller.cancelRegularization(
                          regularizationData,
                          context,
                        ),
                        buttonColor: AppColors.parentBgColor,
                        showIcon: true,
                        iconPath: AppImages.coreArrowRight,
                      ),
          
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReadOnlyField({
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.textGreyColor,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
        8.height,
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            border: Border.all(
              color: AppColors.greyTextColor,
              width: 1.2,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white.withValues(alpha:0.7),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
