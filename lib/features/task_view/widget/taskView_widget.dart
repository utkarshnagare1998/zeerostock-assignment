import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../bottom_nav_bar/bottom_nav_bar.dart';
import '../../leave/controller/leave_controller.dart';
import '../../leave/widget/custom_dropdown_widget.dart';

class TaskviewWidget extends StatelessWidget {
  const TaskviewWidget({super.key});

  @override
  Widget build(BuildContext context) {
     final LeaveController leaveController = Get.put(LeaveController());
    return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        PrimaryElevatedButton(
                          label: "Blocked",
                          fontSize: 15,
                          buttonColor: AppColors.orangeColor,
                          textColor: AppColors.white,
                          borderRadius: 10,
                          showIcon: true,
                          onPressed: () {},
                          padding: EdgeInsets.symmetric(
                              vertical: -5, horizontal: 20),
                        ),
                      ],
                    ),
                    10.height,
                    Row(
                      children: [
                        SvgPicture.asset(
                          AppImages.coreArrowRight,
                          color: AppColors.white,
                        ),
                        5.width,
                        Text(
                          "TASK DETAILS",
                          style: AppTextStyle.regularTextStyle
                              .copyWith(fontSize: 13, color: AppColors.white),
                        ),
                      ],
                    ),
                    10.height,
                    Divider(color: AppColors.textGreyColor),
                    10.height,
                    Text(
                      "Get Building Permissions",
                      style: AppTextStyle.mediumHeader
                          .copyWith(color: AppColors.white, fontSize: 13),
                    ),
                    10.height,
                    Text(
                      "We need to get building permission in the next two days urgently for planning our next leave. There are many things we need.",
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: AppColors.textGreyColor,
                        fontSize: 12,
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
                              "Date Created",
                              style: AppTextStyle.smallNormalText.copyWith(
                                  color: AppColors.textGreyColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w300),
                            ),
                            Text(
                              "03 March, 2025",
                              style: AppTextStyle.mediumHeader.copyWith(
                                  color: AppColors.white, fontSize: 13),
                            ),
                          ],
                        ),
                        50.width,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Due On",
                              style: AppTextStyle.smallNormalText.copyWith(
                                  color: AppColors.textGreyColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w300),
                            ),
                            Text(
                              "03 March, 2025",
                              style: AppTextStyle.mediumHeader.copyWith(
                                  color: AppColors.white, fontSize: 13),
                            ),
                          ],
                        ),
                      ],
                    ),
                    20.height,
                    Text(
                      "Update Status",
                      style: AppTextStyle.mediumHeader.copyWith(
                          color: AppColors.textGreyColor, fontSize: 10),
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
                            items: ["Sick Leave", "Casual Leave", "Paid Leave"],
                            controller: leaveController,
                            onChanged: (newValue) {
                              leaveController.selectedLeaveType = newValue!;
                              leaveController.update();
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
                          iconPath: AppImages.coreArrowRight,
                          showIcon: true,
                          buttonColor: AppColors.cardBackgroundColor,
                        )
                      ],
                    ),
                    10.height,
                    Row(
                      children: [
                        Text(
                      "Get Started With...",
                      style: AppTextStyle.mediumHeader.copyWith(
                          color: AppColors.textGreyColor, fontSize: 10),
                    ),
                      ],
                    ),
                    
                  ],
                );
  }
}