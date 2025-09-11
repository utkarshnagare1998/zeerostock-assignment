import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/comp_off_controller.dart';

class CompOffApplySheet extends StatelessWidget {
  const CompOffApplySheet({super.key});

  @override
  Widget build(BuildContext context) {
    if (Get.isRegistered<CompOffController>()) {
      Get.delete<CompOffController>(force: true);
    }
    final controller = Get.put(CompOffController());
    controller.resetForm();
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
          _DateField(
            date: controller.selectedDate,
            onTap: () async {
              final now = DateTime.now();
              final firstOfMonth = DateTime(now.year, now.month, 1);
              final picked = await showDatePicker(
                context: context,
                initialDate: controller.selectedDate,
                firstDate: firstOfMonth,
                lastDate: now,
                selectableDayPredicate: (day) =>
                    day.isAfter(firstOfMonth.subtract(const Duration(days: 1))) &&
                    day.isBefore(now.add(const Duration(days: 1))),
                builder: (context, child) {
                  return Theme(
                    data: ThemeData.dark().copyWith(
                      colorScheme: const ColorScheme.dark(
                        primary: AppColors.parentBgColor,
                        surface: AppColors.bottomBarBackColor,
                        onSurface: Colors.white,
                      ),
                      dialogTheme: const DialogThemeData(
                        backgroundColor: AppColors.backgroundColor,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (picked != null) {
                controller.selectedDate = picked;
                controller.update([controller.uiKey]);
              }
            },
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
                hintStyle:
                    AppTextStyle.hintStyle.copyWith(color: AppColors.textGreyColor),
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
          Text('Manager *',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              )),
          6.height,
          GetBuilder<CompOffController>(
            id: 'manager',
            builder: (_) => Text(controller.managerName ?? 'Manager not Assigned..',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                )),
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
                  side: const BorderSide(color: AppColors.textGreyColor),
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
          style:
              AppTextStyle.mediumNormalText.copyWith(color: AppColors.white),
        ),
        trailing: const Icon(Icons.close, color: AppColors.textGreyColor),
      ),
    );
  }
}


