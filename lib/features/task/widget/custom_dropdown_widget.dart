import 'package:dropdown_search/dropdown_search.dart';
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
        GetBuilder<TaskController>(
          id: id,
          builder: (_) => DropdownSearch<String>(
            items: (filter, loadProps) => items,
            selectedItem: id == 'leaveType'
                ? controller.selectedLeaveType
                : controller.selectedManager,
            popupProps: PopupProps.menu(
              fit: FlexFit.loose,
              showSearchBox: true,
              searchFieldProps: const TextFieldProps(
                style: TextStyle(color: AppColors.white),
                decoration: InputDecoration(
                  hintText: "Search",
                  hintStyle: TextStyle(color: AppColors.white),
                ),
              ),
              menuProps: const MenuProps(
                backgroundColor: Color(0xFF383A40),
              ),
              itemBuilder: (context, item, isDisabled, isSelected) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    item,
                    style: const TextStyle(color: AppColors.white),
                  ),
                );
              },
            ),
            dropdownBuilder: (context, item) {
              return Text(
                item ?? hint,
                style: const TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
            decoratorProps: DropDownDecoratorProps(
              decoration: InputDecoration(
                hintStyle: AppTextStyle.hintStyle.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: AppColors.whiteColor,
                  ),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: AppColors.whiteColor,
                  ),
                ),
              ),
            ),
            suffixProps: const DropdownSuffixProps(
              dropdownButtonProps:
                  DropdownButtonProps(iconSize: 20, color: AppColors.white),
            ),
            onChanged: (value) {
              onChanged(value);
            },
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
