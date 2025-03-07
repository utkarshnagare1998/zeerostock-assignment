import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../controller/leave_controller.dart';

class CustomTextField extends StatelessWidget {
  final String id;
  final String hint;
  final Function(String) onChanged;
  final LeaveController controller;
  
  const CustomTextField({super.key, 
    required this.id,
    required this.hint,
    required this.onChanged,
    required this.controller,
  });
  
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.grey.shade600)),
          ),
          child: TextField(
            onChanged: onChanged,
            style:AppTextStyle.hintStyle.copyWith(color: AppColors.white),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTextStyle.hintStyle.copyWith(color: AppColors.textGreyColor),
              border: InputBorder.none,
            ),
          ),
        ),
        GetBuilder<LeaveController>(
          id: '${id}Error',
          builder: (_) => controller.reasonError.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(top: 8.0, left: 0),
                  child: Text(
                    controller.reasonError,
                    style:AppTextStyle.hintStyle.copyWith(color: AppColors.redColor)
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

