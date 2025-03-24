import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/leave/controller/leave_controller.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../../utils/constants/app_colors.dart';

class CustomDropdown extends StatelessWidget {
  final String id;
  final String hint;
  final List<String> items;
  final Function(String?) onChanged;
  final LeaveController controller;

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
          child: GetBuilder<LeaveController>(
            id: id,
            builder: (_) => DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                hint: Text(
                  hint,
                  style: TextStyle(color: Colors.grey.shade400),
                ),
                value: id == 'leaveType'
                    ? controller.selectedLeaveType
                    : controller.selectedManager,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: Colors.white,
                ),
                iconSize: 24,
                elevation: 16,
                dropdownColor: Colors.transparent,
                style: AppTextStyle.hintStyle,
                onChanged: onChanged,
                items: items.map<DropdownMenuItem<String>>((String item) {
                  return DropdownMenuItem<String>(
                      value: item,
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        height: MediaQuery.of(context).size.height,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: AppColors.buttonBackgroundColor,
                        ),
                        child: Text(item,
                            style: AppTextStyle.hintStyle.copyWith(
                                color: AppColors.whiteColor,
                                fontWeight: FontWeight.bold)),
                      ));
                }).toList(),
              ),
            ),
          ),
        ),
        GetBuilder<LeaveController>(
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
                    child: Text(errorText,
                        style: AppTextStyle.hintStyle
                            .copyWith(color: AppColors.redColor)),
                  )
                : const SizedBox.shrink();
          },
        ),
      ],
    );
  }
}
