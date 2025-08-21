import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/constants/button_strings.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/constants/regex_strings.dart';
import '../../../utils/constants/validator_error_msg.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/widgets/header_widget.dart';
import '../../bottom_nav_bar/bottom_nav_bar_static.dart';
import '../controller/login_controller.dart';

class LoginFields extends StatelessWidget {
  const LoginFields({super.key});

  @override
  Widget build(BuildContext context) {
    final LoginController loginController = Get.find<LoginController>();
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
                            AppStrings.loginText,
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.whiteColor,
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            AppStrings.authenticateYourselfText,
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.textGreyColor,
                              fontSize: 15,
                            ),
                          ),
                          20.height,
                          GetBuilder<LoginController>(
                            id: loginController.emailValidationKey,
                            builder: (controller) {
                              return CustomTextField(
                                hintText: AppStrings.enterEmailText,
                                keyboardType: TextInputType.emailAddress,
                                controller: controller.emailController,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'\S'))
                                ],
                                autovalidateMode: controller.autovalidateModeOtp
                                    ? AutovalidateMode.always
                                    : AutovalidateMode.onUserInteraction,
                                validator: (String? str) {
                                  if (str?.isEmpty ?? true) {
                                    return ValidatorErrorMsg.emailRequired;
                                  } else if (!RegexStrings.emailRegEx
                                      .hasMatch(str ?? '')) {
                                    return ValidatorErrorMsg.invalidEmail;
                                  }
                                  return null;
                                },
                                onChanged: (value) {
                                  controller.checkEmailPass();
                                },
                              );
                            },
                          ),

                          40.height,

                          // Password Field

                          GetBuilder<LoginController>(
                            id: loginController.passValidationKey,
                            builder: (controller) {
                              return controller.isEmailValid
                                  ? CustomTextField(
                                      hintText: AppStrings.enterPassText,
                                      keyboardType: TextInputType.text,
                                      controller:
                                          controller.passTextEditingController,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(RegExp(
                                            r'[\S]')), // Allows non-whitespace characters
                                      ],
                                      isPassword: true,
                                      obscureText: controller.isPasswordObscure,
                                      toggleObscureText:
                                          controller.togglePassVisibility,
                                      autovalidateMode: controller.autovalidateModeOtp
                                          ? AutovalidateMode.always
                                          : AutovalidateMode.onUserInteraction,
                                      validator: (value) {
                                        String pattern =
                                            r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$';
                                        RegExp regExp = RegExp(pattern);

                                        if (value == null || value.isEmpty) {
                                          return ValidatorErrorMsg.passwordRequired;
                                        }
                                        return null;
                                      },
                                      onChanged: (value) {
                                        controller.checkEmailPass();
                                      },
                                    )
                                  : const SizedBox();
                            },
                          ),

                          100.height,
                          GetBuilder<LoginController>(
                            id: loginController.passValidationKey,
                            builder: (controller) {
                              return controller.showLoginButton
                                  ? Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        PrimaryElevatedButton(
                                          label: ButtonStrings.loginBtnText,
                                          fontSize: 15,
                                          buttonColor: AppColors.parentBgColor,
                                          iconPath: AppImages.coreArrowRight,
                                          showIcon: true,
                                          onPressed: () {
                                            if (formKey.currentState!
                                                .validate()) {
                                              controller.submitEmailPassForm();
                                            }
                                          },
                                        ),
                                      ],
                                    )
                                  : const SizedBox();
                            },
                          ),
                          50.height,
                          
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              InkWell(
                            onTap: () {
                              LocalStorageKeyStrings.appNavKey.currentContext
                                  ?.push(AppRoutes.login);
                              loginController.resetEmailPassword();
                            },
                            child: Text(
                              "Login via phone number",
                              style: AppTextStyle.mediumNormalText.copyWith(
                                color: AppColors.white,
                                fontSize: 16,
                              ),
                            ),
                            ),
                              InkWell(
                                onTap: () {
                                  LocalStorageKeyStrings.appNavKey.currentContext
                                      ?.push(AppRoutes.forgotPasswordScreen);
                                  loginController.resetPhoneOtp();
                                },
                                child: Text(
                                  "Forgot password ?  ",
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: AppColors.parentBgColor,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 20, bottom: 20),
                  child: BottomNavBarStatic(
                    titleText: AppStrings.loginScreenText,
                  ),
                ),
              ],
            ),
          ),
          // Header
          const Padding(
            padding:
                EdgeInsets.only(left: 20.0, bottom: 20.0, right: 20, top: 40),
            child: HeaderWidget(),
          ),
        ],
      ),
    );
  }
}
