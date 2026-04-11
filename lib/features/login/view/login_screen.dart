import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/constants/button_strings.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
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
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../../../utils/networks/toast_services/toast_services.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
   Widget build(BuildContext context) {
    final LoginController loginController = Get.find<LoginController>();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
      GetStorage().write("prefillForgotPhoneReadOnly", false);
    final bool cameBackFromForgot = GetStorage().read("comingFromForgotPassword") == true;
    if (cameBackFromForgot) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        FocusScope.of(context).unfocus();
        loginController.resetEmailPassword();
        loginController.proceedToPassword = false;
        loginController.autovalidateMode = false;
        formKey.currentState?.reset();
        loginController.update([
          loginController.emailValidationKey,
          loginController.passValidationKey,
          loginController.emailPassVisibilityKey,
        ]);
        LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRoutes.loginFields);
        GetStorage().remove("comingFromForgotPassword");
      });
    }
 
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
                              fontSize: 13,
                            ),
                          ),
                          20.height,
                         
                          // Email Field with Enhanced Validation
                          GetBuilder<LoginController>(
                            id: loginController.emailValidationKey,
                            builder: (controller) {
                              return CustomTextField(
                                hintText: AppStrings.enterEmailText,
                                keyboardType: TextInputType.emailAddress,
                                controller: controller.emailController,
                                inputFormatters: [
                                  TextInputFormatter.withFunction((oldValue, newValue) {
                                    final text = newValue.text;
                                    if (RegExp(r'^[0-9+]*$').hasMatch(text)) {
                                      final match = RegExp(r'^[6-9]\d{0,9}(\+\d{0,3})?$').hasMatch(text);
                                      if (match || text.isEmpty) return newValue;
                                      return oldValue;
                                    }
                                    return controller.processEmailInput(oldValue, newValue);
                                  }),
                                ],
                                autovalidateMode: controller.autovalidateMode
                                    ? AutovalidateMode.always
                                    : AutovalidateMode.onUserInteraction,
                                validator: (String? str) {
                                  if (str?.isEmpty ?? true) {
                                    return ValidatorErrorMsg.emailRequiredwithPhoneNumber;
                                  } else if (!controller.isValidLoginIdentifier(str ?? '')) {
                                    return ValidatorErrorMsg.invalidEmail;
                                  }
                                  return null;
                                },
                                focusNode: controller.emailFocusNode,
                                onChanged: (value) {
                                  controller.onEmailChanged(value);
                                },
                                suffixIconPath: AppImages.coreArrowRight,
                                ontap: () async {
                                  final email = controller.emailController.text.trim();
                                  if (!controller.isValidLoginIdentifier(email)) {
                                    controller.autovalidateMode = true;
                                    controller.update([controller.emailValidationKey]);
                                    return;
                                  }
 
                                  showLoadingDialog();
                                  Map<String, dynamic> checkResult = {};
                                  try {
                                    checkResult = await controller.checkPasswordExists(email);
                                  } finally {
                                    hideLoadingDialog();
                                  }

                                  if (checkResult["success"] == false) {
                                    ToastServices.error("Error", checkResult["message"] ?? "Network error. Please try again.");
                                    return;
                                  }
                                  if (checkResult["exists"] == false && checkResult["message"] != "User not found.") {
                                    if (controller.isValidPhone(email)) {
                                      GetStorage().write("prefillForgotPhone", email);
                                      GetStorage().write("prefillForgotPhoneReadOnly", false);
                                    } else {
                                      GetStorage().remove("prefillForgotPhone");
                                      GetStorage().write("prefillForgotPhoneReadOnly", false);
                                    }
                                    Future.delayed(const Duration(milliseconds: 50), () {
                                      LocalStorageKeyStrings.appNavKey.currentContext?.push(
                                        AppRoutes.forgotPasswordScreen,
                                        extra: {'isSet': 'Set Password'},
                                      );
                                    });
                                    return;
                                  }
                                  controller.enablePasswordFieldAfterArrow();
                                  await Future.delayed(const Duration(milliseconds: 50));
                                  FocusScope.of(context).requestFocus(controller.passwordFocusNode);
                                },
                                suffixIconHeight: 13,
                              );
                            },
                          ),
 
                          GetBuilder<LoginController>(
                            id: loginController.emailValidationKey,
                            builder: (controller) {
                              return controller.isEmailValid ? 40.height : 20.height;
                            },
                          ),
 
                          // Password Field - Only appears when email is valid
                          GetBuilder<LoginController>(
                            id: loginController.emailValidationKey,
                            builder: (controller) {
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                                child: (controller.isEmailValid && controller.proceedToPassword)
                                    ? GetBuilder<LoginController>(
                                        id: controller.passValidationKey,
                                        builder: (passController) {
                                          return CustomTextField(
                                            hintText: AppStrings.enterPassText,
                                            keyboardType: TextInputType.text,
                                            controller: controller.passTextEditingController,
                                            inputFormatters: [
                                              FilteringTextInputFormatter.allow(RegExp(
                                                  r'[\S]')),LengthLimitingTextInputFormatter(17)
                                            ],
                                            isPassword: true,
                                            focusNode: controller.passwordFocusNode,
                                            obscureText: controller.isPasswordObscure,
                                            toggleObscureText: controller.togglePassVisibility,
                                            autovalidateMode: controller.autovalidateMode
                                                ? AutovalidateMode.always
                                                : AutovalidateMode.onUserInteraction,
                                            validator: (value) {
                                              if (value == null || value.isEmpty) {
                                                return ValidatorErrorMsg.passwordRequired;
                                              }
                                              return null;
                                            },
                                            onChanged: (value) {
                                              controller.checkEmailPass();
                                            },
                                          );
                                        },
                                      )
                                    : const SizedBox.shrink(),
                              );
                            },
                          ),
 
                          GetBuilder<LoginController>(
                            id: loginController.emailPassVisibilityKey,
                            builder: (controller) {
                              return controller.showLoginButton ? 100.height : 170.height;
                            },
                          ),
 
                          GetBuilder<LoginController>(
                            id: loginController.emailPassVisibilityKey,
                            builder: (controller) {
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                                child: controller.showLoginButton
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
                                              if (formKey.currentState!.validate()) {
                                                FocusScope.of(context).unfocus();
                                                controller.submitEmailPassForm();
                                              }
                                            },
                                          ),
                                        ],
                                      )
                                    : const SizedBox.shrink(),
                              );
                            },
                          ),
                          // Bottom navigation links
                          30.height,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              InkWell(
                                onTap: () {
                                  LocalStorageKeyStrings.appNavKey.currentContext
                                      ?.push(AppRoutes.loginFields);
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
                                  final currentValue = loginController.emailController.text.trim();
                                  if (currentValue.isNotEmpty && RegExp(r'^[0-9+]+$').hasMatch(currentValue)) {
                                    final RegExp phonePattern = RegExp(r'^[6-9]\d{9}(\+\d{1,3})?$');
                                    if (phonePattern.hasMatch(currentValue)) {
                                      GetStorage().write("prefillForgotPhone", currentValue);
                                      GetStorage().write("prefillForgotPhoneReadOnly", true);
                                    } else {
                                      GetStorage().remove("prefillForgotPhone");
                                    }
                                  } else {
                                    GetStorage().remove("prefillForgotPhone");
                                    GetStorage().write("prefillForgotPhoneReadOnly", false);
                                  }
                                  
                                  loginController.emailController.clear();
                                  loginController.passTextEditingController.clear();
                                  loginController.isEmailValid = false;
                                  loginController.isPassValid = false;
                                  loginController.showLoginButton = false;
                                  loginController.autovalidateMode = false;
                                  loginController.update([loginController.emailValidationKey, loginController.passValidationKey, loginController.emailPassVisibilityKey]);
                                  
                                  LocalStorageKeyStrings.appNavKey.currentContext
                                      ?.push(AppRoutes.forgotPasswordScreen);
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
