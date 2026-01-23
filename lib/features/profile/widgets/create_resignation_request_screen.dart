import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/profile/controller/resignation_controller.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:office_book_app/utils/widgets/buttons/primary_outlined_button.dart';
import 'package:office_book_app/utils/widgets/custom_calendar_widget.dart';
import 'package:office_book_app/utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import 'package:office_book_app/utils/widgets/title_dropdown_widget/title_dropdown_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/mic/calenadar_helper.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../model/resignation_configuration_model.dart';

class CreateResignationRequestScreen extends StatelessWidget {
  const CreateResignationRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ResignationController controller = Get.put(ResignationController());

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      controller.resetForm();
      await controller.getResignationConfiguration();
      controller.update(['resignation_form']);
    });

    return Scaffold(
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
                child: GetBuilder<ResignationController>(
                  id: 'resignation_form',
                  builder: (_) {
                    return Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          15.height,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Resign from job',
                                style: AppTextStyle.largeHeader.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              InkWell(
                                onTap: () => LocalStorageKeyStrings.appNavKey.currentContext!.pop(),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close, size: 20, color: Colors.black),
                                ),
                              ),
                            ],
                          ),
                          10.height,
                          const Divider(color: Colors.grey),
                          10.height,

                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLabel('Did you have discussion with manager on your decision to exit?', isMandatory: true),
                                  10.height,
                                  Row(
                                    children: [
                                      _buildRadioButton(controller, 'Yes', 'yes'),
                                      20.width,
                                      _buildRadioButton(controller, 'No', 'no'),
                                    ],
                                  ),

                                  20.height,

                                  TitleDropdownWidget(
                                    title:
                                        'Please select a reason for your resignation',
                                    textStyle:
                                        const TextStyle(color: AppColors.white),
                                    isTitleRequired: true,
                                    items: controller.reasons,
                                    selectedValue: controller.selectedReason,
                                    onChanged: (String? newValue) {
                                      if (newValue != null) controller.setReason(newValue);
                                    },
                                    hintText: 'Select reason',
                                    hintTextColor: Colors.grey,
                                    isDropdownOnly: true,
                                  ),

                                  20.height,

                                  _buildLabel('Additional comment (Optional)'),
                                  10.height,
                                  CustomTextField(
                                    hintText: 'Type here',
                                    controller: controller.commentController,
                                    maxLines: 4,
                                    border: true,
                                  ),

                                  20.height,
                                  GestureDetector(
                                    onTap: () async {
                                      final DateTime today = DateTime.now();

                                      final DateTime? pickedDate =
                                          await CalendarHelper
                                              .showCustomCalendar(
                                        context: context,
                                        initialDate: controller.resignationDate,
                                        firstDate: today,
                                        lastDate: today
                                            .add(const Duration(days: 365)),
                                        title: 'Select Resignation Date',
                                      );

                                      if (pickedDate != null) {
                                        controller
                                            .setResignationDate(pickedDate);
                                      }
                                    },
                                    child: AbsorbPointer(
                                      child: CustomTextField(
                                        border: true,
                                        controller: TextEditingController(
                                          text: controller.formatDate(
                                              controller.resignationDate),
                                        ),
                                        hintText: 'Select resignation date',
                                        readOnly: true,
                                        suffixIcon: const Icon(
                                          Icons.calendar_today,
                                          color: AppColors.greyTextColor,
                                        ),
                                      ),
                                    ),
                                  ),

                                  20.height,
                                  
                                  GestureDetector(
                                    onTap: () async {
                                      final DateTime today = DateTime.now();

                                      final DateTime? pickedDate =
                                          await CalendarHelper
                                              .showCustomCalendar(
                                        context: context,
                                        initialDate: controller.resignationDate,
                                        firstDate: today,
                                        lastDate: today
                                            .add(const Duration(days: 365)),
                                        title: 'Select Resignation Date',
                                      );

                                      if (pickedDate != null) {
                                        controller
                                            .setResignationDate(pickedDate);
                                      }
                                    },
                                    child: AbsorbPointer(
                                      child: CustomTextField(
                                        border: true,
                                        controller: TextEditingController(
                                          text: controller.formatDate(
                                              controller.lastWorkingDate),
                                        ),
                                        hintText: 'Select last working date',
                                        readOnly: true,
                                        suffixIcon: const Icon(
                                          Icons.calendar_today,
                                          color: AppColors.greyTextColor,
                                        ),
                                      ),
                                    ),
                                  ),

                                  20.height,

                                  _buildLabel('Notice period (days)'),
                                  6.height,
                                  Text(
                                    controller.noticePeriodDays > 0
                                        ? "${controller.noticePeriodDays.toString()} days"
                                        : '0 days',
                                    style:
                                        AppTextStyle.mediumNormalText.copyWith(
                                      color: Colors.grey,
                                      fontSize: 14,
                                    ),
                                  ),

                                  30.height,

                                  Row(
                                    children: [
                                      Expanded(
                                        child: PrimaryElevatedButton(
                                          label: 'Submit',
                                          onPressed:
                                              controller.submitResignation,
                                          buttonColor: Colors.green,
                                        ),
                                      ),
                                      12.width,
                                      Expanded(
                                        child: PrimaryOutlinedButton(
                                          label: 'Cancel',
                                          onPressed: () => Get.back(),
                                          borderColor: Colors.grey,
                                          textColor: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  20.height,
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 20.0, bottom: 20),
                child: FooterWidget(
                  getStart: false,
                  isLast: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text, {bool isMandatory = false}) {
    return RichText(
      text: TextSpan(
        text: text,
        style: AppTextStyle.mediumNormalText.copyWith(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        children: isMandatory
            ? [
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: Colors.red),
                ),
              ]
            : [],
      ),
    );
  }

  Widget _buildRadioButton(ResignationController controller, String label, String value) {
    bool isSelected = controller.discussionStatus == value;
    return GestureDetector(
      onTap: () => controller.setDiscussionStatus(value),
      child: Row(
        children: [
          Container(
            height: 20,
            width: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppColors.parentBgColor : Colors.grey,
                width: 2,
              ),
            ),
            padding: const EdgeInsets.all(2),
            child: isSelected
                ? Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.parentBgColor,
                    ),
                  )
                : null,
          ),
          8.width,
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }
}