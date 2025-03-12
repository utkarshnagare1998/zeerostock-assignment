import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/task/controller/task_controller.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/constants/app_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import 'custom_dropdown_widget.dart';

class ViewTaskWidget extends StatelessWidget {
  const ViewTaskWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final TaskController taskController = Get.find<TaskController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            InkWell(
              onTap: () {
                taskController.toggleTaskUpdateView();
              },
              child: SvgPicture.asset(
                AppImages.coreArrowLeft,
                // ignore: deprecated_member_use
                color: AppColors.white,
              ),
            ),
            5.width,
            Text(
              AppStrings.taskdetailsText,
              style: AppTextStyle.regularTextStyle.copyWith(
                  fontSize: 15,
                  color: AppColors.white,
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
        10.height,
        // ignore: prefer_const_constructors
        Divider(color: AppColors.textGreyColor),
        10.height,
        Text(
          AppStrings.getText,
          style: AppTextStyle.mediumHeader.copyWith(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold),
        ),
        10.height,
        Text(
          AppStrings.descText,
          style: AppTextStyle.smallNormalText.copyWith(
            color: AppColors.textGreyColor,
            fontSize: 15,
            fontWeight: FontWeight.w300,
          ),
        ),
        20.height,
        Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.datecardText,
                  style: AppTextStyle.smallNormalText.copyWith(
                      color: AppColors.textGreyColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w400),
                ),
                Text(
                  AppStrings.dateText,
                  style: AppTextStyle.mediumHeader.copyWith(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
            50.width,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.dueonText,
                  style: AppTextStyle.smallNormalText.copyWith(
                      color: AppColors.textGreyColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w300),
                ),
                Text(
                  AppStrings.dateText,
                  style: AppTextStyle.mediumHeader.copyWith(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
        20.height,
        Text(
          AppStrings.updatestatusText,
          style: AppTextStyle.mediumHeader.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 15,
              fontWeight: FontWeight.bold),
        ),
        10.height,
        TextFormField(
          maxLines: 5,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.cardBackgroundColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        20.height,
        Row(
          children: [
            Expanded(
              child: CustomDropdown(
                id: "leaveType",
                hint: "Select Leave Type",
                items: const ["Sick Leave", "Casual Leave", "Paid Leave"],
                controller: taskController,
                onChanged: (newValue) {
                  taskController.updateSelectedLeaveType(newValue);
                },
              ),
            ),
          ],
        ),
        10.height,
        Row(
          children: [
            PrimaryElevatedButton(
              label: "Update",
              onPressed: () {},
              iconPath: AppImages.coreArrowRight,
              showIcon: true,
              buttonColor: AppColors.bottomBarBackColor,
            )
          ],
        ),
      ],
    );
  }
}
