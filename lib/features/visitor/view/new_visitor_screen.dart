import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:office_book_app/features/visitor/widget/multi_options_select_dropdown.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import 'package:office_book_app/utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../controller/image_upload_controller.dart';
import '../controller/new_visitor_controller.dart';

class NewVisitorScreen extends StatelessWidget {
 const NewVisitorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final NewVisitorController controller = Get.find<NewVisitorController>();
    final ImageUploadController imageUploadController =
        Get.find<ImageUploadController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getAllManagerResponse();
    });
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
                _buildHeader(context),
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
                          GetBuilder<NewVisitorController>(
                              id: 'manager',
                              builder: (controller) {
                                return MultipleOptionDropdown(
                                  id: 'manager',
                                  hint: "Whom to Meet",
                                  items: controller.managerNames,
                                  onChanged: (selectedManagers) {
                                    controller.updateSelectedManagers(
                                        selectedManagers);
                                  },
                                  controller: controller,
                                );
                              }),
                          20.height,
                          // Row(
                          //   children: [
                          //     const Icon(
                          //       Icons.access_time_filled_rounded,
                          //       color: AppColors.white,
                          //     ),
                          //     10.width,
                          //     Text(
                          //       "Waiting For Approval",
                          //       style: AppTextStyle.largeNormalText
                          //           .copyWith(color: AppColors.white),
                          //     )
                          //   ],
                          // ),
                        ],
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(child: _buildActionButtons(imageUploadController)),
                  ],
                ),
                30.height,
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

    Widget _buildHeader(BuildContext context) {
      return GetBuilder<ImageUploadController>(
        id: 'profileImage',
        builder: (controller) {
          final bool hasImage = controller.uploadedImageUrl.isNotEmpty;

          return Column(
            children: [
              if (hasImage)
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GestureDetector(
                      onTap: () => _showImagePickerDialog(context, controller),
                      child: Text(
                        AppStrings.retakeText,
                        style: AppTextStyle.mediumHeader,
                      ),
                    ),
                  ),
                ),

              _buildImageSection(context, controller, hasImage),
            ],
          );
        },
      );
    }

    Widget _buildImageSection(
        BuildContext context, ImageUploadController controller, bool hasImage) {
      if (controller.isLoading) {
        return const SizedBox(
            height: 150,
            child: Center(child: CircularProgressIndicator(color: Colors.white)));
      }

      if (!hasImage) {
        return GestureDetector(
          onTap: () => _showImagePickerDialog(context, controller),
          child:  Column(
            children: [
              20.height,
              // ignore: prefer_const_constructors
              Icon(Icons.camera_alt, color: Colors.white, size: 32),
              8.height,
              Text(
                AppStrings.clickPicture,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
              20.height,
            ],
          ),
        );
      }

      // Image display state
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.network(
          controller.uploadedImageUrl,
          width: 150,
          height: 150,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            width: 150,
            height: 150,
            color: Colors.grey.shade300,
            child: const Icon(Icons.broken_image, size: 50),
          ),
          loadingBuilder: (_, child, loadingProgress) {
            if (loadingProgress == null) return child;

            return Container(
              width: 150,
              height: 150,
              color: Colors.grey.shade200,
              child: Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                ),
              ),
            );
          },
        ),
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

  Widget _buildActionButtons(ImageUploadController imageUploadController) {
    return PrimaryElevatedButton(
      borderRadius: 10,
      showIcon: true,
      buttonColor: AppColors.whiteLight,
      iconPath: AppImages.coreArrowRight,
      label: AppStrings.requestApproval,
      fontSize: 16,
      onPressed: () {
        if (imageUploadController.uploadedImageUrl.isNotEmpty) {
          controller.requestApproval(imageUploadController.uploadedImageUrl);
        } else {
          ToastServices.error("Error", "Please Select Image Of Visitor");
        }
      },
    );
  }

    void _showImagePickerDialog(BuildContext context, ImageUploadController controller) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.backgroundColor,
          title: Text(
            'Select Image Source',
            style: AppTextStyle.largeHeader.copyWith(color: AppColors.white),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                controller.pickImage(ImageSource.camera);
              },
              child: Text(
                'Camera',
                style: AppTextStyle.mediumHeader.copyWith(color: AppColors.parentBgColor),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                controller.pickImage(ImageSource.gallery);
              },
              child: Text(
                'Gallery',
                style: AppTextStyle.mediumHeader.copyWith(color: AppColors.parentBgColor),
              ),
            ),
          ],
        );
      },
    );

}
}