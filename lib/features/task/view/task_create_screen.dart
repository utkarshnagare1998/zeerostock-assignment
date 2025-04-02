import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/task/widget/task_custom_dropdown_widget.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/buttons/primary_outlined_button.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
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
              HcNormalAppbarWidget(title: 'Task Create'),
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
                        // Task type dropdown
                        GetBuilder<TaskCreateController>(
                          id: taskCreateController.taskTypeKey,
                          builder: (controller) {
                            return TaskCustomDropdownWidget(
                              id: taskCreateController.taskTypeKey,
                              hint: AppStrings.taskTypeText,
                              items: taskCreateController.taskTypeOptions,
                              controller: taskCreateController,
                              onChanged: (value) {
                                if (value != null) {
                                  taskCreateController.selectTaskType(value);
                                }
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select an option';
                                }
                                return null;
                              },
                            );
                          },
                        ),
                        10.height,

                        // Task title field
                        CustomTextField(
                          hintText: AppStrings.titleText,
                          controller: taskCreateController.taskTitleController,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'This field is required';
                            }
                            return null;
                          },
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                        ),
                        10.height,

                        // Task details field
                        CustomTextField(
                          hintText: AppStrings.taskDetailsText,
                          controller:
                              taskCreateController.taskDetailsController,
                          maxLines: 5,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'This field is required';
                            }
                            return null;
                          },
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                        ),
                        20.height,

                        Text(
                          AppStrings.assignedToText,
                          style: AppTextStyle.largeNormalText.copyWith(
                              color: AppColors.greyTextColor, fontSize: 19),
                        ),

                        // Assigned to dropdown
                        GetBuilder<TaskCreateController>(
                          id: taskCreateController.emailKey,
                          builder: (controller) {
                            return TaskCustomDropdownWidget(
                              id: taskCreateController.emailKey,
                              hint: AppStrings.parsonNameEmail,
                              items: taskCreateController.emailNameOptions,
                              controller: taskCreateController,
                              onChanged: (value) {
                                if (value != null) {
                                  taskCreateController.selectEmailName(value);
                                }
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select an option';
                                }
                                return null;
                              },
                            );
                          },
                        ),
                        10.height,

                        // Due date field
                        GetBuilder<CalendarController>(
                          id: calendarController.calendarWidgetKey,
                          builder: (controller) {
                            return CustomTextField(
                              suffixIconPath: AppImages.calendarIcon,
                              readOnly: true,
                              hintText: AppStrings.dueDate,
                              controller: controller.dateController,
                              ontap: () async {
                                DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2100),
                                  builder: (context, child) {
                                    return Theme(
                                        data: ThemeData(
                                          primaryColor: Colors
                                              .green, // App bar & highlights
                                          hintColor: Colors
                                              .green, // Unselected date color
                                          colorScheme: ColorScheme.light(
                                            primary: Colors
                                                .green, // Selected date color
                                            onPrimary: Colors
                                                .white, // Text color on selected date
                                            onSurface: Colors
                                                .black, // Default text color
                                          ),
                                          textButtonTheme: TextButtonThemeData(
                                            style: TextButton.styleFrom(
                                              foregroundColor: Colors
                                                  .green, // Button text color
                                            ),
                                          ),
                                        ),
                                        child: child!);
                                  },
                                );
                                if (pickedDate != null) {
                                  controller.selectDate(pickedDate);
                                }
                              },
                              suffixIconHeight: 20,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'This field is required';
                                }
                                return null;
                              },
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                            );
                          },
                        ),
                        10.height,

                        // Status dropdown
                        GetBuilder<TaskCreateController>(
                          id: taskCreateController.statusKey,
                          builder: (controller) {
                            return TaskCustomDropdownWidget(
                              id: taskCreateController.statusKey,
                              hint: AppStrings.statusText,
                              items: taskCreateController.statusOptions,
                              controller: taskCreateController,
                              onChanged: (value) {
                                if (value != null) {
                                  taskCreateController.selectStatus(value);
                                }
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select an option';
                                }
                                return null;
                              },
                            );
                          },
                        ),
                        10.height,

                        // Project dropdown
                        GetBuilder<TaskCreateController>(
                          id: taskCreateController.projectStateKey,
                          builder: (controller) {
                            return TaskCustomDropdownWidget(
                              id: taskCreateController.projectStateKey,
                              hint: AppStrings.projectText,
                              items: taskCreateController.projectOptions,
                              controller: taskCreateController,
                              onChanged: (value) {
                                if (value != null) {
                                  taskCreateController.selectProject(value);
                                }
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select an option';
                                }
                                return null;
                              },
                            );
                          },
                        ),
                        10.height,

                        // Milestone/Sprint dropdown
                        GetBuilder<TaskCreateController>(
                          id: taskCreateController.milestoneSprintKey,
                          builder: (controller) {
                            return TaskCustomDropdownWidget(
                              id: taskCreateController.milestoneSprintKey,
                              hint: AppStrings.milestoneSprintText,
                              items:
                                  taskCreateController.milestoneSprintOptions,
                              controller: taskCreateController,
                              onChanged: (value) {
                                if (value != null) {
                                  taskCreateController
                                      .selectMilestoneSprint(value);
                                }
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select an option';
                                }
                                return null;
                              },
                            );
                          },
                        ),
                        10.height,

                        // Parent task dropdown
                        GetBuilder<TaskCreateController>(
                          id: taskCreateController.parentTaskKey,
                          builder: (controller) {
                            return TaskCustomDropdownWidget(
                              id: taskCreateController.parentTaskKey,
                              hint: AppStrings.parentTask,
                              items: taskCreateController.parentTaskOptions,
                              controller: taskCreateController,
                              onChanged: (value) {
                                if (value != null) {
                                  taskCreateController.selectParetTask(value);
                                }
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select an option';
                                }
                                return null;
                              },
                            );
                          },
                        ),
                        10.height,

                        // Tags dropdown
                        GetBuilder<TaskCreateController>(
                          id: taskCreateController.tagsStateKey,
                          builder: (controller) {
                            return TaskCustomDropdownWidget(
                              id: taskCreateController.tagsStateKey,
                              hint: AppStrings.tagsText,
                              items: taskCreateController.tagsOptions,
                              controller: taskCreateController,
                              onChanged: (value) {
                                if (value != null) {
                                  taskCreateController.selectTags(value);
                                }
                              },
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

                        // Observer dropdown
                        GetBuilder<TaskCreateController>(
                          id: taskCreateController.nameKey,
                          builder: (controller) {
                            return TaskCustomDropdownWidget(
                              id: taskCreateController.nameKey,
                              hint: AppStrings.parsonNameEmail,
                              items: taskCreateController.nameOptions,
                              controller: taskCreateController,
                              onChanged: (value) {
                                if (value != null) {
                                  taskCreateController.selectName(value);
                                }
                              },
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
