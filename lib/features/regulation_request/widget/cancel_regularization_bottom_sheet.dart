import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/regulation_request/controller/cancel_regularization_controller.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';


class CancelRegularizationBottomSheet {
  static showCancelSheet({
    required Function(String) addCallBack,
    required String regularizationId,
    required String employeeName,
    required String date,
    required String inTime,
    required String outTime,
    required String clientId,
    required Function(String) onFetchApprover,
  }) {
    CommonBottomSheet.show(
      body: CancelRegularizationBottomSheetContent(
        addCallBack: addCallBack,
        regularizationId: regularizationId,
        employeeName: employeeName,
        date: date,
        inTime: inTime,
        outTime: outTime,
        clientId: clientId,
        onFetchApprover: onFetchApprover,
      ),
    );
  }
}

class CancelRegularizationBottomSheetContent extends StatefulWidget {
  final Function(String) addCallBack;
  final String regularizationId;
  final String employeeName;
  final String date;
  final String inTime;
  final String outTime;
  final String clientId;
  final Function(String) onFetchApprover;

  const CancelRegularizationBottomSheetContent({
    super.key,
    required this.addCallBack,
    required this.regularizationId,
    required this.employeeName,
    required this.date,
    required this.inTime,
    required this.outTime,
    required this.clientId,
    required this.onFetchApprover,
  });

  @override
  State<CancelRegularizationBottomSheetContent> createState() =>
      _CancelRegularizationBottomSheetContentState();
}

class _CancelRegularizationBottomSheetContentState
    extends State<CancelRegularizationBottomSheetContent> {
  final TextEditingController _reasonController = TextEditingController();
  late ValueNotifier<bool> isButtonEnabled;
  late CancelRegularizationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.put(CancelRegularizationController());
    isButtonEnabled = ValueNotifier(false);
    _reasonController.addListener(() {
      isButtonEnabled.value = _reasonController.text.trim().isNotEmpty;
    });
    _controller.fetchApprover(widget.regularizationId, widget.onFetchApprover);
  }

  @override
  void dispose() {
    _reasonController.dispose();
    isButtonEnabled.dispose();
    Get.delete<CancelRegularizationController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Padding(
        padding: MediaQuery.of(context).viewInsets,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(top: 20, left: 20, right: 20, bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Cancel Regularization Request",
                    style: AppTextStyle.largeHeader.copyWith(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
              Divider(
                color: Colors.white.withOpacity(0.2),
                thickness: 1,
              ),
              20.height,

              
              Text(
                "Name:",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                  fontSize: 14,
                ),
              ),
              5.height,
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.bottomBarBackColor.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.lightGreyColor),
                ),
                child: Text(
                  widget.employeeName,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              16.height,

              Text(
                "Date:",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                  fontSize: 14,
                ),
              ),
              5.height,
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.bottomBarBackColor.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.lightGreyColor),
                ),
                child: Text(
                 DateTimeConversion.formatDateDynamic(widget.date),
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              16.height,

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "In Time",
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.textGreyColor,
                            fontSize: 14,
                          ),
                        ),
                        5.height,
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          decoration: BoxDecoration(
                            color: AppColors.bottomBarBackColor.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.lightGreyColor),
                          ),
                          child: Text(
                            widget.inTime,
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  10.width,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Out Time",
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.textGreyColor,
                            fontSize: 14,
                          ),
                        ),
                        5.height,
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          decoration: BoxDecoration(
                            color: AppColors.bottomBarBackColor.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.lightGreyColor),
                          ),
                          child: Text(
                            widget.outTime,
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              16.height,

              Text(
                "Approver",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                  fontSize: 14,
                ),
              ),
              5.height,
              GetBuilder<CancelRegularizationController>(
                builder: (controller) {
                  final String? mappedManager = GetStorage().read(LocalStorageKeyStrings.searchManagerName);
                  
                  final String managerDisplay = controller.approverName.isNotEmpty && 
                                                controller.approverName != 'N/A' && 
                                                controller.approverName != 'Manager not Assigned'
                          ? controller.approverName
                          : (mappedManager != null && mappedManager.trim().isNotEmpty
                              ? mappedManager
                              : 'Manager not Assigned');
                  
                  final bool isUsingSelfApproval = (mappedManager == null || mappedManager.trim().isEmpty) &&
                      controller.approverName.isEmpty;
                  
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.bottomBarBackColor.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.lightGreyColor),
                        ),
                        child: controller.isLoadingApprover
                            ? Row(
                                children: [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.parentBgColor,
                                    ),
                                  ),
                                  8.width,
                                  Text(
                                    "Loading...",
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                      color: Colors.white.withOpacity(0.6),
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              )
                            : Text(
                                managerDisplay,
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: isUsingSelfApproval
                                      ? AppColors.parentBgColor
                                      : Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                      if (isUsingSelfApproval && !controller.isLoadingApprover)
                        Padding(
                          padding: const EdgeInsets.only(top: 6.0),
                          child: Text(
                            'You have self-approval permission',
                            style: AppTextStyle.smallNormalText.copyWith(
                              color: AppColors.parentBgColor,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              16.height,

              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Reason for Cancellation',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.textGreyColor,
                        fontSize: 14,
                      ),
                    ),
                    TextSpan(
                      text: '*',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.redColorDark,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              8.height,
              Container(
                decoration: BoxDecoration(
                  color: AppColors.bottomBarBackColor.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.lightGreyColor),
                ),
                child: TextField(
                  controller: _reasonController,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter cancel Reason',
                    hintStyle: AppTextStyle.mediumNormalText.copyWith(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  maxLines: 3,
                  minLines: 2,
                ),
              ),
              20.height,

              SafeArea(
                bottom: kIsWeb ? true : Platform.isAndroid,
                maintainBottomViewPadding: true,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                   OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.bottomBarBackColor,
                        side: BorderSide(color: AppColors.lightGreyColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 18,
                          ),
                          8.width,
                          Text(
                            'Cancel',
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    10.width,
                     ValueListenableBuilder<bool>(
                      valueListenable: isButtonEnabled,
                      builder: (context, value, child) {
                        return ElevatedButton(
                          onPressed: value
                              ? () {
                                  Navigator.pop(context);
                                  widget.addCallBack(_reasonController.text.trim());
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: value
                                ? AppColors.parentBgColor
                                : AppColors.disabledBackgroundColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.save,
                                color: Colors.white,
                                size: 18,
                              ),
                              8.width,
                              Text(
                                'Apply',
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

