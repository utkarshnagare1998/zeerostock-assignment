import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/dashboard/controller/calendar_controller.dart';
import 'package:office_book_app/features/task/controller/task_create_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/constants/app_strings.dart';
import 'package:office_book_app/utils/constants/validations.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:office_book_app/utils/widgets/buttons/primary_outlined_button.dart';
import 'package:office_book_app/utils/widgets/dropdown/title_dropdown_widget.dart';
import 'package:office_book_app/utils/widgets/hc_normal_appbar_widget.dart';
import 'package:office_book_app/utils/widgets/text_form_fields/title_text_form_field.dart';

class TaskCreateScreen extends StatelessWidget {
  const TaskCreateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TaskCreateController taskCreateController =
        Get.find<TaskCreateController>();
    final CalendarController calendarController =
        Get.find<CalendarController>();
    final Validations validations = Validations();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Column(
        children: [
          Stack(
            children: [
              const BackgroundImageWidget(
                mobileHeightFactor: 0.30,
                webHeight: 0.2,
                imagePath: AppImages.dashboardScreenBgImage,
              ),
              Positioned(
                top: MediaQuery.of(context).size.height * 0.05,
                left: 20,
                right: 0,
                child: Column(
                  children: [
                    HcNormalAppbarWidget(title: AppStrings.visitorEntryTitle),
                    Center(
                      child: Text(
                        "Create Task",
                        style: AppTextStyle.largeHeader.copyWith(
                          color: AppColors.white,
                          fontSize: 25,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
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
                            selectedValue: taskCreateController.taskTypeValue,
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
                        controller: taskCreateController.taskTitleController,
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
                        controller: taskCreateController.taskDetailsController,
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
                            selectedValue: taskCreateController.emailNameValues,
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
                            selectedValue: taskCreateController.statusValues,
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
                            selectedValue: taskCreateController.projectValues,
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
                            items: taskCreateController.milestoneSprintOptions,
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
                              taskCreateController.selectTags(value.toString());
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
                              taskCreateController.selectName(value.toString());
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
          ),
          20.height,
          Row(
            children: [
              Expanded(child: _buildActionButtons(taskCreateController)),
            ],
          ),
          20.height,
        ],
      ),
    );
  }
}

Widget _buildActionButtons(TaskCreateController taskCreateController) {
  return Row(
    children: [
      PrimaryElevatedButton(
        label: AppStrings.createText,
        buttonColor: AppColors.bottomBarBackColor,
        textColor: AppColors.greyTextColor,
        borderRadius: 5,
        onPressed: () => taskCreateController.printFormValues(),
        showIcon: true,
        iconPath: AppImages.calendarIcon,
      ),
      10.width,
      const PrimaryOutlinedButton(
        label: AppStrings.cancleText,
        borderRadius: 5,
        buttonColor: AppColors.bottomBarBackColor,
        textColor: AppColors.textGreyColor,
        borderColor: AppColors.textGreyColor,
      ),
    ],
  );
}
