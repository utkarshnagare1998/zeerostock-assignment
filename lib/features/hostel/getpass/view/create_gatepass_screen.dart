import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import 'package:office_book_app/utils/widgets/buttons/primary_outlined_button.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../../utils/mic/calenadar_helper.dart';
import '../../../../utils/themes/app_text_style.dart';
import '../../../../utils/widgets/backgourn_image_widget.dart';
import '../../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../../utils/widgets/custom_drawer_widget.dart';
import '../../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../controller/getpass_controller.dart';
import 'package:go_router/go_router.dart';

class CreateGatepassScreen extends StatelessWidget {
  const CreateGatepassScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final GatepassController controller = Get.find<GatepassController>();

    return Scaffold(
      key: scaffoldKey,
      drawer: const CustomDrawer(),
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          Column(
            children: [
              const BackgroundImageWidget(
                mobileHeightFactor: 0.25,
                webHeight: 0.2,
                imagePath: AppImages.dashboardScreenBgImage,
              ),
              Expanded(
                child: Form(
                  key: formKey,
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: GetBuilder<GatepassController>(
                            id: controller.createFormKey,
                            builder: (_) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Create New Gatepass',
                                    style:
                                        AppTextStyle.smallNormalText.copyWith(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.white,
                                    ),
                                  ),
                                  20.height,

                                  // Reason Field
                                  Text(
                                    'Reason *',
                                    style:
                                        AppTextStyle.smallNormalText.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.white,
                                    ),
                                  ),
                                  8.height,
                                  CustomTextField(
                                    controller: controller.reasonController,
                                    hintText: 'Enter reason for gatepass',
                                    maxLines: 3,
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Please enter reason';
                                      }
                                      if (value.trim().length < 3) {
                                        return 'Reason must be at least 3 characters';
                                      }
                                      return null;
                                    },
                                  ),
                                  20.height,

                                  // Start Date Field
                                  Text(
                                    'Start Date *',
                                    style:
                                        AppTextStyle.smallNormalText.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.white,
                                    ),
                                  ),
                                  8.height,
                                  GestureDetector(
                                    onTap: () async {
                                      final DateTime? pickedDate =
                                          await CalendarHelper
                                              .showCustomCalendar(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime.now(),
                                        lastDate: DateTime.now()
                                            .add(const Duration(days: 365)),
                                        title: 'Select Start Date',
                                      );
                                      if (pickedDate != null) {
                                        controller.setStartDate(pickedDate);
                                      }
                                    },
                                    child: AbsorbPointer(
                                      child: CustomTextField(
                                        controller:
                                            controller.startDateController,
                                        hintText: 'Select start date',
                                        readOnly: true,
                                        suffixIcon: const Icon(
                                          Icons.calendar_today,
                                          color: AppColors.parentBgColor,
                                        ),
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return 'Please select start date';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ),
                                  20.height,
                                  // Return Date Field
                                  Text(
                                    'Return Date *',
                                    style:
                                        AppTextStyle.smallNormalText.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.white,
                                    ),
                                  ),
                                  8.height,
                                  GestureDetector(
                                    onTap: () async {
                                      if (controller.selectedStartDate ==
                                          null) {
                                        ToastServices.error(
                                          'Error',
                                          'Please select start date first',
                                        );
                                        return;
                                      }

                                      DateTime firstDate =
                                          controller.selectedStartDate!;

                                      final DateTime? pickedDate =
                                          await CalendarHelper
                                              .showCustomCalendar(
                                        context: context,
                                        initialDate: firstDate,
                                        firstDate: firstDate,
                                        lastDate: DateTime.now()
                                            .add(const Duration(days: 365)),
                                        title: 'Select Return Date',
                                      );
                                      if (pickedDate != null) {
                                        controller.setReturnDate(pickedDate);
                                      }
                                    },
                                    child: AbsorbPointer(
                                      child: CustomTextField(
                                        controller:
                                            controller.returnDateController,
                                        hintText: 'Select return date',
                                        readOnly: true,
                                        suffixIcon: const Icon(
                                          Icons.calendar_today,
                                          color: AppColors.parentBgColor,
                                        ),
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return 'Please select return date';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ),
                                  40.height,
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: GetBuilder<GatepassController>(
                                id: controller.applyButtonKey,
                                builder: (_) {
                                  return PrimaryElevatedButton(
                                    label: controller.isCreating
                                        ? 'Applying...'
                                        : 'Apply',
                                    onPressed: controller.isCreating
                                        ? null
                                        : () {
                                            if (formKey.currentState
                                                    ?.validate() ??
                                                false) {
                                              // Additional validation for dates
                                              if (controller
                                                      .selectedStartDate ==
                                                  null) {
                                                ToastServices.error(
                                                  'Error',
                                                  'Please select start date',
                                                );
                                                return;
                                              }

                                              if (controller
                                                      .selectedReturnDate ==
                                                  null) {
                                                ToastServices.error(
                                                  'Error',
                                                  'Please select return date',
                                                );
                                                return;
                                              }

                                              if (controller.selectedReturnDate!
                                                  .isBefore(controller
                                                      .selectedStartDate!)) {
                                                ToastServices.error(
                                                  'Error',
                                                  'Return date cannot be before start date',
                                                );
                                                return;
                                              }
                                              controller
                                                  .createGatepass(context);
                                            }
                                          },
                                    buttonColor: AppColors.parentBgColor,
                                    borderRadius: 10,
                                    height: 50,
                                  );
                                },
                              ),
                            ),
                            16.height,
                            SizedBox(
                              width: double.infinity,
                              child: PrimaryOutlinedButton(
                                onPressed: () {
                                  LocalStorageKeyStrings
                                      .appNavKey.currentContext
                                      ?.pop();
                                },
                                borderColor: AppColors.parentBgColor,
                                textColor: AppColors.parentBgColor,
                                label: 'Cancel',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: HcNormalAppbarWidget(
              title: 'Create Gatepass',
            ),
          ),
        ],
      ),
    );
  }
}
