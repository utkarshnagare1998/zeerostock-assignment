import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../utils/extension/sized_box_extension.dart';
import 'package:intl/intl.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/buttons/primary_outlined_button.dart';

class EnhancedCancelReasonSheet {
  static showCancelSheet({
    required Function(String) addCallBack,
    required String leaveType,
    required DateTime leaveDate,
     DateTime? leaveFrom,
     DateTime? leaveTill,
  }) {
    CommonBottomSheet.show(
      body: EnhancedCancelBottomSheetContent(
        addCallBack: addCallBack,
        leaveType: leaveType,
        leaveDate: leaveDate,
         leaveFrom: leaveFrom,
        leaveTill: leaveTill,
      ),
    );
  }
}

class EnhancedCancelBottomSheetContent extends StatefulWidget {
  final Function(String) addCallBack;
  final String leaveType;
  final DateTime leaveDate;
    final DateTime? leaveFrom;
  final DateTime? leaveTill;

  const EnhancedCancelBottomSheetContent({
    super.key,
    required this.addCallBack,
    required this.leaveType,
    required this.leaveDate,
      required this.leaveFrom,
    required this.leaveTill,
  });

  @override
  State<EnhancedCancelBottomSheetContent> createState() =>
      _EnhancedCancelBottomSheetContentState();
}

class _EnhancedCancelBottomSheetContentState
    extends State<EnhancedCancelBottomSheetContent> {
  final TextEditingController _reasonController = TextEditingController();
  late ValueNotifier<bool> isButtonEnabled;

  @override
  void initState() {
    super.initState();
    isButtonEnabled = ValueNotifier(false);
    _reasonController.addListener(() {
      isButtonEnabled.value = _reasonController.text.trim().isNotEmpty;
    });
  }

  String _displayLeaveType(String? raw) {
    final key = (raw ?? '').toLowerCase().trim();

    final String roleName =
        GetStorage().read(LocalStorageKeyStrings.roleName)?.toString().toLowerCase() ??
            '';
    final bool isCandidate = roleName == 'candidate';

    if (isCandidate && (key == 'unpaid leave' || key == 'unpaid_leave')) {
      return 'Leave';
    }

    switch (key) {
      case 'unpaid_leave':
        return 'Unpaid Leave';
      case 'compensatory_off':
        return 'Compensatory Off';
      default:
        if (key.isEmpty) return 'Unknown Leave';
        return key
            .split('_')
            .map((w) => w.isEmpty ? w : (w[0].toUpperCase() + w.substring(1)))
            .join(' ');
    }
  }

  @override
  Widget build(BuildContext context) { 
    final DateTime? rangeStart = widget.leaveFrom ?? widget.leaveTill ?? widget.leaveDate;
    final DateTime? rangeEnd = widget.leaveTill ?? widget.leaveFrom ?? widget.leaveDate;
    final String formattedRange;
    if (rangeStart != null && rangeEnd != null) {
      if (rangeStart.isAtSameMomentAs(rangeEnd)) {
        formattedRange = DateFormat("dd/MM/yyyy").format(rangeStart);
      } else {
        formattedRange =
            '${DateFormat("dd/MM/yyyy").format(rangeStart)} to ${DateFormat("dd/MM/yyyy").format(rangeEnd)}';
      }
    } else {
      formattedRange = DateFormat("dd/MM/yyyy").format(widget.leaveDate);
    }

    final formattedLeaveType = _displayLeaveType(widget.leaveType);

    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(top: 30, left: 15, right: 15, bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Cancel Approved Leave",
                style: AppTextStyle.largeHeader.copyWith(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              20.height,

              // Leave Type (Read-only)
              Text(
                "Leave Type",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              8.height,
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.bottomBarBackColor.withValues(alpha:0.5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.lightGreyColor),
                ),
                child: Text(
                  formattedLeaveType,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontSize: 15,
                  ),
                ),
              ),
              16.height,

              // Leave Date (Read-only)
              Text(
                "Leave Date",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              8.height,
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.bottomBarBackColor.withValues(alpha:0.5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.lightGreyColor),
                ),
                child: Text(
                  formattedRange,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontSize: 15,
                  ),
                ),
              ),
              16.height,

              // Cancel Reason (Input)
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Cancel Reason ',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.textGreyColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: '*',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: Colors.red,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              8.height,
              TextFormField(
                controller: _reasonController,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r"[a-zA-Z0-9\s.,!?'-]"),
                  ),
                ],
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
                cursorColor: AppColors.parentBgColor,
                decoration: InputDecoration(
                  hintText: "Enter reason for cancellation",
                  hintStyle: AppTextStyle.hintStyle,
                  border: const OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.lightGreyColor),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.parentBgColor),
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.lightGreyColor),
                  ),
                  disabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.lightGreyColor),
                  ),
                ),
                maxLines: 3,
                minLines: 2,
              ),
              20.height,

              SafeArea(
                bottom: kIsWeb ? true : Platform.isAndroid,
                maintainBottomViewPadding: true,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      PrimaryOutlinedButton(
                        borderColor: AppColors.redColor,
                        label: 'Cancel',
                        textColor: AppColors.redColor,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 30, vertical: 5),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                      10.width,
                      ValueListenableBuilder<bool>(
                        valueListenable: isButtonEnabled,
                        builder: (context, value, child) {
                          return PrimaryElevatedButton(
                            buttonColor: AppColors.redColor,
                            label: 'Cancel leave',
                            padding: const EdgeInsets.symmetric(
                                horizontal: 25, vertical: 5),
                            onPressed: value
                                ? () {
                                    Navigator.pop(context);
                                    widget.addCallBack(_reasonController.text.trim());
                                  }
                                : null,
                          );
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
    );
  }

  @override
  void dispose() {
    _reasonController.dispose();
    isButtonEnabled.dispose();
    super.dispose();
  }
}
