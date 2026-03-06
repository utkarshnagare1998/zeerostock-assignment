import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/comp_off_controller.dart';

class CompOffApplySheet extends StatefulWidget {
  final DateTime selectedDate;
  const CompOffApplySheet({super.key, required this.selectedDate});

  @override
  State<CompOffApplySheet> createState() => _CompOffApplySheetState();
}

class _CompOffApplySheetState extends State<CompOffApplySheet> {
  late CompOffController controller;
  bool isReasonFilled = false;

  @override
  void initState() {
    super.initState();
    
    if (Get.isRegistered<CompOffController>()) {
      controller = Get.find<CompOffController>();
    } else {
      controller = Get.put(CompOffController());
    }

    controller.selectedDate = widget.selectedDate;
    controller.update([controller.uiKey]);
     controller.clearReason();
  }

  @override
  void dispose() {
    controller.resetForm();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPadding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      duration: const Duration(milliseconds: 200),
      curve: Curves.decelerate,
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Comp Off Leave',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    )),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(color: AppColors.textGreyColor),
            12.height,
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Select Date ',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(
                    text: '*',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: Colors.red,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            8.height,
            GetBuilder<CompOffController>(
              id: controller.uiKey,
              builder: (controller) => _DateField(
                date: controller.selectedDate,
                onTap: () async {},
              ),
            ),
            16.height,
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Reason ',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(
                    text: '*',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: Colors.red,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            8.height,
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF383A40),
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                controller: controller.reasonController,
                onChanged: (value) {
                  controller.clearReasonError();
                 
                    controller.updateReason(value); 
                },
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Enter reason',
                  hintStyle: AppTextStyle.hintStyle
                      .copyWith(color: AppColors.textGreyColor),
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                style: AppTextStyle.mediumNormalText
                    .copyWith(color: AppColors.white),
              ),
            ),
            GetBuilder<CompOffController>(
              id: CompOffController.reasonErrorKey,
              builder: (_) => controller.reasonError.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        controller.reasonError,
                        style: AppTextStyle.hintStyle
                            .copyWith(color: AppColors.redColor),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            16.height,
            GetBuilder<CompOffController>(
              id: 'managerLabel',
              builder: (controller) {
                return controller.hasSelfApproval
                    ? Text(
                        'Self Approval',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'Manager ',
                              style: AppTextStyle.mediumNormalText.copyWith(
                                color: AppColors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextSpan(
                              text: '*',
                              style: AppTextStyle.mediumNormalText.copyWith(
                                color: Colors.red,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
              },
            ),
            6.height,
            GetBuilder<CompOffController>(
              id: 'manager',
              builder: (controller) {
                final String managerDisplay =
                    controller.managerName ?? 'Manager not Assigned';

                // Check if we're using self-approval as fallback (no mapped manager)
                final String? mappedManager =
                    GetStorage().read(LocalStorageKeyStrings.searchManagerName);
                final bool isUsingSelfApproval =
                    (mappedManager == null || mappedManager.trim().isEmpty) &&
                        controller.hasSelfApproval;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF383A40),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        managerDisplay,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: isUsingSelfApproval
                              ? AppColors.parentBgColor
                              : AppColors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (isUsingSelfApproval)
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
            GetBuilder<CompOffController>(
              id: CompOffController.managerErrorKey,
              builder: (_) => controller.managerError.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        controller.managerError,
                        style: AppTextStyle.hintStyle
                            .copyWith(color: AppColors.redColor),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            20.height,
            SafeArea(
              bottom: true,
              top: false,
              right: false,
              left: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _actionButton(
                    'Cancel',
                    AppColors.backgroundColor,
                    AppColors.redColorDark,
                    () {
                      Navigator.of(context).pop();
                    },
                    context,
                  ),
           Padding(
       padding: const EdgeInsets.only(left: 10),
        child: GetBuilder<CompOffController>(
    id: controller.uiKey,
    builder: (controller) {
      return ElevatedButton(
        onPressed: controller.isReasonFilled ? controller.submit : null,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              controller.isReasonFilled ? Colors.green : Colors.grey,
          side:  BorderSide( color:AppColors.textGreyColor.withValues(alpha:0.7), width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 8),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          "Save",
          style: AppTextStyle.largeHeader
              .copyWith(fontSize: 12, color: AppColors.white,),
        ),
      );
    },
  ),
),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _actionButton(String text, Color color, Color buttonTextColor,
    VoidCallback? onPressed, BuildContext context) {
  return OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      backgroundColor: AppColors.backgroundColor,
      foregroundColor: buttonTextColor,
      side: BorderSide(color: buttonTextColor),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      minimumSize: const Size(60, 32),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
    child: Text(
      text,
      style: AppTextStyle.largeHeader.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: buttonTextColor,
      ),
    ),
  );
}

class _DateField extends StatelessWidget {
  final DateTime date;
  final VoidCallback onTap;
  const _DateField({required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF383A40),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        onTap: onTap,
        title: Text(
          DateTimeConversion.formatDate(date),
          style: AppTextStyle.mediumNormalText.copyWith(color: AppColors.white),
        ),
      ),
    );
  }
}
