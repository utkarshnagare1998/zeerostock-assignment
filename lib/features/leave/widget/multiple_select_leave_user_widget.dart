import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:go_router/go_router.dart';

import '../controller/leave_controller.dart';

class MultipleSelectLeaveUserWidget extends StatelessWidget {
  final String id;
  final String hint;
  final List<String> items;
  final Function(List<String>) onChanged;
  final LeaveController controller;
  final String? Function(List<String>)? validator;

  const MultipleSelectLeaveUserWidget({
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
        GetBuilder<LeaveController>(
          id: id,
          builder: (_) => Theme(
            data: Theme.of(context).copyWith(
              checkboxTheme: CheckboxThemeData(
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                ),
                fillColor: WidgetStateProperty.resolveWith<Color>((states) {
                  if (states.contains(WidgetState.selected)) {
                    return AppColors.parentBgColor;
                  }
                  return Colors.transparent;
                }),
                checkColor: WidgetStateProperty.all(AppColors.white),
                side: WidgetStateBorderSide.resolveWith((states) {
                  if (!states.contains(WidgetState.selected)) {
                    return const BorderSide(
                      color: AppColors.parentBgColor,
                      width: 1,
                    );
                  }
                  return BorderSide.none;
                }),
              ),
            ),
            child: DropdownSearch<String>.multiSelection(
              items: (filter, loadProps) => items,
              selectedItems: controller.getSelectedItems(id),
              popupProps: PopupPropsMultiSelection.menu(
                validationBuilder: (context, items) {
                  return Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.parentBgColor),
                      onPressed: () {
                        final selected = controller.getSelectedItems(id);
                        onChanged(selected);
                        controller.updateSelectedItems(id, selected);
                        final error = validator?.call(selected);
                        if (error != null && error.isNotEmpty) {
                          controller.setError(id, error);
                        } else {
                          controller.clearError(id);
                        }
                        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
                      },
                      child: Text(
                        "Ok",
                        style: AppTextStyle.smallHeader
                            .copyWith(color: AppColors.whiteColor),
                      ),
                    ),
                  );
                },
                showSearchBox: true,
                searchFieldProps: TextFieldProps(
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w400,
                    fontSize: 15,
                  ),
                  cursorColor: AppColors.parentBgColor,
                  decoration: InputDecoration(
                    hintText: "Search Here",
                    hintStyle: AppTextStyle.hintStyle,
                    enabledBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(
                        color: AppColors.textGreyColor,
                        width: 2,
                      ),
                    ),
                    focusedBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(
                        color: AppColors.parentBgColor,
                        width: 2,
                      ),
                    ),
                  ),
                ),
                menuProps: const MenuProps(
                  backgroundColor: AppColors.bottomBarBackColor,
                ),
                itemBuilder: (context, item, isDisabled, isSelected) {
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(item,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.whiteColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        )),
                  );
                },
              ),
              dropdownBuilder: (context, selectedItems) {
                if (selectedItems.isEmpty) {
                  return Text(
                    hint,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.textGreyColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                  );
                }

                String displayText = selectedItems.join(', ');
                return Text(
                  displayText,
                  style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                );
              },
              decoratorProps: DropDownDecoratorProps(
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.textGreyColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                  ),
                  enabledBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ),
        GetBuilder<LeaveController>(
          id: '${id}Error',
          builder: (ctrl) {
            String errorText = '';
            if (id == 'visitorType') {
              errorText = ctrl.visitorTypeError;
            } else if (id == 'manager') {
              errorText = ctrl.managerError;
            }

            return errorText.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(errorText,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.redColorDark,
                        )),
                  )
                : const SizedBox.shrink();
          },
        ),
      ],
    );
  }
}
