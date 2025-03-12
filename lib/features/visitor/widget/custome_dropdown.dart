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
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 1),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.lightGrey)),
          ),
          child: GetBuilder<NewVisitorController>(
            id: id,
            builder: (controller) => DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                hint: Text(hint, style: const TextStyle(color: AppColors.lightGrey)),
                value: id == 'visitorType'
                    ? controller.selectedVisitorType
                    : controller.selectedManager,
                icon: const Icon(Icons.keyboard_arrow_down,
                    color: AppColors.white),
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
