import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/navigation/app_routes.dart';
import '../controller/leave_controller.dart';
import 'custom_datepicked_filed_widget.dart';
import 'custom_dropdown_widget.dart';
import '../../dashboard/controller/shift_controller.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final leaveStatistics =
          controller.leaveDataResponseCount?.leaveStatistics;
      if (leaveStatistics == null || leaveStatistics.isEmpty) {
        controller.getAllLeaveCount();
      }

      final shiftCtrl = Get.find<ShiftController>();
      shiftCtrl.fetchShifts();
      controller.autoSelectShift();
        controller.autoSelectLeaveType();
    });
  }

  @override
  void dispose() {
    controller.clearFormData();
    controller.update(['reason']);
    super.dispose();
  }

  void _handleBackNavigation() {
    if (controller.isEditMode) {
      controller.clearFormData();
    }
    LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRoutes.leave);
  }

  @override
  Widget build(BuildContext context) {
    // Get manager name based on permission
    String? managerName = controller.getManagerName;
    String displayText = managerName ?? "Manager not Assigned";
    // Check if we're using self-approval as fallback (no mapped manager)
    final String? mappedManager =
        GetStorage().read(LocalStorageKeyStrings.searchManagerName);
    final bool isUsingSelfApproval =
        (mappedManager == null || mappedManager.trim().isEmpty) &&
            controller.hasSelfLeaveApproverPermission;
    return WillPopScope(
      onWillPop: () async {
        _handleBackNavigation();
        return false;
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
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
                    controller.isEditMode ? "UPDATE LEAVE" : "APPLY FOR LEAVE",
                    style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontSize: 17,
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
                              const  Icon(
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
                              GetBuilder<LeaveController>(
                                id: 'shiftSelection',
                                builder: (controller) {
                                  final String roleName = GetStorage().read(LocalStorageKeyStrings.roleName)?.toString().toLowerCase() ?? '';
                                  if (roleName == 'candidate') {
                                    return const SizedBox.shrink();
                                  }

                                  final shiftCtrl = Get.find<ShiftController>();
                                  if (shiftCtrl.availableShifts.isEmpty) {
                                    return const SizedBox.shrink();
                                  }

                                  final selectedShift = shiftCtrl
                                      .availableShifts
                                      .firstWhereOrNull(
                                    (s) =>
                                        s.id?.toString() ==
                                        controller.selectedShiftId,
                                  );

                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 7),
                                        child: RichText(
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text: "Select Shift ",
                                                style: AppTextStyle.hintStyle
                                                    .copyWith(
                                                  color:
                                                      AppColors.textGreyColor,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              TextSpan(
                                                text: "*",
                                                style: AppTextStyle.hintStyle
                                                    .copyWith(
                                                  color: AppColors.redColorDark,
                                                  fontSize: 19,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        onTap:
                                            (controller.isOnlyReasonEditMode ||
                                                    shiftCtrl.availableShifts
                                                            .length ==
                                                        1)
                                                ? null
                                                : () {
                                                    _showShiftSelectionBottomSheet(
                                                        context, shiftCtrl);
                                                  },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 12),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: Border.all(
                                                    color: controller.selectedShiftError != null
                                                        ? AppColors.redColor
                                                        : AppColors.textGreyColor.withValues(alpha:0.4),
                                                    width: controller.selectedShiftError != null ? 1.5 : 1,
                                                ),                                                  
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                selectedShift?.shiftType?.capitalizeEachWord() ??
                                                    'Select Shift',
                                                style: AppTextStyle
                                                    .mediumNormalText
                                                    .copyWith(
                                                  color: selectedShift != null
                                                      ? AppColors.white
                                                      : AppColors.textGreyColor,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              if (shiftCtrl.availableShifts
                                                          .length >
                                                      1 &&
                                                  !controller
                                                      .isOnlyReasonEditMode)
                                            const    Icon(
                                                  Icons.keyboard_arrow_down,
                                                  color:
                                                      AppColors.textGreyColor,
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      10.height,
                                      if (controller.selectedShiftTiming !=
                                          null) ...[
                                        8.height,
                                        Text(
                                          "Shift Timing: ${controller.selectedShiftTiming!}",
                                          style: AppTextStyle.mediumNormalText
                                              .copyWith(
                                            color: AppColors.parentBgColor,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                      if (controller.selectedShiftError != null)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 2),
                                          child: Text(
                                            controller.selectedShiftError!,
                                            style: AppTextStyle.hintStyle
                                                .copyWith(
                                                    color: AppColors.redColorDark,
                                                    fontSize: 12),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                              8.height,

                              Padding(
                                padding: const EdgeInsets.only(bottom: 7),
                                child: RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: "Leave from ",
                                        style: AppTextStyle.hintStyle.copyWith(
                                          color: AppColors.textGreyColor,
                                          fontSize: 16,
                                        ),
                                      ),
                                      TextSpan(
                                        text: "*",
                                        style: AppTextStyle.hintStyle.copyWith(
                                          color: AppColors.redColorDark,
                                          fontSize: 19,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              GetBuilder<LeaveController>(
                                id: LeaveController.uiUpdate,
                                builder: (controller) {
                                  return DatePickerField(
                                    id: 'startDate',
                                    hint: 'Leave Start Date',
                                    controller: controller,
                                    disabled: controller.isOnlyReasonEditMode,
                                    allowFutureDates: true,
                                  );
                                },
                              ),
                              10.height,
                              Padding(
                                padding: const EdgeInsets.only(bottom: 7),
                                child: RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: "Leave till ",
                                        style: AppTextStyle.hintStyle.copyWith(
                                          color: AppColors.textGreyColor,
                                          fontSize: 16,
                                        ),
                                      ),
                                      TextSpan(
                                        text: "*",
                                        style: AppTextStyle.hintStyle.copyWith(
                                          color: AppColors.redColorDark,
                                          fontSize: 19,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              GetBuilder<LeaveController>(
                                id: LeaveController.uiUpdate,
                                builder: (controller) {
                                  return DatePickerField(
                                    id: 'endDate',
                                    hint: 'Leave End Date',
                                    controller: controller,
                                    disabled: controller.isOnlyReasonEditMode,
                                    allowFutureDates: true,
                                  );
                                },
                              ),

                              10.height,

                              GetBuilder<LeaveController>(
                                id: LeaveController.uiUpdate,
                                builder: (controller) {
                                  final days = controller.getCalculatedDays();
                                  final hasSelectedDates =
                                      controller.startDate != null &&
                                          controller.endDate != null;
                                  final formattedDays = (days % 1 == 0)
                                      ? days.toInt().toString()
                                      : days.toStringAsFixed(1);

                                  return Visibility(
                                    visible: hasSelectedDates,
                                    child: Row(
                                      children: [
                                        Text(
                                          'Total Days: $formattedDays',
                                          style: AppTextStyle.mediumNormalText
                                              .copyWith(
                                            color: AppColors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),

                              8.height,
                             GetBuilder<LeaveController>(
  id: LeaveController.uiUpdate,
  builder: (controller) {
    if (controller.leaveTypeNames.length == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "Leave Type ",
                    style: AppTextStyle.hintStyle.copyWith(
                      color: AppColors.textGreyColor,
                      fontSize: 16,
                    ),
                  ),
                  TextSpan(
                    text: "*",
                    style: AppTextStyle.hintStyle.copyWith(
                      color: AppColors.redColorDark,
                      fontSize: 19,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.textGreyColor.withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              controller.leaveTypeNames.first,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 16,
              ),
            ),
          ),
        ],
      );
    }

    return CustomDropdown(
      label: "Select Leave Type",
      id: 'leaveType',
      hint: 'Leave Type',
      items: controller.leaveTypeNames,
      onChanged: controller.selectLeaveType,
      controller: controller,
      border: true,
      errorText: controller.leaveTypeError.isNotEmpty
          ? controller.leaveTypeError
          : null,
      disabled: controller.isOnlyReasonEditMode,
    );
  },
),
                              GetBuilder<LeaveController>(
                                id: 'leaveAttachment',
                                builder: (c) {
                                  // Show attachment section if:
                                  // 1. Not in reason-only edit mode AND attachment is required, OR
                                  // 2. In reason-only edit mode AND there are existing attachments to show
                                  final bool hasAttachments =
                                      c.attachmentFileNames.isNotEmpty ||
                                          c.uploadedFiles.isNotEmpty;
                                  final bool shouldShow = (!c
                                              .isOnlyReasonEditMode &&
                                          c.isAttachmentRequiredForSelectedType) ||
                                      (c.isOnlyReasonEditMode && hasAttachments);

                                  if (!shouldShow) {
                                    return const SizedBox.shrink();
                                  }

                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      12.height,
                                      RichText(
                                        text: TextSpan(
                                          children: [
                                            TextSpan(
                                              text: "Attachment Upload",
                                              style: AppTextStyle.hintStyle
                                                  .copyWith(
                                                color: c.isOnlyReasonEditMode
                                                    ? AppColors.textGreyColor
                                                        .withValues(alpha:0.5)
                                                    : AppColors.textGreyColor,
                                                fontSize: 16,
                                              ),
                                            ),
                                            if (!c.isOnlyReasonEditMode)
                                              TextSpan(
                                                text: " *",
                                                style: AppTextStyle.hintStyle
                                                    .copyWith(
                                                  color: AppColors.redColorDark,
                                                  fontSize: 19,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      if (!c.isOnlyReasonEditMode) ...[
                                        5.height,
                                        SizedBox(
                                          width: double.infinity,
                                          child: PrimaryElevatedButton(
                                            label: c.uploadedFiles.isNotEmpty
                                                ? "${c.uploadedFiles.length} file(s) selected"
                                                : "Select File",
                                            onPressed: c.isFileButtonDisabled
                                                ? null
                                                : c.pickLeaveAttachment,
                                            borderColor:
                                                AppColors.textGreyColor,
                                            fontSize: 14,
                                            textColor: AppColors.white,
                                          ),
                                        ),
                                      ],
                                      10.height,
                                      if (c.attachmentFileNames.isNotEmpty)
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: List.generate(
                                            c.attachmentFileNames.length,
                                            (index) {
                                              final fileName =
                                                  c.attachmentFileNames[index];
                                              return Opacity(
                                                opacity: c.isOnlyReasonEditMode
                                                    ? 0.6
                                                    : 1.0,
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 10,
                                                      vertical: 6),
                                                  decoration: BoxDecoration(
                                                    color: c.isOnlyReasonEditMode
                                                        ? AppColors
                                                            .bottomBarBackColor
                                                            .withValues(alpha:0.5)
                                                        : AppColors
                                                            .bottomBarBackColor,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                    border: Border.all(
                                                      color:
                                                          c.isOnlyReasonEditMode
                                                              ? AppColors
                                                                  .textGreyColor
                                                                  .withValues(alpha:0.3)
                                                              : AppColors
                                                                  .textGreyColor
                                                                  .withValues(alpha:0.4),
                                                    ),
                                                  ),
                                                  constraints:
                                                      const BoxConstraints(
                                                          maxWidth: 150),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Flexible(
                                                        child: Text(
                                                          fileName,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          maxLines: 1,
                                                          softWrap: false,
                                                          style: AppTextStyle
                                                              .hintStyle
                                                              .copyWith(
                                                            color: c.isOnlyReasonEditMode
                                                                ? AppColors
                                                                    .white
                                                                    .withValues(alpha:0.6)
                                                                : AppColors
                                                                    .white,
                                                            fontSize: 12,
                                                          ),
                                                        ),
                                                      ),
                                                      if (!c
                                                          .isOnlyReasonEditMode) ...[
                                                        6.width,
                                                        InkWell(
                                                          onTap: () => c
                                                              .removeUploadedFile(
                                                                  index),
                                                          child: const Icon(
                                                              Icons.close,
                                                              color:
                                                                  Colors.white,
                                                              size: 16),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      if (!c.isOnlyReasonEditMode &&
                                          c.isUploading)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 8.0),
                                          child: LinearProgressIndicator(
                                            value: c.uploadProgress,
                                            backgroundColor:
                                                Colors.grey.shade700,
                                            valueColor:
                                            const    AlwaysStoppedAnimation<Color>(
                                                    AppColors.parentBgColor),
                                          ),
                                        ),
                                      if (!c.isOnlyReasonEditMode &&
                                          c.attachmentError.isNotEmpty)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 8.0),
                                          child: Text(
                                            c.attachmentError,
                                            style:
                                                AppTextStyle.hintStyle.copyWith(
                                              color: AppColors.redColorDark,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                              15.height,
                              // New Half Selection Tabs
                              GetBuilder<LeaveController>(
                                id: 'halfMode',
                                builder: (c) {
                                  return Row(
                                    children: [
                                      _HalfModeTab(
                                        label: 'Full Day',
                                        selected: c.halfSelectionMode == 0,
                                        onTap: () => c.setHalfMode(0),
                                        disabled: c.isOnlyReasonEditMode,
                                      ),
                                      const SizedBox(width: 10),
                                      _HalfModeTab(
                                        label: 'Custom',
                                        selected: c.halfSelectionMode == 1,
                                        onTap: () => c.setHalfMode(1),
                                        disabled: c.isOnlyReasonEditMode,
                                      ),
                                    ],
                                  );
                                },
                              ),
                              GetBuilder<LeaveController>(
                                id: 'customHalf',
                                builder: (c) {
                                  if (c.halfSelectionMode != 1)
                                    return const SizedBox.shrink();
                                  final fromDate = c.startDate;
                                  final toDate = c.endDate;
                                  final isDisabled = c.isOnlyReasonEditMode;
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 12),
                                      Builder(builder: (_) {
                                        final sameDay = c.startDate != null &&
                                            c.endDate != null &&
                                            DateUtils.isSameDay(
                                                c.startDate, c.endDate);
                                        if (sameDay) {
                                          return Row(
                                            children: [
                                              Expanded(
                                                child: _HalfDropdown(
                                                  label:
                                                      'On (${DateTimeConversion.formatBackendDateWithIST(fromDate.toString())})',
                                                  value:
                                                      c.startHalfDayType == 'F'
                                                          ? 'First Half'
                                                          : 'Second Half',
                                                  onChanged: (val) =>
                                                      c.setStartHalfFromLabel(
                                                          val),
                                                  disabled: isDisabled,
                                                ),
                                              ),
                                            ],
                                          );
                                        }
                                        return Row(
                                          children: [
                                            Expanded(
                                              child: _HalfDropdown(
                                                label:
                                                    'From ${DateTimeConversion.formatBackendDateWithIST(fromDate.toString())}',
                                                value: c.startHalfDayType == 'F'
                                                    ? 'First Half'
                                                    : 'Second Half',
                                                onChanged: (val) => c
                                                    .setStartHalfFromLabel(val),
                                                disabled: isDisabled,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: _HalfDropdown(
                                                label:
                                                    'To ${DateTimeConversion.formatBackendDateWithIST(toDate.toString())}',
                                                value: c.endHalfDayType == 'F'
                                                    ? 'First Half'
                                                    : 'Second Half',
                                                onChanged: (val) =>
                                                    c.setEndHalfFromLabel(val),
                                                disabled: isDisabled,
                                              ),
                                            ),
                                          ],
                                        );
                                      }),
                                      GetBuilder<LeaveController>(
                                        id: 'customHalfError',
                                        builder: (_) => c
                                                .customHalfError.isNotEmpty
                                            ? Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 6.0),
                                                child: Text(
                                                  c.customHalfError,
                                                  style: AppTextStyle.hintStyle
                                                      .copyWith(
                                                          color: AppColors
                                                              .redColor),
                                                ),
                                              )
                                            : const SizedBox.shrink(),
                                      ),
                                    ],
                                  );
                                },
                              ),
                              20.height,
                              GetBuilder<LeaveController>(
                                id: 'reason',
                                builder: (controller) => CustomTextField(
                                  obscureText: false,
                                  labelText: controller.isOnlyReasonEditMode
                                      ? "Cancel Reason"
                                      : "Reason For Leave",
                                  border: true,
                                  hintText: controller.isOnlyReasonEditMode
                                      ? 'Cancel Reason'
                                      : 'Reason for leave',
                                  controller: controller.reasonController,
                                  onChanged: controller.setReason,
                                  errorText: controller.reasonError.isNotEmpty
                                      ? controller.reasonError
                                      : null,
                                  maxLines: 3,
                                ),
                              ),
                              // 20.height,
                              // Text(
                              //     isUsingSelfApproval
                              //         ? "Self Approval"
                              //         : "Manager Name",
                              //     style: AppTextStyle.mediumNormalText.copyWith(
                              //       color: AppColors.textGreyColor,
                              //       fontSize: 16,
                              //     )),
                              // 5.height,
                              // TextField(
                              // controller: TextEditingController(text: displayText),
                              //   readOnly: true,
                              //   style: TextStyle(
                              //       color: isUsingSelfApproval
                              //           ? AppColors.parentBgColor
                              //           : AppColors.disabledBackgroundColor),
                              //   decoration: InputDecoration(
                              //     border: InputBorder.none,
                              //     enabledBorder: OutlineInputBorder(
                              //       borderSide: BorderSide(
                              //           color: isUsingSelfApproval
                              //               ? AppColors.parentBgColor
                              //               : AppColors.greyTextColor,
                              //           width: 2),
                              //     ),
                              //     focusedBorder: OutlineInputBorder(
                              //       borderSide: BorderSide(
                              //           color: isUsingSelfApproval
                              //               ? AppColors.parentBgColor
                              //               : AppColors.greyTextColor,
                              //           width: 2),
                              //     ),
                              //     contentPadding: const EdgeInsets.symmetric(
                              //         horizontal: 12, vertical: 8),
                              //     suffixIcon: isUsingSelfApproval
                              //         ? const Icon(Icons.verified_user,
                              //             color: AppColors.parentBgColor)
                              //         : null,
                              //   ),
                              // ),
                              // if (isUsingSelfApproval)
                              //   Padding(
                              //     padding: const EdgeInsets.only(top: 5.0),
                              //     child: Text(
                              //       "You have self-approval permission",
                              //     style: AppTextStyle.smallNormalText.copyWith(
                              //         color: AppColors.parentBgColor, fontSize: 12),
                              //     ),
                              //   ),

                              15.height,
                              SafeArea(
                                bottom: true,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    GetBuilder<LeaveController>(
                                      id: LeaveController.leaveRequestWidgetKey,
                                      builder: (controller) =>
                                          PrimaryElevatedButton(
                                        borderColor: AppColors.parentBgColor,
                                        label: controller.isEditMode
                                            ? "Update"
                                            : "Apply",
                                        onPressed: () {
                                          if (controller.isEditMode) {
                                            controller.updateLeaveRequest();
                                          } else {
                                            controller.submitApplication();
                                          }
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
                              ),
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
              top: 50,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: _handleBackNavigation,
                    child: const Icon(
                      Icons.arrow_back_ios,
                      color: AppColors.black,
                    ),
                  ),
                  20.width,
                  Text(
                    controller.isEditMode ? 'Update Leave' : 'Apply Leave',
                    style: AppTextStyle.largeHeader.copyWith(
                        color: AppColors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  50.width,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showShiftSelectionBottomSheet(
      BuildContext context, ShiftController shiftCtrl) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.bottomBarBackColor,
            borderRadius:  BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              16.height,
              Text(
                'Select Shift',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),
        const      Divider(color: AppColors.textGreyColor),
              ListView.builder(
                shrinkWrap: true,
                itemCount: shiftCtrl.availableShifts.length,
                itemBuilder: (context, index) {
                  final shift = shiftCtrl.availableShifts[index];
                  final isSelected =
                      shift.id?.toString() == controller.selectedShiftId;
                  return InkWell(
                    onTap: () {
                      controller.selectedShiftId = shift.id?.toString();
                      controller.validateShift();
                      controller.update(['shiftSelection']);
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.parentBgColor .withValues(alpha:0.2)
                            : Colors.transparent,
                        border: Border(
                          bottom: BorderSide(
                            color: AppColors.textGreyColor.withValues(alpha:0.3),
                            width: 0.5,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            (shift.shiftType ?? 'Unknown').capitalizeEachWord(),
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: isSelected
                                  ? AppColors.parentBgColor
                                  : AppColors.white,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check,
                              color: AppColors.parentBgColor,
                              size: 20,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              20.height,
            ],
          ),
        );
      },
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
                : Colors.white.withValues(alpha:0.3),
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.parentBgColor.withValues(alpha:0.3),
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

class _HalfModeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool disabled;
  const _HalfModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
    this.disabled = false,
  });
  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: disabled ? 0.6 : 1.0,
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.parentBgColor
                : AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color:
                  selected ? AppColors.parentBgColor : AppColors.textGreyColor,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: disabled
                  ? (selected
                      ? AppColors.white.withValues(alpha:0.7)
                      : AppColors.white.withValues(alpha:0.5))
                  : (selected
                      ? AppColors.white
                      : AppColors.white.withValues(alpha:0.8)),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _HalfDropdown extends StatelessWidget {
  final String label;
  final String value;
  final ValueChanged<String?> onChanged;
  final bool disabled;
  const _HalfDropdown({
    required this.label,
    required this.value,
    required this.onChanged,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: disabled
                ? AppColors.textGreyColor.withValues(alpha:0.5)
                : AppColors.textGreyColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 36,
          width: 130,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: disabled
                  ? AppColors.cardBackgroundColor.withValues(alpha:0.5)
                  : AppColors.cardBackgroundColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: disabled
                      ? AppColors.textGreyColor.withValues(alpha:0.3)
                      : AppColors.textGreyColor.withValues(alpha:0.4),
                  width: 1),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                isDense: true,
                iconEnabledColor: disabled
                    ? AppColors.white.withValues(alpha:0.5)
                    : AppColors.white,
                iconDisabledColor: AppColors.white.withValues(alpha:0.5),
                dropdownColor: AppColors.cardBackgroundColor,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: disabled
                      ? AppColors.white.withValues(alpha:0.6)
                      : AppColors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                items: [
                  DropdownMenuItem(
                    value: 'First Half',
                    child: Text(
                      'First Half',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Second Half',
                    child: Text(
                      'Second Half',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                onChanged: disabled ? null : onChanged,
                menuMaxHeight: 180,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

String _fmt(DateTime d) {
  return "${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}";
}
