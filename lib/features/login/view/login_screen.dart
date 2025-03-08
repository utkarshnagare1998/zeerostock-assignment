import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_nav_bar_static.dart';
import 'package:office_book_app/features/login/controller/login_controller.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/header_widget.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/validator_error_msg.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../widget/custom_textfiled_widget.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LoginController loginController = Get.find<LoginController>();

    // Create a form key
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          Form(
            key: formKey,
            child: Column(
              children: [
                const BackgroundImageWidget(
                  mobileHeightFactor: 0.2,
                  webHeight: 0.2,
                  imagePath: AppImages.loginScreenBgImage,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Login",
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.whiteColor,
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "Authenticate yourself with your phone number",
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.textGreyColor,
                              fontSize: 15,
                            ),
                          ),
                          20.height,
                          // Phone Number Field
                          GetBuilder<LoginController>(
                            id: loginController.phoneValidationKey,
                            builder: (controller) {
                              return CustomTextField(
                                hintText: "Enter your phone number",
                                controller:
                                    controller.phoneNumberEditingController,
                                suffixIconPath: AppImages.coreArrowRight,
                                cursorColor: AppColors.parentBgColor,
                                keyboardType: TextInputType.phone,
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(10),
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                                autovalidateMode: controller.autovalidateMode
                                    ? AutovalidateMode.always
                                    : AutovalidateMode.onUserInteraction,
                                validator: (value) {
                                  String pattern =
                                      r'(^(?:[+0]9)?[0-9]{10,12}$)';
                                  RegExp regExp = RegExp(pattern);
                                  if (value == null || value.isEmpty) {
                                    return ValidatorErrorMsg
                                        .phoneNumberRequired;
                                  } else if (value.length != 10 ||
                                      !regExp.hasMatch(value)) {
                                    return ValidatorErrorMsg
                                        .mobileValidMessage;
                                  }
                                  return null;
                                },
                                ontap: () {
                                  if (formKey.currentState!.validate()) {
                                    controller.validatePhoneNumber();
                                  }
                                },
                              );
                            },
                          ),
                          40.height,
                          // Password Field (Visible only if Phone is valid)
                          GetBuilder<LoginController>(
                            id: loginController.phoneValidationKey,
                            builder: (controller) {
                              return controller.isPhoneValid
                                  ? CustomTextField(
                                      keyboardType: TextInputType.phone,
                                      hintText: "Enter Password",
                                      controller: controller
                                          .passwordTextEditingController,
                                      isPassword: true,
                                      suffixIconPath:
                                          AppImages.coreArrowRight,
                                      cursorColor: Colors.green,
                                      inputFormatters: [
                                        LengthLimitingTextInputFormatter(6),
                                        FilteringTextInputFormatter.digitsOnly
                                      ],
                                      autovalidateMode:
                                          controller.autovalidateModeOtp
                                              ? AutovalidateMode.always
                                              : AutovalidateMode
                                                  .onUserInteraction,
                                      validator: (value) {
                                        String pattern = r'^\d{6}$';
                                        RegExp regExp = RegExp(pattern);
                                        if (value == null || value.isEmpty) {
                                          return ValidatorErrorMsg
                                              .otpIsRequired;
                                        } else if (value.length != 6 ||
                                            !regExp.hasMatch(value)) {
                                          return ValidatorErrorMsg
                                              .otpValidMessage;
                                        }
                                        return null;
                                      },
                                    )
                                  : const SizedBox();
                            },
                          ),
                          40.height,
    
                          // Login Button with Validation
                          PrimaryElevatedButton(
                            label: "Log In",
                            fontSize: 15,
                            buttonColor: AppColors.bottomBarBackColor,
                            iconPath: AppImages.coreArrowRight,
                            showIcon: true,
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                loginController.submitForm();
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 20,bottom: 20),
                  child: BottomNavBarStatic(titleText: "Login screen ...",),
                ),
              ],
            ),
          ),
          // Header
          const Padding(
            padding: EdgeInsets.only( left: 20.0,bottom: 20.0,right: 20,top: 50),
            child: HeaderWidget(),
          ),
        ],
      ),
    );
  }
}
