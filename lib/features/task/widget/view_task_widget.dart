import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../bottom_nav_bar/bottom_nav_bar_static.dart';
import '../controller/task_controller.dart';
import 'custom_dropdown_widget.dart';

class ViewTaskWidget extends StatelessWidget {
  const ViewTaskWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final TaskController taskController = Get.find<TaskController>();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          const Column(
            children: [
              BackgroundImageWidget(
                mobileHeightFactor: 0.25,
                webHeight: 0.2,
                imagePath: AppImages.dashboardScreenBgImage,
              ),
            ],
          ),
          Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    20.height,
                    HcNormalAppbarWidget(title: "View Task"),
                    20.height,
                    Text(
                      AppStrings.taskdetailsText,
                      style: AppTextStyle.regularTextStyle.copyWith(
                          fontSize: 15,
                          color: AppColors.white,
                          fontWeight: FontWeight.bold),
                    ),
                    10.height,
                  ],
                ),
              ),
              40.height,
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                                      items: const [
                                        "Sick Leave",
                                        "Casual Leave",
                                        "Paid Leave"
                                      ],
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
                              30.height,
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Padding(
                      padding:  EdgeInsets.only(bottom:20.0,left:20),
                      child: BottomNavBarStatic(
                        titleText: "Leave Apply Screen ...",
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}