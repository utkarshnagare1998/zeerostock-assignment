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
    final leaveStatistics = controller.leaveDataResponseCount?.leaveStatistics;
    if (leaveStatistics == null || leaveStatistics.isEmpty) {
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
    // Check if we're using self-approval as fallback (no mapped manager)
    final String? mappedManager = GetStorage().read(LocalStorageKeyStrings.searchManagerName);
    final bool isUsingSelfApproval = (mappedManager == null || mappedManager.trim().isEmpty) &&
        controller.hasSelfLeaveApproverPermission;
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
                child: GetBuilder<LeaveController>(
                  id: LeaveController.leaveCountWidgetKey,
                  builder: (controller) {
                    // If no leave types available, show centered message and hide all form data
                    if (controller.leaveTypeNames.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.block,
                                size: 80,
                                color: AppColors.textGreyColor,
                              ),
                              20.height,
                              Text(
                                'No leave types available',
                                style: AppTextStyle.largeHeader.copyWith(
                                  color: AppColors.textGreyColor,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              10.height,
                              Text(
                                'please contact your administrator',
                                style: AppTextStyle.hintStyle.copyWith(
                                  color: AppColors.textGreyColor,
                                  fontSize: 16,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return Padding(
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
                                mainAxisAlignment: MainAxisAlignment.end,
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
                            GetBuilder<LeaveController>(
                              id: 'halfDay',
                              builder: (controller) {
                                if (!controller.isHalfDay) return const SizedBox.shrink();
                                final String? selected = controller.halfDayType; // 'F' or 'S'
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF383A40),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          _HalfChip(
                                            label: 'First Half',
                                            selected: selected == 'F',
                                            onTap: () => controller.setHalfDayType('First Half'),
                                          ),
                                          const SizedBox(width: 8),
                                          _HalfChip(
                                            label: 'Second Half',
                                            selected: selected == 'S',
                                            onTap: () => controller.setHalfDayType('Second Half'),
                                          ),
                                        ],
                                      ),
                                    ),
                                    GetBuilder<LeaveController>(
                                      id: 'halfDayTypeError',
                                      builder: (_) => controller.halfDayTypeError.isNotEmpty
                                          ? Padding(
                                              padding: const EdgeInsets.only(top: 6.0),
                                              child: Text(
                                                controller.halfDayTypeError,
                                                style: AppTextStyle.hintStyle.copyWith(color: AppColors.redColor),
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                  ],
                                );
                              },
                            ),
                            10.height,
                            // 20.height,
                            Text(
                                isUsingSelfApproval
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
                                  color: isUsingSelfApproval
                                      ? AppColors.parentBgColor
                                      : AppColors.disabledBackgroundColor),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: isUsingSelfApproval
                                          ? AppColors.parentBgColor
                                          : AppColors.bottomBarBackColor,
                                      width: 2),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: isUsingSelfApproval
                                          ? AppColors.parentBgColor
                                          : AppColors.bottomBarBackColor,
                                      width: 2),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                suffixIcon: isUsingSelfApproval
                                    ? const Icon(Icons.verified_user,
                                        color: AppColors.parentBgColor)
                                    : null,
                              ),
                            ),
                            if (isUsingSelfApproval)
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
              title: 'Apply Leave',
            ),
          ),
        ],
      ),
    );
  }
}
class _HalfChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _HalfChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.parentBgColor : const Color(0xFF2A2D3A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppColors.parentBgColor
                : Colors.white.withOpacity(0.3),
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.parentBgColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              const Icon(
                Icons.check_circle,
                color: Colors.black,
                size: 16,
              ),
              6.width,
            ],
            Text(
              label,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: selected ? Colors.black : Colors.white,
                fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}