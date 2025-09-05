import 'package:flutter/material.dart';
import 'package:get/get.dart';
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

class ApplyLeaveWidget extends StatefulWidget {
  const ApplyLeaveWidget({super.key});

  @override
  State<ApplyLeaveWidget> createState() => _ApplyLeaveWidgetState();
}

class _ApplyLeaveWidgetState extends State<ApplyLeaveWidget> {
  final LeaveController controller = Get.find<LeaveController>();

  @override
  void initState() {
    super.initState();

    if (controller.leaveDataResponseCount == null ||
        controller.leaveDataResponseCount!.leaveStatistics == null ||
        controller.leaveDataResponseCount!.leaveStatistics!.isEmpty) {
      controller.getAllLeaveCount();
    }
  }

  @override
  void dispose() {
    controller.clearFormData();
    controller.update(['reason']);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get manager name based on permission
    String? managerName = controller.getManagerName;
    String displayText = managerName ?? "Manager not Assigned..";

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
                        GetBuilder<LeaveController>(
                          id: LeaveController.leaveCountWidgetKey,
                          builder: (controller) {
                            if (controller.leaveTypeNames.isEmpty) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8.0),
                                child: Text(
                                  'No leave types available',
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: AppColors.textGreyColor,
                                    fontSize: 14,
                                  ),
                                ),
                              );
                            }

                            return CustomDropdown(
                              id: 'leaveType',
                              hint: 'Leave Type',
                              items: controller.leaveTypeNames,
                              onChanged: controller.selectLeaveType,
                              controller: controller,
                            );
                          },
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
                        20.height,
                    // 20.height,
                    GetBuilder<LeaveController>(
                      id: 'halfDay',
                      builder: (controller) => Row(
                        mainAxisAlignment: MainAxisAlignment.end, // This moves content to the right
                        children: [
                          Text(
                            "Half Day Leave",
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.textGreyColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Checkbox(
                            value: controller.isHalfDay,
                            onChanged: (value) {
                              controller.setHalfDay(value ?? false);
                            },
                            activeColor: AppColors.parentBgColor,
                            checkColor: AppColors.white,
                          ),
                        ],
                      ),
                    ),
                    10.height,

                    // 20.height,
                        Text(
                            controller.hasSelfLeaveApproverPermission
                                ? "Self Approval"
                                : "Manager Name",
                            style: AppTextStyle.mediumNormalText.copyWith(
                                color: AppColors.textGreyColor,
                                fontSize: 15,
                                fontWeight: FontWeight.bold)),
                        5.height,
                        TextField(
                          controller: TextEditingController(text: displayText),
                          readOnly: true,
                          style: TextStyle(
                              color: controller.hasSelfLeaveApproverPermission
                                  ? AppColors.parentBgColor
                                  : AppColors.disabledBackgroundColor),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                  color:
                                      controller.hasSelfLeaveApproverPermission
                                          ? AppColors.parentBgColor
                                          : AppColors.bottomBarBackColor,
                                  width: 2),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                  color:
                                      controller.hasSelfLeaveApproverPermission
                                          ? AppColors.parentBgColor
                                          : AppColors.bottomBarBackColor,
                                  width: 2),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            suffixIcon:
                                controller.hasSelfLeaveApproverPermission
                                    ? const Icon(Icons.verified_user,
                                        color: AppColors.parentBgColor)
                                    : null,
                          ),
                        ),
                        if (controller.hasSelfLeaveApproverPermission)
                          Padding(
                            padding: const EdgeInsets.only(top: 5.0),
                            child: Text(
                              "You have self-approval permission",
                              style: AppTextStyle.smallNormalText.copyWith(
                                  color: AppColors.parentBgColor, fontSize: 12),
                            ),
                          ),
                        70.height,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            GetBuilder<LeaveController>(
                              id: LeaveController.leaveRequestWidgetKey,
                              builder: (controller) => PrimaryElevatedButton(
                                borderColor: AppColors.parentBgColor,
                                label: "Apply",
                                onPressed: () {
                                  controller.submitApplication();
                                  FocusScope.of(context)
                                      .requestFocus(FocusNode());
                                },
                                buttonColor: AppColors.parentBgColor,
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