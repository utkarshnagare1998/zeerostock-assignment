import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/profile/controller/profile_controller.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/navigation/app_routes.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/constants/button_strings.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/text_form_fields/title_text_form_field.dart';
import '../../profile/model/profile_user_model.dart';
import '../controller/attendance_regularization_controller.dart';
import '../controller/calendar_controller.dart';
import 'package:go_router/go_router.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';

class AttendanceRegularizationBottomSheet extends StatelessWidget {
  final AttendanceRegularizationController controller =
      Get.find<AttendanceRegularizationController>();
  final CalendarController calencontroller = Get.find<CalendarController>();
  AttendanceRegularizationBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: AppColors.bottomBarBackColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppStrings.attendanceRegularizationText,
                style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white),
              ),
              10.height,
              Text(
                  DateTimeConversion.formatDateTime(
                      calencontroller.selectedDate),
                  style: AppTextStyle.mediumNormalText.copyWith(
                      fontWeight: FontWeight.bold, color: AppColors.white)),
              20.height,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildTimePicker(AppStrings.startTimeText, true, context),
                  _buildTimePicker(AppStrings.endTimeText, false, context),
                ],
              ),
              GetBuilder<AttendanceRegularizationController>(
                id: controller.errorWidgetkey,
                builder: (controller) => TitleTextFormField(
                  isStarTitleRequired: true,
                  title: AppStrings.reasonForRegularizationText,
                  hintText: AppStrings.enterReasonText,
                  borderColor: AppColors.textGreyColor,
                  maxLines: 3,
                  controller: controller.reasonControllerr,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppStrings.pleaseenterAReasonText;
                    }
                    return null;
                  },
                ),
              ),
              10.height,
              GetBuilder<ProfileController>(
                id: ProfileController.profileUserDataWidgetKey,
                builder: (controller) {
                  UserMapping? getCurrentUserMapping(
                      String clientId, List<UserMapping> userMappings) {
                    if (userMappings.isEmpty) return null;

                    try {
                      return userMappings.firstWhere(
                        (mapping) => mapping.clientId == clientId,
                      );
                    } catch (e) {
                      return userMappings.first;
                    }
                  }

                  String clientId =
                      GetStorage().read(LocalStorageKeyStrings.clientId);
                  final data = controller.profileUserDataResponse;
                  final currentMapping = getCurrentUserMapping(
                      clientId, data?.user?.userMappings ?? []);
                  final BottomNavBarController bottomNavController = Get.find<BottomNavBarController>();
                  final bool hasSelfApproval = bottomNavController.hasPermissionAction('MP', 'self_leave_approver');

                  // Priority: show manager from mapping if available; else if self-approval, show logged-in user
                  String managerDisplay = 'Manager Not Assigned...';
                  if (currentMapping?.managers != null) {
                    managerDisplay = "${currentMapping!.managers!.firstName?.toString() ?? ''} ${currentMapping.managers!.lastName ?? ''}".trim();
                    if (managerDisplay.isEmpty) managerDisplay = 'Manager Not Assigned...';
                  } else if (hasSelfApproval) {
                    managerDisplay = GetStorage().read(LocalStorageKeyStrings.userName) ?? 'Manager Not Assigned...';
                  }

                  return TitleTextFormField(
                    readOnly: true,
                    title: currentMapping?.managers != null ? 'Manager Name' : (hasSelfApproval ? 'Self Approval' : 'Manager Name'),
                    hintText: managerDisplay,
                    borderColor: AppColors.textGreyColor,
                    hintTextColor: (currentMapping?.managers != null)
                        ? AppColors.white
                        : (hasSelfApproval ? AppColors.parentBgColor : AppColors.white),
                  );
                },
              ),
              15.height,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () {
                      LocalStorageKeyStrings.appNavKey.currentContext
                          ?.push(AppRoutes.leaveApplyScreen);
                    },
                    child: Text(AppStrings.applyIeaveInsteadText,
                        style: AppTextStyle.mediumHeader
                            .copyWith(color: AppColors.textGreyColor)),
                  ),
                  GetBuilder<AttendanceRegularizationController>(
                    id: controller.timePickerWidgetKey,
                    builder: (controller) => PrimaryElevatedButton(
                      label: ButtonStrings.saveText,
                      borderColor: controller.isSaveButtonEnable
                          ? AppColors.parentBgColor
                          : AppColors.textGreyColor.withOpacity(0.7),
                      buttonColor: const Color(0xFF98BE12),
                      onPressed: controller.isSaveButtonEnable
                          ? () {
                              if (controller.reasonControllerr.text.isEmpty) {
                                controller.errorMessage =
                                    AppStrings.pleaseenterAReasonText;
                                controller.update([controller.errorWidgetkey]);
                                return;
                              }

                              if (controller.validate()) {
                                controller.regularizationRequest(
                                    DateTimeConversion.formatHeaderDate(
                                        calencontroller.selectedDate));
                              }
                            }
                          : null,
                    ),
                  ),
                ],
              ),
              20.height,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimePicker(
      String label, bool isStartTime, BuildContext context) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.only(
            right: isStartTime ? 8.0 : 0, left: isStartTime ? 0 : 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: AppTextStyle.largeHeader
                    .copyWith(fontSize: 14, color: Colors.white)),
            10.height,
            GestureDetector(
              onTap: () => controller.pickTime(
                  isStartTime: isStartTime, context: context),
              child: GetBuilder<AttendanceRegularizationController>(
                id: controller.timePickerWidgetKey,
                builder: (controller) {
                  TimeOfDay? selectedTime =
                      isStartTime ? controller.startTime : controller.endTime;
                  final errorMessage =
                      !isStartTime ? controller.errorMessage : '';
                  return Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.bottomBarBackColor,
                          border: Border.all(color: AppColors.textGreyColor),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              selectedTime != null
                                  ? selectedTime.format(context).split(" ")[0]
                                  : "--:--",
                              style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 16, color: AppColors.white),
                            ),
                            Row(
                              children: [
                                Text(
                                  AppStrings.amText,
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: selectedTime != null &&
                                            selectedTime.period == DayPeriod.am
                                        ? AppColors.parentBgColor
                                        : Colors.grey,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "|",
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  AppStrings.pmText,
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: selectedTime != null &&
                                            selectedTime.period == DayPeriod.pm
                                        ? AppColors.parentBgColor
                                        : Colors.grey,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 40,
                        child: errorMessage.isNotEmpty
                            ? Text(
                                errorMessage,
                                style: AppTextStyle.mediumHeader.copyWith(
                                  color: Colors.redAccent,
                                  fontSize: 13,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
