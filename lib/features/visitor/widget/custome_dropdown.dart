import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/visitor/controller/new_visitor_controller.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import '../../../utils/constants/app_colors.dart';

class CustomDropdown extends StatelessWidget {
  final String id;
  final String hint;
  final List<String> items;
  final Function(String?) onChanged;
  final NewVisitorController controller;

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
        GetBuilder<NewVisitorController>(
          id: id,
          builder: (_) => DropdownSearch<String>(
            items: (filter, loadProps) => items,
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
                    color: AppColors.textGreyColor, fontSize: 12),
              );
            },
            decoratorProps: DropDownDecoratorProps(
              decoration: InputDecoration(
                hintStyle: AppTextStyle.hintStyle.copyWith(
                  color: AppColors.textGreyColor,
                  fontWeight: FontWeight.bold,
                ),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: AppColors.textGreyColor,
                  ),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: AppColors.textGreyColor,
                  ),
                ),
              ),
            ),
            suffixProps: const DropdownSuffixProps(
              dropdownButtonProps: DropdownButtonProps(
                  iconSize: 20, color: AppColors.textGreyColor),
            ),
            onChanged: (value) {
              onChanged(value);
            },
          ),
        ),
        GetBuilder<NewVisitorController>(
          id: '${id}Error',
          builder: (controller) {
            String errorText = id == 'visitorType'
                ? controller.visitorTypeError
                : controller.managerError;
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
