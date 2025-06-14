import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../controller/leave_controller.dart';
import 'custom_datepicked_filed_widget.dart';
import 'custom_dropdown_widget.dart';
import 'multiple_select_leave_user_widget.dart';

class ApplyLeaveWidget extends StatelessWidget {
  const ApplyLeaveWidget({super.key});

  @override
  Widget build(BuildContext context) {
    String? searchManagerName =
        GetStorage().read(LocalStorageKeyStrings.searchManagerName);
    final LeaveController controller = Get.find<LeaveController>();
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BackgroundImageWidget(
                mobileHeightFactor: 0.25,
                webHeight: 0.2,
                imagePath: AppImages.dashboardScreenBgImage,
              ),
              Padding(
                padding: const EdgeInsets.only(left: 20.0),
                child: Text(
                  "APPLY FOR LEAVE",
                  style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        20.height,
                        CustomDropdown(
                          id: 'leaveType',
                          hint: 'Leave Type',
                          items: controller.leaveTypeNames,
                          onChanged: controller.selectLeaveType,
                          controller: controller,
                        ),
                        20.height,

                        GetBuilder<LeaveController>(
                          id: 'reason',
                          builder: (controller) => CustomTextField(
                            hintText: 'Reason',
                            controller: controller.reasonController,
                            onChanged: controller.setReason,
                            errorText: controller.reasonError.isNotEmpty
                                ? controller.reasonError
                                : null,
                          ),
                        ),

                        20.height,
                        // Date Pickers
                        DatePickerField(
                          id: 'startDate',
                          hint: 'Leave Start Date',
                          controller: controller,
                        ),
                        20.height,
                        DatePickerField(
                          id: 'endDate',
                          hint: 'Leave End Date',
                          controller: controller,
                        ),
                        10.height,
                        Text("Manager Name",
                            style: AppTextStyle.mediumNormalText.copyWith(
                                color: AppColors.textGreyColor,
                                fontSize: 15,
                                fontWeight: FontWeight.bold)),
                        5.height,
                        TextField(
                          controller: TextEditingController(
                              text: searchManagerName ??
                                  "Manager not Assigned.."),
                          readOnly: true,
                          style: const TextStyle(
                              color: AppColors.disabledBackgroundColor),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                  color: AppColors.bottomBarBackColor,
                                  width: 2),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                  color: AppColors.bottomBarBackColor,
                                  width: 2),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                          ),
                        ),
                        70.height,

                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            GetBuilder<LeaveController>(
                              id: LeaveController.leaveRequestWidgetKey,
                              builder: (controller) => PrimaryElevatedButton(
                                borderColor: controller.enableApplyButton
                                    ? AppColors.parentBgColor
                                    : AppColors.textGreyColor.withOpacity(0.7),
                                label: "Apply",
                                //onPressed: controller.submitApplication,
                                onPressed: controller.enableApplyButton
                                    ? controller.submitApplication
                                    : null,
                                //buttonColor: AppColors.parentBgColor,
                                buttonColor: controller.enableApplyButton
                                    ? AppColors.parentBgColor
                                    : AppColors.textGreyColor,
                                showIcon: true,
                                iconPath: AppImages.coreArrowRight,
                              ),
                            ),
                          ],
                        ),
                        20.height,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: HcNormalAppbarWidget(
              title: 'Apply Leave',
            ),
          ),
        ],
      ),
    );
  }
}
