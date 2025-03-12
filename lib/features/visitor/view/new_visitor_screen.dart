import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/visitor/widget/custome_dropdown.dart';
import 'package:office_book_app/utils/constants/app_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../login/widget/custom_textfiled_widget.dart';
import '../controller/new_visitor_controller.dart';

class NewVisitorScreen extends StatelessWidget {
  final NewVisitorController controller = Get.put(NewVisitorController());

  NewVisitorScreen({super.key});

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
                10.height,
                HcNormalAppbarWidget(title: AppStrings.visitorEntryTitle),
                _buildHeader(),
                10.height,
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Form(
                      key: controller.formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "New Visitor",
                            style: AppTextStyle.largeHeader
                                .copyWith(color: AppColors.white, fontSize: 25),
                          ),
                          _buildNameField(),
                          10.height,
                          _buildDesignationField(),
                          10.height,
                          _buildReasonField(),
                          10.height,
                          _buildPhoneField(),
                          10.height,
                          _buildEmailField(),
                          15.height,
                          CustomDropdown(
                            id: controller.visitorTypeId,
                            hint: "Whom to Meet",
                            items: controller.peopleToMeet,
                            onChanged: (value) {
                              controller.selectVisitorType(value);
                            },
                            controller: controller,
                          ),
                          10.height,
                          20.height,
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time_filled_rounded,
                                color: AppColors.white,
                              ),
                              10.width,
                              Text(
                                "Waiting For Approval",
                                style: AppTextStyle.largeNormalText
                                    .copyWith(color: AppColors.white),
                              )
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Spacer to push the buttons to the bottom
                // const Spacer(),
                Row(
                  children: [
                    Expanded(child: _buildActionButtons()),
                  ],
                ),
                20.height,
                Row(
                  children: [
                    Expanded(child: _buildActionButtons1()),
                  ],
                ),
                20.height,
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
      hintText: AppStrings.designationText,
      controller: controller.designationController,
      validator: controller.validateDesignation,
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }

  Widget _buildReasonField() {
    return CustomTextField(
      hintText: AppStrings.reasonText,
      controller: controller.reasonController,
      validator: controller.validateReason,
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }

  Widget _buildHeader() {
    return GetBuilder<NewVisitorController>(
      id: AppStrings.visitorImageId,
      builder: (controller) {
        return Column(
          children: [
            if (controller.visitorImage != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  InkWell(
                    onTap: controller.retakeImage,
                    child: Text(
                      AppStrings.retakeText,
                      style: AppTextStyle.mediumHeader,
                    ),
                  ),
                  20.width,
                ],
              ),
            10.height,
            controller.visitorImage == null
                ? InkWell(
                    onTap: controller.pickImage,
                    child: Column(
                      children: [
                        20.height,
                        const Icon(Icons.camera_alt,
                            color: Colors.white, size: 32),
                        8.height,
                        const Text(
                          AppStrings.clickPicture,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                        20.height,
                      ],
                    ),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.file(
                      controller.visitorImage!,
                      width: 150,
                      height: 150,
                      fit: BoxFit.cover,
                    ),
                  ),
          ],
        );
      },
    );
  }

  Widget _buildPhoneField() {
    return CustomTextField(
      hintText: AppStrings.phoneText,
      controller: controller.phoneController,
      keyboardType: TextInputType.phone,
      validator: controller.validatePhone,
      inputFormatters: [
        LengthLimitingTextInputFormatter(10),
        FilteringTextInputFormatter.digitsOnly
      ],
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }

  Widget _buildEmailField() {
    return CustomTextField(
      hintText: AppStrings.emailText,
      controller: controller.emailController,
      keyboardType: TextInputType.emailAddress,
      validator: controller.validateEmail,
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }

  Widget _buildApprovalStatus() {
    return GetBuilder<NewVisitorController>(
      id: AppStrings.approvalStatusId,
      builder: (controller) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildStatusItem(
              icon: Icons.check_circle,
              color: AppColors.parentBgColor,
              text: AppStrings.requestApproved,
            ),
            _buildStatusItem(
              icon: Icons.warning,
              color: AppColors.redColorDark,
              text: AppStrings.requestDenied,
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatusItem({
    required IconData icon,
    required Color color,
    required String text,
  }) {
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

  Widget _buildActionButtons() {
    return PrimaryElevatedButton(
      borderRadius: 10,
      showIcon: true,
      buttonColor: AppColors.whiteLight,
      iconPath: AppImages.coreArrowRight,
      label: AppStrings.requestApproval,
      fontSize: 16,
      onPressed: controller.requestApproval,
    );
  }

  Widget _buildActionButtons1() {
    return PrimaryElevatedButton(
      borderRadius: 10,
      showIcon: true,
      buttonColor: AppColors.parentBgColor,
      iconPath: AppImages.coreArrowRight,
      label: AppStrings.getPassAndAllow,
      fontSize: 16,
      onPressed: controller.generateGatePass,
    );
  }
}
