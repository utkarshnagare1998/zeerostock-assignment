

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/buttons/primary_outlined_button.dart';
import '../../../utils/widgets/dropdown/title_dropdown_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../../utils/widgets/text_form_fields/title_text_form_field.dart';
import '../../dashboard/controller/calendar_controller.dart';
import '../controller/task_create_controller.dart';

class TaskCreateScreen extends StatelessWidget {
  const TaskCreateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TaskCreateController taskCreateController =
        Get.find<TaskCreateController>();
    final CalendarController calendarController =
        Get.find<CalendarController>();
    // final Validations validations = Validations();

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
          Padding(
            padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              HcNormalAppbarWidget(title: 'Regularization'),
              20.height,
              Text(
                "Create Task",
                style: AppTextStyle.mediumHeader.copyWith(
                  fontSize: 22,
                  color: AppColors.white,
                ),
              ),
              20.height,
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Form(
                    key: taskCreateController.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GetBuilder<TaskCreateController>(
                          id: taskCreateController.taskTypeKey,
                          builder: (controller) {
                            return TitleDropdownWidget(
                              items: taskCreateController.taskTypeOptions,
                              selectedValue:
                                  taskCreateController.taskTypeValue,
                              hintText: AppStrings.taskTypeText,
                              hintTextColor: AppColors.greyTextColor,
                              backgroundColor: AppColors.transparent,
                              borderColor: AppColors.greyTextColor,
                              onChanged: (value) {
                                taskCreateController
                                    .selectTaskType(value.toString());
                              },
                              dropdownBackgroundColor:
                                  AppColors.buttonBackgroundColor,
                              itemTextColor: AppColors.greyTextColor,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select an option';
                                }
                                return null;
                              },
                            );
                          },
                        ),
                        TitleTextFormField(
                          controller:
                              taskCreateController.taskTitleController,
                          hintText: AppStrings.titleText,
                          hintTextColor: AppColors.greyTextColor,
                          borderColor: AppColors.greyTextColor,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'This field is required';
                            }
                            return null;
                          },
                        ),
                        TitleTextFormField(
                          maxLines: 5,
                          controller:
                              taskCreateController.taskDetailsController,
                          hintText: AppStrings.taskDetailsText,
                          hintTextColor: AppColors.greyTextColor,
                          borderColor: AppColors.greyTextColor,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'This field is required';
                            }
                            return null;
                          },
                        ),
                        20.height,
                        Text(
                          AppStrings.assignedToText,
                          style: AppTextStyle.largeNormalText.copyWith(
                              color: AppColors.greyTextColor, fontSize: 19),
                        ),
                  
                        // search functionality
                        GetBuilder<TaskCreateController>(
                          id: taskCreateController.emailKey,
                          builder: (controller) {
                            return TitleDropdownWidget(
                              // items: controller.managerNames,
                              selectedValue:
                                  taskCreateController.emailNameValues,
                              //onChanged: controller.selectManager,
                  
                              items: taskCreateController.emailNameOptions,
                              onChanged: (value) {
                                taskCreateController
                                    .selectEmailName(value.toString());
                              },
                              hintText: AppStrings.parsonNameEmail,
                              borderColor: AppColors.greyTextColor,
                              hintTextColor: AppColors.greyTextColor,
                              backgroundColor: AppColors.transparent,
                              dropdownBackgroundColor:
                                  AppColors.buttonBackgroundColor,
                              itemTextColor: AppColors.greyTextColor,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select an option';
                                }
                                return null;
                              },
                            );
                          },
                        ),
                        GetBuilder<CalendarController>(
                          id: calendarController.calendarWidgetKey,
                          builder: (controller) {
                            return TitleTextFormField(
                              showCalenderIcon: true,
                              hintText: AppStrings.dueDate,
                              borderColor: AppColors.greyTextColor,
                              hintTextColor: AppColors.greyTextColor,
                              controller: controller.dateController,
                              suffixIcon: SvgPicture.asset(
                                AppImages.calender,
                                color: AppColors.greyTextColor,
                              ),
                              onTap: () async {
                                DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2100),
                                );
                                if (pickedDate != null) {
                                  controller.selectDate(pickedDate);
                                }
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'This field is required';
                                }
                                return null;
                              },
                            );
                          },
                        ),
                        GetBuilder<TaskCreateController>(
                          id: taskCreateController.statusKey,
                          builder: (controller) {
                            return TitleDropdownWidget(
                              items: taskCreateController.statusOptions,
                              selectedValue:
                                  taskCreateController.statusValues,
                              hintText: AppStrings.statusText,
                              hintTextColor: AppColors.greyTextColor,
                              backgroundColor: AppColors.transparent,
                              borderColor: AppColors.greyTextColor,
                              onChanged: (value) {
                                taskCreateController
                                    .selectStatus(value.toString());
                              },
                              dropdownBackgroundColor:
                                  AppColors.buttonBackgroundColor,
                              itemTextColor: AppColors.greyTextColor,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select an option';
                                }
                                return null;
                              },
                            );
                          },
                        ),
                        GetBuilder<TaskCreateController>(
                          id: taskCreateController.projectStateKey,
                          builder: (controller) {
                            return TitleDropdownWidget(
                              items: taskCreateController.projectOptions,
                              selectedValue:
                                  taskCreateController.projectValues,
                              hintText: AppStrings.projectText,
                              hintTextColor: AppColors.greyTextColor,
                              backgroundColor: AppColors.transparent,
                              borderColor: AppColors.greyTextColor,
                              onChanged: (value) {
                                taskCreateController
                                    .selectProject(value.toString());
                              },
                              dropdownBackgroundColor:
                                  AppColors.buttonBackgroundColor,
                              itemTextColor: AppColors.greyTextColor,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select an option';
                                }
                                return null;
                              },
                            );
                          },
                        ),
                        GetBuilder<TaskCreateController>(
                          id: taskCreateController.milestoneSprintKey,
                          builder: (controller) {
                            return TitleDropdownWidget(
                              items:
                                  taskCreateController.milestoneSprintOptions,
                              selectedValue:
                                  taskCreateController.milestoneSprintValues,
                              hintText: AppStrings.milestoneSprintText,
                              hintTextColor: AppColors.greyTextColor,
                              backgroundColor: AppColors.transparent,
                              borderColor: AppColors.greyTextColor,
                              onChanged: (value) {
                                taskCreateController
                                    .selectMilestoneSprint(value.toString());
                              },
                              dropdownBackgroundColor:
                                  AppColors.buttonBackgroundColor,
                              itemTextColor: AppColors.greyTextColor,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select an option';
                                }
                                return null;
                              },
                            );
                          },
                        ),
                  
                        // search functionality
                        GetBuilder<TaskCreateController>(
                          id: taskCreateController.parentTaskKey,
                          builder: (controller) {
                            return TitleDropdownWidget(
                              //items: controller.managerNames,
                              selectedValue:
                                  taskCreateController.parentTaskValues,
                              //onChanged: controller.selectManager,
                  
                              items: taskCreateController.parentTaskOptions,
                              onChanged: (value) {
                                taskCreateController
                                    .selectParetTask(value.toString());
                              },
                              hintText: AppStrings.parentTask,
                              borderColor: AppColors.greyTextColor,
                              hintTextColor: AppColors.greyTextColor,
                              backgroundColor: AppColors.transparent,
                              dropdownBackgroundColor:
                                  AppColors.buttonBackgroundColor,
                              itemTextColor: AppColors.greyTextColor,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select an option';
                                }
                                return null;
                              },
                            );
                          },
                        ),
                        GetBuilder<TaskCreateController>(
                          id: taskCreateController.tagsStateKey,
                          builder: (controller) {
                            return TitleDropdownWidget(
                              items: taskCreateController.tagsOptions,
                              selectedValue: taskCreateController.tagsValues,
                              hintText: AppStrings.tagsText,
                              hintTextColor: AppColors.greyTextColor,
                              backgroundColor: AppColors.transparent,
                              borderColor: AppColors.greyTextColor,
                              onChanged: (value) {
                                taskCreateController
                                    .selectTags(value.toString());
                              },
                              dropdownBackgroundColor:
                                  AppColors.buttonBackgroundColor,
                              itemTextColor: AppColors.greyTextColor,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select an option';
                                }
                                return null;
                              },
                            );
                          },
                        ),
                        20.height,
                        Text(
                          AppStrings.observerText,
                          style: AppTextStyle.largeNormalText.copyWith(
                              color: AppColors.greyTextColor, fontSize: 19),
                        ),
                  
                        // search functionality
                        GetBuilder<TaskCreateController>(
                          id: taskCreateController.nameKey,
                          builder: (controller) {
                            return TitleDropdownWidget(
                              // items: controller.managerNames,         // search
                              selectedValue: taskCreateController.nameValues,
                              // onChanged: controller.selectManager,    // search
                  
                              items: taskCreateController.nameOptions,
                              onChanged: (value) {
                                taskCreateController
                                    .selectName(value.toString());
                              },
                              hintText: AppStrings.parsonNameEmail,
                              borderColor: AppColors.greyTextColor,
                              hintTextColor: AppColors.greyTextColor,
                              backgroundColor: AppColors.transparent,
                              dropdownBackgroundColor:
                                  AppColors.buttonBackgroundColor,
                              itemTextColor: AppColors.greyTextColor,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select an option';
                                }
                                return null;
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              20.height,
              _buildActionButtons(taskCreateController),
              20.height,
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(TaskCreateController taskCreateController) {
    return Row(
      children: [
        Expanded(
          child: const PrimaryOutlinedButton(
            label: AppStrings.cancleText,
            borderRadius: 5,
            buttonColor: AppColors.bottomBarBackColor,
            textColor: AppColors.textGreyColor,
            borderColor: AppColors.textGreyColor,
          ),
        ),
        20.width,
        Expanded(
          child: PrimaryElevatedButton(
            label: AppStrings.createText,
            buttonColor: AppColors.parentBgColor,
            textColor: AppColors.greyTextColor,
            borderRadius: 5,
            onPressed: () => taskCreateController.printFormValues(),
            showIcon: true,
            iconPath: AppImages.calendarIcon,
          ),
        ),
      ],
    );
  }
}
