import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/profile/controller/profile_controller.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/comp_off_controller.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
 
class CompOffApplySheet extends StatefulWidget {
  final DateTime selectedDate;
  const CompOffApplySheet({super.key, required this.selectedDate});
 
  @override
  State<CompOffApplySheet> createState() => _CompOffApplySheetState();
}
 
class _CompOffApplySheetState extends State<CompOffApplySheet> {
  late CompOffController controller;
 
  @override
  void initState() {
    super.initState();
    // Initialize controller only once
    if (Get.isRegistered<CompOffController>()) {
      controller = Get.find<CompOffController>();
    } else {
      controller = Get.put(CompOffController());
    }
   
    // Set the selected date
    controller.selectedDate = widget.selectedDate;
    controller.update([controller.uiKey]);
  }
 
  @override
  void dispose() {
    // Clear form whenever the widget is disposed (bottom sheet closes)
    controller.resetForm();
    super.dispose();
  }
 
  @override
  Widget build(BuildContext context) {
    return AnimatedPadding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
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
            Text('Select Date*',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                )),
            8.height,
            GetBuilder<CompOffController>(
              id: controller.uiKey,
              builder: (controller) => _DateField(
                date: controller.selectedDate,
                onTap: () async {
                  // Add date picker functionality here
                },
              ),
            ),
            16.height,
            Text('Reason *',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                )),
            8.height,
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF383A40),
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                controller: controller.reasonController,
                onChanged: (_) => controller.clearReasonError(),
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Enter reason',
                  hintStyle: AppTextStyle.hintStyle.copyWith(color: AppColors.textGreyColor),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                style: AppTextStyle.mediumNormalText.copyWith(color: AppColors.white),
              ),
            ),
            GetBuilder<CompOffController>(
              id: CompOffController.reasonErrorKey,
              builder: (_) => controller.reasonError.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        controller.reasonError,
                        style: AppTextStyle.hintStyle.copyWith(color: AppColors.redColor),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            16.height,
            GetBuilder<CompOffController>(
              id: 'managerLabel',
              builder: (controller) {
                return Text(controller.hasSelfApproval ? 'Self Approval' : 'Manager *',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ));
              },
            ),    
            6.height,
            GetBuilder<CompOffController>(
              id: 'manager',
              builder: (controller) {
                final String managerDisplay = controller.managerName ?? 'Manager not Assigned..';
                
                // Check if we're using self-approval as fallback (no mapped manager)
                final String? mappedManager = GetStorage().read(LocalStorageKeyStrings.searchManagerName);
                final bool isUsingSelfApproval = (mappedManager == null || mappedManager.trim().isEmpty) && 
                                               controller.hasSelfApproval;
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF383A40),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        managerDisplay,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: isUsingSelfApproval ? AppColors.parentBgColor : AppColors.white,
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
                        style: AppTextStyle.hintStyle.copyWith(color: AppColors.redColor),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            20.height,
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: controller.submit,
                  icon: const Icon(Icons.save, size: 18),
                  label: const Text('Save'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.parentBgColor,
                  ),
                ),
                12.width,
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.cancel, size: 18, color: Colors.white),
                  label: const Text('Cancel'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.redColor),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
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