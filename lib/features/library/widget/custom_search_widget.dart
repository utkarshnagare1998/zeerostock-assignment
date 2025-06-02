import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/library_controller.dart';

class SearchBoxWidget extends StatelessWidget {
  const SearchBoxWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        border: Border.all(color: AppColors.bottomBarBackColor),
        borderRadius: BorderRadius.circular(15),
      ),
      child: GetBuilder<LibraryController>(
        builder: (controller) {
          return TextField(
            controller: controller.searchController,
            decoration: InputDecoration(
              hintText: controller.searchPlaceholder,
              hintStyle: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 14,
              ),
              prefixIcon: Icon( 
                Icons.search,
                color: AppColors.parentBgColor,
                size: 22,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  Icons.clear,
                  color: AppColors.parentBgColor,
                  size: 20,
                ),
                onPressed: () => controller.clearSearch(),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            cursorColor: AppColors.parentBgColor,
            onChanged: (value) {
            },
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              color: AppColors.white,
            ),
          );
        },
      ),
    );
  }
}
