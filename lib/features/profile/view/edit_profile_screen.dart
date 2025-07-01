import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/constants/regex_strings.dart';
import '../../../utils/constants/validator_error_msg.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../visitor/controller/image_upload_controller.dart';
import '../controller/profile_controller.dart';

// ignore: must_be_immutable
class EditProfileScreen extends StatelessWidget {
  String uuid;
  EditProfileScreen({super.key, required this.uuid});
  @override
  Widget build(BuildContext context) {
    final ImageUploadController imageUploadController =
        Get.put(ImageUploadController());
    final ProfileController profileController = Get.find();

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
                ? const Center(
                    child: CircularProgressIndicator(
                    color: AppColors.parentBgColor,
                  ))
                : Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        HcNormalAppbarWidget(title: AppStrings.editProfileText),
                        20.height,
                        GetBuilder<ImageUploadController>(
                          id: 'profileImage',
                          builder: (controller) {
                            final bool hasImage =
                                controller.uploadedImageUrl.isNotEmpty;
                            if (controller.isLoading) {
                              return Center(
                                child: Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.greyTextColor
                                        .withOpacity(0.2),
                                  ),
                                  child: const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.parentBgColor,
                                    ),
                                  ),
                                ),
                              );
                            }

                            return Center(
                              child: Stack(
                                children: [
                                  Container(
                                    width: 100,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.greyTextColor
                                          .withOpacity(0.2),
                                      image: hasImage
                                          ? DecorationImage(
                                              image: NetworkImage(
                                                  controller.uploadedImageUrl),
                                              fit: BoxFit.cover,
                                            )
                                          : null,
                                    ),
                                    child: !hasImage
                                        ? const Icon(
                                            Icons.person,
                                            size: 60,
                                            color: AppColors.greyTextColor,
                                          )
                                        : null,
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: InkWell(
                                      onTap: () => profileController
                                          .showImagePickerDialog(
                                        context,
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        // ignore: prefer_const_constructors
                                        decoration: BoxDecoration(
                                          color: AppColors.backgroundColor,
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
                            );
                          },
                        ),
                        30.height,
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Personal Information',
                            style: AppTextStyle.mediumHeader.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textGreyColor,
                                fontSize: 20),
                          ),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: Form(
                              key: controller.formKey,
                              autovalidateMode: controller.autoValidateMode,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  15.height,
                                  CustomTextField(
                                    hintText: 'First Name',
                                    controller: controller.firstNameController,
                                    onChanged: (value) =>
                                        controller.validProfile(),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return ValidatorErrorMsg.nameRequired;
                                      } else if (!RegExp(r'^[a-zA-Z]+$')
                                          .hasMatch(value)) {
                                        return ValidatorErrorMsg.lettersAllow;
                                      }
                                      return null;
                                    },
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                          RegExp(r'[a-zA-Z]')),
                                    ],
                                  ),
                                  10.height,
                                  CustomTextField(
                                    hintText: 'Last Name',
                                    controller: controller.lastNameController,
                                    onChanged: (value) =>
                                        controller.validProfile(),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return ValidatorErrorMsg
                                            .lastNameRequired;
                                      } else if (!RegExp(r'^[a-zA-Z]+$')
                                          .hasMatch(value)) {
                                        return ValidatorErrorMsg.lettersAllow;
                                      }
                                      return null;
                                    },
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                          RegExp(r'[a-zA-Z]')),
                                    ],
                                  ),
                                  10.height,
                                  CustomTextField(
                                    hintText: 'Phone Number',
                                    controller: controller.phoneController,
                                    readOnly: true,
                                    // onChanged: (value) =>
                                    //     controller.validProfile(),
                                    // keyboardType: TextInputType.phone,
                                    // inputFormatters: [
                                    //   LengthLimitingTextInputFormatter(10),
                                    //   FilteringTextInputFormatter.digitsOnly,
                                    // ],
                                    // validator: (value) {
                                    //   if (value == null || value.isEmpty) {
                                    //     return ValidatorErrorMsg
                                    //         .phoneNumberRequired;
                                    //   }
                                    //   return null;
                                    // },
                                  ),

                                  10.height,
                                  CustomTextField(
                                    hintText: 'Email',
                                    controller: controller.emailController,
                                    readOnly: true,
                                    // onChanged: (value) =>
                                    //     controller.validProfile(),
                                    // keyboardType: TextInputType.emailAddress,
                                    // validator: (value) {
                                    //   if (value == null || value.isEmpty) {
                                    //     return ValidatorErrorMsg.emailRequired;
                                    //   } else if (!RegexStrings.emailRegEx
                                    //       .hasMatch(value)) {
                                    //     return ValidatorErrorMsg.invalidEmail;
                                    //   } else if (!value.contains('@') ||
                                    //       !value.contains('.')) {
                                    //     return 'Email must contain @ and .';
                                    //   }
                                    //   return null;
                                    // },
                                    // inputFormatters: [
                                    //   FilteringTextInputFormatter.allow(
                                    //       RegExp(r'[a-zA-Z0-9@.]')),
                                    //   TextInputFormatter.withFunction(
                                    //     (oldValue, newValue) {
                                    //       if (newValue.text.contains('.com') &&
                                    //           newValue.selection.baseOffset >
                                    //               newValue.text
                                    //                       .indexOf('.com') +
                                    //                   4) {
                                    //         return oldValue;
                                    //       }
                                    //       return newValue;
                                    //     },
                                    //   ),
                                    // ],
                                  ),
                                  // 30.height,
                                  // Text(
                                  //   'Official Information',
                                  //   style: AppTextStyle.mediumHeader.copyWith(
                                  //       fontWeight: FontWeight.bold,
                                  //       color: AppColors.textGreyColor,
                                  //       fontSize: 20),
                                  // ),
                                  // 15.height,
                                  // CustomTextField(
                                  //   hintText: 'Employee ID',
                                  //   controller: controller.empIdController,
                                  // ),
                                  // 10.height,
                                  // CustomTextField(
                                  //   hintText: 'Department',
                                  //   controller: controller.departmentController,
                                  // ),
                                  // 10.height,
                                  // CustomTextField(
                                  //   hintText: 'Role',
                                  //   controller: controller.roleController,
                                  // ),
                                  // 10.height,
                                  // CustomTextField(
                                  //   hintText: 'Manager',
                                  //   controller: controller.managerController,
                                  // ),
                                  // 40.height,
                                  // Column(
                                  //   crossAxisAlignment:
                                  //       CrossAxisAlignment.start,
                                  //   children: [
                                  //     Text(
                                  //       'Address',
                                  //       style: AppTextStyle.smallHeader
                                  //           .copyWith(
                                  //               color: AppColors.textGreyColor,
                                  //               fontSize: 20),
                                  //     ),
                                  //     5.height,
                                  //     CustomTextField(
                                  //       hintText: 'Enter your address',
                                  //       maxLines: 3,
                                  //       onChanged: (value) =>
                                  //           controller.validProfile(),
                                  //       controller:
                                  //           controller.addressController,
                                  //     ),
                                  //   ],
                                  // ),
                                  100.height,
                                  Row(
                                    children: [
                                      Expanded(
                                        child: GetBuilder<ProfileController>(
                                          id: ProfileController
                                              .editProfileWidgetKey,
                                          builder: (controller) => Row(
                                            children: [
                                              Expanded(
                                                child: ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor: controller
                                                            .isSaveButtonEnable
                                                        ? AppColors
                                                            .parentBgColor
                                                        : AppColors
                                                            .bottomBarBackColor,
                                                    foregroundColor:
                                                        Colors.white,
                                                    disabledBackgroundColor:
                                                        AppColors.textGreyColor
                                                            .withOpacity(0.7),
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical: 14),
                                                  ),
                                                  onPressed: controller
                                                              .isSaveButtonEnable &&
                                                          !controller
                                                              .isButtonLoading
                                                      ? () async {
                                                          controller
                                                                  .autoValidateMode =
                                                              AutovalidateMode
                                                                  .onUserInteraction;

                                                          if (controller.formKey
                                                              .currentState!
                                                              .validate()) {
                                                            controller
                                                                    .isButtonLoading =
                                                                true;
                                                            controller.update([
                                                              ProfileController
                                                                  .editProfileWidgetKey
                                                            ]);

                                                            await controller
                                                                .updateProfileData(
                                                              uuid,
                                                              imageUploadController
                                                                  .uploadedImageUrl,
                                                              true,
                                                            );

                                                            controller
                                                                    .isButtonLoading =
                                                                false;
                                                            controller.update([
                                                              ProfileController
                                                                  .editProfileWidgetKey
                                                            ]);
                                                          } else {
                                                            ToastServices.error(
                                                                "Error",
                                                                "Please fill all the fields.");
                                                          }
                                                        }
                                                      : null,
                                                  child:
                                                      controller.isButtonLoading
                                                          ? const SizedBox(
                                                              height: 20,
                                                              width: 20,
                                                              child:
                                                                  CircularProgressIndicator(
                                                                strokeWidth: 2,
                                                                valueColor:
                                                                    AlwaysStoppedAnimation<
                                                                            Color>(
                                                                        Colors
                                                                            .white),
                                                              ),
                                                            )
                                                          : const Text(
                                                              'Save Changes',
                                                              style: TextStyle(
                                                                  fontSize: 16),
                                                            ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  20.height,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ]),
        );
      },
    );
  }
}
