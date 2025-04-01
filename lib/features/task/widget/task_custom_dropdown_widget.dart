import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/task/controller/task_create_controller.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import '../../../utils/constants/app_colors.dart';

class TaskCustomDropdownWidget extends StatelessWidget {
  final String id;
  final String hint;
  final List<String> items;
  final Function(String?) onChanged;
  final TaskCreateController controller;
  final String? Function(String?)? validator;

  const TaskCustomDropdownWidget({
    super.key,
    required this.id,
    required this.hint,
    required this.items,
    required this.onChanged,
    required this.controller,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GetBuilder<TaskCreateController>(
          id: id,
          builder: (_) => DropdownSearch<String>(
            items: (filter, loadProps) => items,
            popupProps: PopupProps.menu(
              fit: FlexFit.loose,
              showSearchBox: true,
              searchFieldProps: TextFieldProps(
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
                enabled: true,
                cursorColor: AppColors.parentBgColor,
                decoration: InputDecoration(
                  hintText: "Search",
                  hintStyle: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                  enabledBorder: const UnderlineInputBorder(
                    borderSide:
                        BorderSide(color: AppColors.textGreyColor, width: 2),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide:
                        BorderSide(color: AppColors.parentBgColor, width: 2),
                  ),
                ),
              ),
              menuProps: const MenuProps(
                backgroundColor: AppColors.bottomBarBackColor,
              ),
              itemBuilder: (context, item, isDisabled, isSelected) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    item,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                );
              },
            ),
            dropdownBuilder: (context, item) {
              return Text(
                item ?? "",  // Changed from 'item ?? hint' to 'item ?? ""'
                style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15),
              );
            },
            decoratorProps: DropDownDecoratorProps(
              decoration: InputDecoration(
                hintText: hint,  // Keep this hint text
                hintStyle: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: AppColors.textGreyColor,
                  ),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
            suffixProps: const DropdownSuffixProps(
              dropdownButtonProps:
                  DropdownButtonProps(iconSize: 20, color: AppColors.white),
            ),
            onChanged: onChanged,
            validator: validator,
            autoValidateMode: AutovalidateMode.onUserInteraction,
          ),
        ),
        // Error message section
        GetBuilder<TaskCreateController>(
          id: '${id}Error',
          builder: (_) {
            String errorText = '';

            if (id == controller.taskTypeKey &&
                controller.managerError.isNotEmpty) {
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