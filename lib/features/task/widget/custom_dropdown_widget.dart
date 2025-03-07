import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/task/controller/task_controller.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import '../../../utils/constants/app_colors.dart';

class CustomDropdown extends StatelessWidget {
  final String id;
  final String hint;
  final List<String> items;
  final Function(String?) onChanged;
  final TaskController controller;

  const CustomDropdown({
    super.key,
    required this.id,
    required this.hint,
    required this.items,
    required this.onChanged,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.grey.shade600)),
          ),
          child: GetBuilder<TaskController>(
            id: id, // Ensure correct ID is used
            builder: (_) => DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                hint: Text(
                  hint,
                  style: AppTextStyle.hintStyle.copyWith(
                      color: AppColors.textGreyColor,
                      fontWeight: FontWeight.bold),
                ),
                value: id == 'leaveType'
                    ? controller.selectedLeaveType
                    : controller.selectedManager,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.white,
                ),
                iconSize: 24,
                elevation: 16,
                dropdownColor: const Color(0xFF383A40),
                style: AppTextStyle.hintStyle,
                onChanged: onChanged,
                items: items.map<DropdownMenuItem<String>>((String item) {
                  return DropdownMenuItem<String>(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
        GetBuilder<TaskController>(
          id: '${id}Error',
          builder: (_) {
            String errorText = '';
            if (id == 'leaveType') {
              errorText = controller.leaveTypeError;
            } else if (id == 'manager') {
              errorText = controller.managerError;
            }

            return errorText.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 8.0, left: 0),
                    child: Text(
                      errorText,
                      style: AppTextStyle.hintStyle.copyWith(
                        color: AppColors.redColor,
                      ),
                    ),
                  )
                : const SizedBox.shrink();
          },
        ),
      ],
    );
  }
}
