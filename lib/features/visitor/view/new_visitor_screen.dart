import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/app_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:office_book_app/utils/widgets/dropdown/title_dropdown_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../login/widget/custom_textfiled_widget.dart';
import '../controller/new_visitor_controller.dart';

class NewVisitorScreen extends StatelessWidget {
  NewVisitorScreen({super.key});

  final NewVisitorController controller = Get.put(NewVisitorController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          const BackgroundImageWidget(
            mobileHeightFactor: 0.30,
            webHeight: 0.2,
            imagePath: AppImages.dashboardScreenBgImage,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                HcNormalAppbarWidget(title: "Visitor's Entry Screen"),
                20.height,
                InkWell(
                  onTap: controller.pickImage,
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.camera_alt, color: Colors.white, size: 32),
                      SizedBox(height: 8),
                      Text(
                        'Click Picture',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                10.height,
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Form(
                        key: controller.formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.arrow_back,
                                    color: Colors.white),
                                const SizedBox(width: 20),
                                Text(
                                  'NEW VISITOR',
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(
                              color: AppColors.divideColor,
                            ),
                            20.height,
                            _buildNameField(),
                            10.height,
                            _buildDesignationField(),
                            10.height,
                            _buildReasonField(),
                            15.height,
                            _buildWhomToMeetDropdown(),
                            10.height,
                            _buildPhoneField(),
                            10.height,
                            _buildEmailField(),
                            10.height,
                            _buildApprovalStatus(),
                            10.height,
                            _buildActionButtons(),
                            10.height,
                            const Center(
                              child: Text(
                                'All rights reserved @ baap company',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNameField() {
    return CustomTextField(
      hintText: AppStrings.nameText,
      controller: controller.nameController,
      validator: controller.validateName,
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }

  Widget _buildDesignationField() {
    return CustomTextField(
      hintText: 'Type Designation',
      controller: controller.designationController,
      validator: controller.validateDesignation,
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }

  Widget _buildReasonField() {
    return CustomTextField(
      hintText: 'Reason for Visit',
      controller: controller.reasonController,
      validator: controller.validateReason,
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }

  Widget _buildWhomToMeetDropdown() {
    return GetBuilder<NewVisitorController>(
      id: controller.whomToMeetKey,
      builder: (controller) {
        return TitleDropdownWidget(
          hintTextColor: AppColors.textGreyColor,
          items: controller.peopleToMeet,
          selectedValue: controller.selectedPerson,
          hintText: AppStrings.punchOutText,
          paddingRight: 0,
          paddingLeft: 0,
          backgroundColor: Colors.transparent,
          borderColor: Colors.transparent,
          iconsData: const Icon(Icons.arrow_drop_down),
          onChanged: (value) {
            controller.setPerson(value.toString());
          },
        );
      },
    );
  }

  Widget _buildPhoneField() {
    return CustomTextField(
      hintText: 'Phone Number',
      controller: controller.phoneController,
      keyboardType: TextInputType.phone,
      validator: controller.validatePhone,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(10),
      ],
    );
  }

  Widget _buildEmailField() {
    return CustomTextField(
      hintText: 'Email',
      controller: controller.emailController,
      keyboardType: TextInputType.emailAddress,
      validator: controller.validateEmail,
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }

  Widget _buildApprovalStatus() {
    return GetBuilder<NewVisitorController>(
      id: 'approval_status',
      builder: (controller) {
        return Column(
          children: [
            if (controller.isWaiting)
              Row(
                children: [
                  const Icon(
                    Icons.watch_later_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                  10.width,
                  const Text(
                    'Waiting for Approval',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
            Row(
              children: [
                Icon(
                  size: 18,
                  controller.isApproved ? Icons.check_circle : Icons.warning,
                  color: controller.isApproved
                      ? AppColors.greenColor
                      : AppColors.redColor,
                ),
                10.width,
                Text(
                  controller.isApproved ? "Request Approved" : "Request Denied",
                  style: AppTextStyle.largeHeader.copyWith(
                    color: controller.isApproved
                        ? AppColors.greenColor
                        : AppColors.redColor,
                  ),
                )
              ],
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        PrimaryElevatedButton(
          label:
              controller.isDenied ? "Request Approval" : "Get Pass And Allow",
          textColor: AppColors.white,
          buttonColor: controller.isDenied ? null : AppColors.parentBgColor,
          showIcon: true,
          onPressed: controller.isDenied
              ? controller.requestApproval
              : controller.generateGatePass,
          iconPath: AppImages.coreArrowRight,
        ),
      ],
    );
  }
}
