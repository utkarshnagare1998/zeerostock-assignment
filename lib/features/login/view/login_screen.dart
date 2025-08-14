import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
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

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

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

                          // Phone Number Field
                          GetBuilder<LoginController>(
                            id: loginController.phoneValidationKey,
                            builder: (controller) {
                              return CustomTextField(
                                hintText: AppStrings.enterNumberText,
                                controller:
                                    controller.phoneNumberEditingController,
                                focusNode: controller.phoneFocusNode,
                                suffixIconPath: AppImages.coreArrowRight,
                                cursorColor: AppColors.parentBgColor,
                                keyboardType: TextInputType.phone,
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(10),
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                                onChanged: (value) {
                                  controller.showLoginButton = false;
                                  controller
                                      .update([controller.buttonVisibilityKey]);

                                  if (value.length == 10 &&
                                      !controller.hasUnfocusedAfterPhone &&
                                      controller.phoneFocusNode.hasFocus) {
                                    controller.hasUnfocusedAfterPhone = true;
                                    FocusScope.of(LocalStorageKeyStrings
                                            .appNavKey.currentContext!)
                                        .unfocus();
                                  } else if (value.length < 10 &&
                                      controller.hasUnfocusedAfterPhone) {
                                    controller.hasUnfocusedAfterPhone = false;
                                  }
                                },
                                autovalidateMode: controller.autovalidateMode
                                    ? AutovalidateMode.always
                                    : AutovalidateMode.onUserInteraction,
                                validator: (value) {
                                  const pattern = r'^[6-9]\d{9}$';
                                  final regExp = RegExp(pattern);

                                  if (value == null || value.trim().isEmpty) {
                                    return ValidatorErrorMsg
                                        .phoneNumberRequired;
                                  } else if (!regExp.hasMatch(value.trim())) {
                                    return ValidatorErrorMsg.mobileValidMessage;
                                  }

                                  return null;
                                },
                                ontap: () {
                                  if (formKey.currentState!.validate()) {
                                    FocusScope.of(context)
                                        .requestFocus(FocusNode());
                                    controller.validatePhoneNumber();
                                  }
                                },
                              );
                            },
                          ),

                          40.height,
                          // OTP Field, Timer and Resend Button - Modified section
                          GetBuilder<LoginController>(
                            id: loginController.phoneValidationKey,
                            builder: (controller) {
                              return controller.isPhoneValid
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // OTP TextField
                                        GetBuilder<LoginController>(
                                          id: loginController.otpValidationKey,
                                          builder: (controller) {
                                            return CustomTextField(
                                              keyboardType: TextInputType.phone,
                                              hintText:
                                                  AppStrings.enterPasswordText,
                                              controller: controller
                                                  .passwordTextEditingController,
                                              focusNode:
                                                  controller.passwordFocusNode,
                                              isPassword: true,
                                              obscureText: controller.isObscure,
                                              toggleObscureText: controller
                                                  .togglePasswordVisibility,
                                              cursorColor: Colors.green,
                                              inputFormatters: [
                                                LengthLimitingTextInputFormatter(
                                                    6),
                                                FilteringTextInputFormatter
                                                    .digitsOnly
                                              ],
                                              autovalidateMode:
                                                  controller.autovalidateModeOtp
                                                      ? AutovalidateMode.always
                                                      : AutovalidateMode
                                                          .onUserInteraction,
                                              onChanged: (value) {
                                                loginController
                                                    .checkOtpValidity();
                                              },
                                              validator: (value) {
                                                String pattern = r'^\d{6}$';
                                                RegExp regExp = RegExp(pattern);
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return ValidatorErrorMsg
                                                      .otpIsRequired;
                                                } else if (value.length != 6 ||
                                                    !regExp.hasMatch(value)) {
                                                  return ValidatorErrorMsg
                                                      .otpValidMessage;
                                                }
                                                return null;
                                              },
                                            );
                                          },
                                        ),
                                        20.height,
                                        // OTP Timer and Resend Button - NEW WIDGET
                                        GetBuilder<LoginController>(
                                          id: loginController.otpTimerKey,
                                          builder: (controller) {
                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                  top: 8.0),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: [
                                                  if (controller
                                                          .remainingSeconds >
                                                      0)
                                                    Text(
                                                      "Resend OTP in ${controller.remainingSeconds}s",
                                                      style: AppTextStyle
                                                          .mediumNormalText
                                                          .copyWith(
                                                        color: AppColors
                                                            .textGreyColor,
                                                        fontSize: 14,
                                                      ),
                                                    )
                                                  else
                                                    TextButton(
                                                      onPressed: controller
                                                              .canResendOtp
                                                          ? controller.resendOtp
                                                          : null,
                                                      child: Text(
                                                        "Resend OTP",
                                                        style: AppTextStyle
                                                            .mediumNormalText
                                                            .copyWith(
                                                          color: AppColors
                                                              .parentBgColor,
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    )
                                  : const SizedBox();
                            },
                          ),

                          100.height,
                          GetBuilder<LoginController>(
                            id: loginController.buttonVisibilityKey,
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
                                              FocusScope.of(context)
                                                  .requestFocus(FocusNode());
                                              controller.submitForm();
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
                                      ?.push(AppRoutes.loginFields);
                                  loginController.resetPhoneOtp();
                                },
                                child: Text(
                                  "Login via email and password",
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: AppColors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                                // InkWell(
                                //   onTap: () {
                                //     LocalStorageKeyStrings.appNavKey.currentContext
                                //         ?.push(AppRoutes.forgotPasswordScreen);
                                //     loginController.resetPhoneOtp();
                                //   },
                                //   child: Text(
                                //     "Forgot password ?  ",
                                //     style: AppTextStyle.mediumNormalText.copyWith(
                                //       color: AppColors.parentBgColor,
                                //       fontSize: 16,
                                //     ),
                                //   ),
                                // ),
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
