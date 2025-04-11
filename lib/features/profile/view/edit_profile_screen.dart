import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../controller/profile_controller.dart';

class EditProfileScreen extends StatelessWidget {
  String uuid;
  EditProfileScreen({super.key, required this.uuid});
  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      id: ProfileController.editProfileWidgetKey,
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          body: Stack(children: [
            const BackgroundImageWidget(
              mobileHeightFactor: 0.30,
              webHeight: 0.2,
              imagePath: AppImages.dashboardScreenBgImage,
            ),
            controller.isEditing
                ? const Center(child: CircularProgressIndicator(color: AppColors.parentBgColor,))
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        10.height,
                        HcNormalAppbarWidget(title: AppStrings.editProfileText),
                        20.height,
                        Center(
                          child: Stack(
                            children: [
                              Obx(() {
                                return Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.greyTextColor
                                        .withOpacity(0.2),
                                    image: controller.profileImage.value != null
                                        ? DecorationImage(
                                            image: FileImage(
                                                controller.profileImage.value!),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                  ),
                                  child: controller.profileImage.value == null
                                      ? const Icon(
                                          Icons.person,
                                          size: 60,
                                          color: AppColors.greyTextColor,
                                        )
                                      : null,
                                );
                              }),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: InkWell(
                                  onTap: () =>
                                      controller.showImagePickerDialog(context),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: const BoxDecoration(
                                      color: AppColors.parentBgColor,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt,
                                      color: AppColors.white,
                                      size: 15,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        30.height,
                        Text(
                          'Personal Information',
                          style: AppTextStyle.mediumHeader.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textGreyColor,
                              fontSize: 20),
                        ),
                        15.height,
                        CustomTextField(
                          hintText: 'First Name',
                          controller: controller.firstNameController,
                        ),
                        10.height,
                        CustomTextField(
                          hintText: 'Last Name',
                          controller: controller.lastNameController,
                        ),
                        10.height,
                        CustomTextField(
                          hintText: 'Phone Number',
                          controller: controller.phoneController,
                          keyboardType: TextInputType.phone,
                        ),
                        10.height,
                        CustomTextField(
                          hintText: 'Email',
                          controller: controller.emailController,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        30.height,
                        Text(
                          'Official Information',
                          style: AppTextStyle.mediumHeader.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textGreyColor,
                              fontSize: 20),
                        ),
                        15.height,
                        CustomTextField(
                          hintText: 'Employee ID',
                          controller: controller.empIdController,
                        ),
                        10.height,
                        CustomTextField(
                          hintText: 'Department',
                          controller: controller.departmentController,
                        ),
                        10.height,
                        CustomTextField(
                          hintText: 'Role',
                          controller: controller.roleController,
                        ),
                        10.height,
                        CustomTextField(
                          hintText: 'Manager',
                          controller: controller.managerController,
                        ),
                        20.height,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Address',
                              style: AppTextStyle.smallHeader.copyWith(
                                  color: AppColors.textGreyColor, fontSize: 20),
                            ),
                            5.height,
                            CustomTextField(
                              hintText: 'Enter your address',
                              maxLines: 3,
                              controller: controller.addressController,
                            ),
                          ],
                        ),
                        40.height,
                        Row(
                          children: [
                            Expanded(
                              child: PrimaryElevatedButton(
                                width: double.infinity,
                                buttonColor: AppColors.parentBgColor,
                                onPressed: () =>
                                    controller.updateProfileData(uuid),
                                label: 'Save Changes',
                              ),
                            ),
                          ],
                        ),
                        20.height,
                      ],
                    ),
                  ),
          ]),
        );
      },
    );
  }
}
