import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../leave/controller/leave_controller.dart';
import '../../leave/widget/custom_datepicked_filed_widget.dart';
import '../../leave/widget/custom_dropdown_widget.dart';
import '../../profile/controller/profile_controller.dart';
import 'package:office_book_app/features/dashboard/controller/shift_controller.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import '../controller/dashboard_controller.dart';
import 'package:collection/collection.dart';
import '../../../utils/widgets/hc_app_bar_widget.dart';

class MarkAttendanceApplyLeaveScreen extends StatelessWidget {
  const MarkAttendanceApplyLeaveScreen({super.key});

  void _handleBackNavigation(BuildContext context) {
    LocalStorageKeyStrings.appNavKey.currentContext!.pop();
  }

  @override
  Widget build(BuildContext context) {
    final dashboardController = Get.find<DashboardController>();
    return GetBuilder<DashboardController>(
      id: dashboardController.dashboardUiChangeKey,
      initState: (state) {
        state.controller?.applyLeaveForUser();
      },
      dispose: (state) {
        state.controller?.disposeApplyLeaveForUser();
      },
      builder: (dashboardController) {
        final leaveController = Get.find<LeaveController>();

        return WillPopScope(
          onWillPop: () async {
            _handleBackNavigation(context);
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
                    Expanded(
                      child: GetBuilder<LeaveController>(
                        id: LeaveController.leaveCountWidgetKey,
                        builder: (controller) {
                          if (controller.leaveTypeNames.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 10),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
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
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  20.height,
                                  GetBuilder<ProfileController>(
                                    id: ProfileController.allUsersWidgetKey,
                                    builder: (profileController) {
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          CustomTextField(
                                            onFieldTap: () {
                                              dashboardController
                                                      .isUserListVisible =
                                                  !dashboardController
                                                      .isUserListVisible;
                                              dashboardController.update([
                                                dashboardController
                                                    .dashboardUiChangeKey
                                              ]);
                                            },
                                            labelText: "Select User",
                                            controller: dashboardController
                                                .userSearchController,
                                            hintText: "Select User",
                                            border: true,
                                            focusNode: dashboardController
                                                .userFocusNode,
                                            onChanged: (val) =>
                                                dashboardController
                                                    .onUserSearchChanged(val),
                                            ontap: () {
                                              dashboardController
                                                      .isUserListVisible =
                                                  !dashboardController
                                                      .isUserListVisible;
                                              dashboardController.update([
                                                dashboardController
                                                    .dashboardUiChangeKey
                                              ]);
                                            },
                                            suffixIcon: GestureDetector(
                                              onTap: () {
                                                dashboardController
                                                        .isUserListVisible =
                                                    !dashboardController
                                                        .isUserListVisible;
                                                dashboardController.update([
                                                  dashboardController
                                                      .dashboardUiChangeKey
                                                ]);
                                              },
                                              child: Icon(
                                                dashboardController
                                                        .isUserListVisible
                                                    ? Icons.keyboard_arrow_up
                                                    : Icons.keyboard_arrow_down,
                                                color: AppColors.white,
                                              ),
                                            ),
                                            validator: (value) {
                                              if (leaveController
                                                      .selectedTargetUserId ==
                                                  null) {
                                                return "User selection is required";
                                              }
                                              return null;
                                            },
                                          ),
                                          if (dashboardController
                                              .isUserListVisible)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 8),
                                              constraints: const BoxConstraints(
                                                  maxHeight: 200),
                                              margin:
                                                  const EdgeInsets.only(top: 4),
                                              decoration: BoxDecoration(
                                                color: AppColors
                                                    .cardBackgroundColor,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                    color: AppColors
                                                        .parentBgColor
                                                        .withOpacity(0.3)),
                                              ),
                                              child: profileController
                                                      .isUsersLoading
                                                  ? const Center(
                                                      child: Padding(
                                                        padding: EdgeInsets.all(
                                                            16.0),
                                                        child:
                                                            CircularProgressIndicator(
                                                          color: AppColors
                                                              .parentBgColor,
                                                          strokeWidth: 2,
                                                        ),
                                                      ),
                                                    )
                                                  : profileController
                                                          .allUsers.isEmpty
                                                      ? const Center(
                                                          child: Padding(
                                                            padding:
                                                                EdgeInsets.all(
                                                                    16.0),
                                                            child: Text(
                                                              "No users found",
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .white70),
                                                            ),
                                                          ),
                                                        )
                                                      : ListView.builder(
                                                          shrinkWrap: true,
                                                          padding:
                                                              EdgeInsets.zero,
                                                          itemCount:
                                                              profileController
                                                                  .allUsers
                                                                  .length,
                                                          itemBuilder:
                                                              (context, index) {
                                                            final user =
                                                                profileController
                                                                        .allUsers[
                                                                    index];
                                                            final name =
                                                                '${user.user.firstName ?? ''} ${user.user.middleName ?? ''} ${user.user.lastName ?? ''}'
                                                                    .trim();
                                                            return InkWell(
                                                              onTap: () => dashboardController
                                                                  .onUserSelected(
                                                                      name,
                                                                      userId: user
                                                                          .user
                                                                          .id),
                                                              child: Padding(
                                                                padding: const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        16,
                                                                    vertical:
                                                                        12),
                                                                child: Text(
                                                                  name,
                                                                  style: const TextStyle(
                                                                      color: Colors
                                                                          .white),
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                        ),
                                            ),
                                        ],
                                      );
                                    },
                                  ),
                                  GetBuilder<LeaveController>(
                                    id: 'shiftSelection',
                                    builder: (controller) {
                                      if (controller.selectedTargetUserId ==
                                              null ||
                                          controller
                                              .selectedTargetUserId!.isEmpty) {
                                        return const SizedBox.shrink();
                                      }
                                      return GetBuilder<ShiftController>(
                                        id: ShiftController.shiftDropdownKey,
                                        builder: (shiftCtrl) {
                                          final selectedShift = shiftCtrl
                                              .availableShifts
                                              .firstWhereOrNull((s) =>
                                                  s.id?.toString() ==
                                                  controller.selectedShiftId);
                                          return Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              10.height,
                                              RichText(
                                                text: TextSpan(
                                                  children: [
                                                    TextSpan(
                                                      text: "Select Shift ",
                                                      style: AppTextStyle
                                                          .hintStyle
                                                          .copyWith(
                                                        color: AppColors
                                                            .textGreyColor,
                                                        fontSize: 16,
                                                      ),
                                                    ),
                                                    TextSpan(
                                                      text: "*",
                                                      style: AppTextStyle
                                                          .hintStyle
                                                          .copyWith(
                                                        color: AppColors
                                                            .redColorDark,
                                                        fontSize: 19,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              5.height,
                                              GestureDetector(
                                                onTap: () {
                                                  if (!shiftCtrl
                                                          .isShiftsLoading &&
                                                      shiftCtrl.availableShifts
                                                              .length >
                                                          1) {
                                                    _showShiftSelectionBottomSheet(
                                                        context, shiftCtrl);
                                                  }
                                                },
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 14,
                                                      vertical: 12),
                                                  decoration: BoxDecoration(
                                                    color: AppColors
                                                        .backgroundColor,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                    border: Border.all(
                                                      color: controller
                                                                      .selectedShiftError !=
                                                                  null &&
                                                              controller
                                                                  .selectedShiftError!
                                                                  .isNotEmpty
                                                          ? AppColors.redColor
                                                          : AppColors
                                                              .textGreyColor
                                                              .withValues(alpha:0.4),
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          shiftCtrl
                                                                  .isShiftsLoading
                                                              ? 'Loading shifts...'
                                                              : (selectedShift
                                                                      ?.shiftType ??
                                                                  'Select Shift'),
                                                          style: AppTextStyle
                                                              .mediumNormalText
                                                              .copyWith(
                                                            color: selectedShift !=
                                                                        null ||
                                                                    shiftCtrl
                                                                        .isShiftsLoading
                                                                ? AppColors
                                                                    .white
                                                                : AppColors
                                                                    .textGreyColor,
                                                            fontSize: 14,
                                                          ),
                                                        ),
                                                      ),
                                                      if (!shiftCtrl
                                                              .isShiftsLoading &&
                                                          shiftCtrl
                                                                  .availableShifts
                                                                  .length >
                                                              1)
                                                        const Icon(
                                                            Icons
                                                                .keyboard_arrow_down,
                                                            color: AppColors
                                                                .white),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              if (controller.selectedShiftId !=
                                                      null &&
                                                  controller
                                                          .selectedShiftTiming !=
                                                      null)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 6, left: 4),
                                                  child: Text(
                                                    "Shift Timing: ${controller.selectedShiftTiming!}",
                                                    style: AppTextStyle
                                                        .mediumNormalText
                                                        .copyWith(
                                                      color: AppColors
                                                          .parentBgColor,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                              if (controller
                                                          .selectedShiftError !=
                                                      null &&
                                                  controller.selectedShiftError!
                                                      .isNotEmpty)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 6.0, left: 4),
                                                  child: Text(
                                                    controller
                                                        .selectedShiftError!,
                                                    style: AppTextStyle
                                                        .hintStyle
                                                        .copyWith(
                                                      color: AppColors
                                                          .redColorDark,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                  ),
                                  20.height,
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 7),
                                    child: RichText(
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text: "Leave from ",
                                            style:
                                                AppTextStyle.hintStyle.copyWith(
                                              color: AppColors.textGreyColor,
                                              fontSize: 16,
                                            ),
                                          ),
                                          TextSpan(
                                            text: "*",
                                            style:
                                                AppTextStyle.hintStyle.copyWith(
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
                                        disabled: false,
                                        allowFutureDates: false,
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
                                            style:
                                                AppTextStyle.hintStyle.copyWith(
                                              color: AppColors.textGreyColor,
                                              fontSize: 16,
                                            ),
                                          ),
                                          TextSpan(
                                            text: "*",
                                            style:
                                                AppTextStyle.hintStyle.copyWith(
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
                                        disabled: false,
                                        allowFutureDates: false,
                                      );
                                    },
                                  ),
                                  10.height,
                                  GetBuilder<LeaveController>(
                                    id: LeaveController.uiUpdate,
                                    builder: (controller) {
                                      final days =
                                          controller.getCalculatedDays();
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
                                              style: AppTextStyle
                                                  .mediumNormalText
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
                                      return CustomDropdown(
                                        label: "Select Leave Type",
                                        id: 'leaveType',
                                        hint: 'Leave Type',
                                        items: controller.leaveTypeNames,
                                        onChanged: controller.selectLeaveType,
                                        controller: controller,
                                        border: true,
                                        errorText:
                                            controller.leaveTypeError.isNotEmpty
                                                ? controller.leaveTypeError
                                                : null,
                                        disabled: false,
                                      );
                                    },
                                  ),
                                  GetBuilder<LeaveController>(
                                    id: 'leaveAttachment',
                                    builder: (c) {
                                      final bool shouldShow =
                                          c.isAttachmentRequiredForSelectedType;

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
                                                    color:
                                                        AppColors.textGreyColor,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text: " *",
                                                  style: AppTextStyle.hintStyle
                                                      .copyWith(
                                                    color:
                                                        AppColors.redColorDark,
                                                    fontSize: 19,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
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
                                          10.height,
                                          if (c.attachmentFileNames.isNotEmpty)
                                            Wrap(
                                              spacing: 8,
                                              runSpacing: 8,
                                              children: List.generate(
                                                c.attachmentFileNames.length,
                                                (index) {
                                                  final fileName =
                                                      c.attachmentFileNames[
                                                          index];
                                                  return Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 10,
                                                        vertical: 6),
                                                    decoration: BoxDecoration(
                                                      color: AppColors
                                                          .bottomBarBackColor,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                      border: Border.all(
                                                        color: AppColors
                                                            .textGreyColor
                                                            .withOpacity(0.4),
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
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            maxLines: 1,
                                                            softWrap: false,
                                                            style: AppTextStyle
                                                                .hintStyle
                                                                .copyWith(
                                                              color: AppColors
                                                                  .white,
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                        ),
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
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          if (c.isUploading)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  top: 8.0),
                                              child: LinearProgressIndicator(
                                                value: c.uploadProgress,
                                                backgroundColor:
                                                    Colors.grey.shade700,
                                                valueColor:
                                                const    AlwaysStoppedAnimation<
                                                            Color>(
                                                        AppColors
                                                            .parentBgColor),
                                              ),
                                            ),
                                          if (c.attachmentError.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  top: 8.0),
                                              child: Text(
                                                c.attachmentError,
                                                style: AppTextStyle.hintStyle
                                                    .copyWith(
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
                                  GetBuilder<LeaveController>(
                                    id: 'halfMode',
                                    builder: (c) {
                                      return Row(
                                        children: [
                                          _HalfModeTab(
                                            label: 'Full Day',
                                            selected: c.halfSelectionMode == 0,
                                            onTap: () => c.setHalfMode(0),
                                            disabled: false,
                                          ),
                                          const SizedBox(width: 10),
                                          _HalfModeTab(
                                            label: 'Custom',
                                            selected: c.halfSelectionMode == 1,
                                            onTap: () => c.setHalfMode(1),
                                            disabled: false,
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                  GetBuilder<LeaveController>(
                                    id: 'customHalf',
                                    builder: (c) {
                                      if (c.halfSelectionMode != 1) {
                                        return const SizedBox.shrink();
                                      }
                                      final fromDate = c.startDate;
                                      final toDate = c.endDate;
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const SizedBox(height: 12),
                                          Builder(builder: (_) {
                                            final sameDay =
                                                c.startDate != null &&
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
                                                          c.startHalfDayType ==
                                                                  'F'
                                                              ? 'First Half'
                                                              : 'Second Half',
                                                      onChanged: (val) => c
                                                          .setStartHalfFromLabel(
                                                              val),
                                                      disabled: false,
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
                                                    value: c.startHalfDayType ==
                                                            'F'
                                                        ? 'First Half'
                                                        : 'Second Half',
                                                    onChanged: (val) =>
                                                        c.setStartHalfFromLabel(
                                                            val),
                                                    disabled: false,
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: _HalfDropdown(
                                                    label:
                                                        'To ${DateTimeConversion.formatBackendDateWithIST(toDate.toString())}',
                                                    value:
                                                        c.endHalfDayType == 'F'
                                                            ? 'First Half'
                                                            : 'Second Half',
                                                    onChanged: (val) =>
                                                        c.setEndHalfFromLabel(
                                                            val),
                                                    disabled: false,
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
                                                    padding:
                                                        const EdgeInsets.only(
                                                            top: 6.0),
                                                    child: Text(
                                                      c.customHalfError,
                                                      style: AppTextStyle
                                                          .hintStyle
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
                                      labelText: "Reason For Leave",
                                      border: true,
                                      hintText: 'Reason for leave',
                                      controller: controller.reasonController,
                                      onChanged: controller.setReason,
                                      errorText:
                                          controller.reasonError.isNotEmpty
                                              ? controller.reasonError
                                              : null,
                                      maxLines: 3,
                                    ),
                                  ),
                                  15.height,
                                  SafeArea(
                                    bottom: true,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        GetBuilder<LeaveController>(
                                          id: LeaveController
                                              .leaveRequestWidgetKey,
                                          builder: (controller) =>
                                              PrimaryElevatedButton(
                                            borderColor:
                                                AppColors.parentBgColor,
                                            label: "Apply",
                                            onPressed: () => dashboardController
                                                .submitLeaveApplication(),
                                            buttonColor:
                                                AppColors.parentBgColor,
                                            showIcon: true,
                                            iconPath: AppImages.coreArrowRight,
                                          ),
                                        ),
                                      ],
                                    ),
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
                  top: 50,
                  left: 20,
                  right: 20,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => _handleBackNavigation(context),
                        child: const Icon(
                          Icons.arrow_back_ios,
                          color: AppColors.black,
                        ),
                      ),
                      20.width,
                      Text(
                        'Apply Leave',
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
      },
    );
  }

  void _showShiftSelectionBottomSheet(
      BuildContext context, ShiftController shiftCtrl) {
    final controller = Get.find<LeaveController>();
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
              const Divider(color: AppColors.textGreyColor),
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
                      controller
                          .update(['shiftSelection', 'leaveRequestWidgetKey']);
                      LocalStorageKeyStrings.appNavKey.currentContext!.pop();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.parentBgColor.withValues(alpha:0.2)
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
                            shift.shiftType ?? 'Unknown',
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
