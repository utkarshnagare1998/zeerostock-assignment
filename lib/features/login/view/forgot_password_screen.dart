import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/input_formatters/phone_with_optional_plus_formatter.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/constants/validator_error_msg.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/header_widget.dart';
import '../../bottom_nav_bar/bottom_nav_bar_static.dart';
import '../controller/forgot_controller.dart';

class ForgotPasswordScreen extends StatelessWidget {
    final String? isSetText;

  const ForgotPasswordScreen({super.key,this.isSetText});

  @override
  Widget build(BuildContext context) {
   final ForgotPasswordController controller = Get.put(ForgotPasswordController(), permanent: false);
   final String? prefillPhone = GetStorage().read("prefillForgotPhone");
       if ((prefillPhone?.isNotEmpty ?? false) && controller.phoneController.text.isEmpty) {
  controller.phoneController.text = prefillPhone!;
  controller.currentStep = ForgotPasswordStep.sendOtp;
  controller.update([controller.stepKey, controller.phoneValidationKey]);
  controller.checkPhoneValidity();
}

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
                          // Dynamic title and subtitle based on current step
                          GetBuilder<ForgotPasswordController>(
                            id: controller.stepKey,
                            builder: (controller) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                  (isSetText != null && isSetText!.isNotEmpty)
                                      ? isSetText!
                                      : controller.getCurrentStepTitle(),
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: AppColors.whiteColor,
                                    fontSize: 27,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                  Text(
                                    controller.getCurrentStepSubtitle(),
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                      color: AppColors.textGreyColor,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          20.height,

                          // Step 1: Phone Number Field
                          GetBuilder<ForgotPasswordController>(
                            id: controller.stepKey,
                            builder: (controller) {
                              return controller.currentStep == ForgotPasswordStep.sendOtp
                                  ? GetBuilder<ForgotPasswordController>(
                                      id: controller.phoneValidationKey,
                                      builder: (controller) {
                                        return CustomTextField(
                                          hintText: AppStrings.enterNumberText,
                                          controller: controller.phoneController,
                                          focusNode: controller.phoneFocusNode,
                                          cursorColor: AppColors.parentBgColor,
                                          keyboardType: TextInputType.phone,
                                          inputFormatters: const [
                                            PhoneWithOptionalPlusFormatter(),
                                          ],
                                          readOnly: (isSetText != null && isSetText!.isNotEmpty),
                                             enabled: !(isSetText != null && isSetText!.isNotEmpty),
                                          onChanged: (value) {
                                            // Enable button if valid pattern
                                            final match = RegExp(r'^[6-9]\d{9}(\+\d{1,3})?$').hasMatch(value.trim());
                                            controller.showNextButton = match;
                                            controller.update([controller.buttonVisibilityKey]);
                                          },
                                          autovalidateMode: controller.autovalidateMode
                                              ? AutovalidateMode.always
                                              : AutovalidateMode.onUserInteraction,
                                          validator: (value) {
                                            if (value == null || value.trim().isEmpty) {
                                              return ValidatorErrorMsg.phoneNumberRequired;
                                            }
                                            String digitsOnly = value.replaceAll(RegExp(r'[^0-9]'), '');
                                            if (digitsOnly.length < 10) {
                                              return ValidatorErrorMsg.mobileValidMessage;
                                            }
                                            String mainPhone = digitsOnly.substring(0, 10);
                                            const pattern = r'^[6-9]\d{9}$';
                                            final regExp = RegExp(pattern);
                                            if (!regExp.hasMatch(mainPhone)) {
                                              return ValidatorErrorMsg.mobileValidMessage;
                                            }
                                            const fullPattern = r'^[6-9]\d{9}(\+\d{1,3})?$';
                                            final fullRegExp = RegExp(fullPattern);
                                            if (!fullRegExp.hasMatch(value.trim())) {
                                              return "Invalid format. Use: 10-digit number optionally followed by '+' and digits";
                                            }
                                            return null;
                                          },
                                          ontap: () {
                                            // Enable button if valid pattern
                                            final value = controller.phoneController.text.trim();
                                            final match = RegExp(r'^[6-9]\d{9}(\+\d{1,3})?$').hasMatch(value);
                                            controller.showNextButton = match;
                                            controller.update([controller.buttonVisibilityKey]);
                                            if (formKey.currentState!.validate() && match) {
                                              FocusScope.of(context).requestFocus(FocusNode());
                                              controller.handleNextButton();
                                            }
                                          },
                                        );
                                      },
                                    )
                                  : const SizedBox();
                            },
                          ),

                          // Step 2: OTP Field and Timer
                          GetBuilder<ForgotPasswordController>(
                            id: controller.stepKey,
                            builder: (controller) {
                              return controller.currentStep == ForgotPasswordStep.verifyOtp
                                  ? Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        20.height,
                                        // OTP TextField
                                        GetBuilder<ForgotPasswordController>(
                                          id: controller.otpValidationKey,
                                          builder: (controller) {
                                            return CustomTextField(
                                              keyboardType: TextInputType.phone,
                                              hintText: "Enter 6-digit OTP",
                                              controller: controller.otpController,
                                              focusNode: controller.otpFocusNode,
                                              cursorColor: AppColors.parentBgColor,
                                              inputFormatters: [
                                                LengthLimitingTextInputFormatter(6),
                                                FilteringTextInputFormatter.digitsOnly
                                              ],
                                              autovalidateMode: controller.autovalidateModeOtp
                                                  ? AutovalidateMode.always
                                                  : AutovalidateMode.onUserInteraction,
                                              onChanged: (value) {
                                               controller.checkOtpValidity();
                                              },
                                              validator: (value) {
                                                String pattern = r'^\d{6}$';
                                                RegExp regExp = RegExp(pattern);
                                                if (value == null || value.isEmpty) {
                                                  return ValidatorErrorMsg.otpIsRequired;
                                                } else if (value.length != 6 || !regExp.hasMatch(value)) {
                                                  return ValidatorErrorMsg.otpValidMessage;
                                                }
                                                return null;
                                              },
                                            );
                                          },
                                        ),
                                        20.height,
                                        // OTP Timer and Resend Button
                                        GetBuilder<ForgotPasswordController>(
                                          id: controller.otpTimerKey,
                                          builder: (controller) {
                                            return Padding(
                                              padding: const EdgeInsets.only(top: 8.0),
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.end,
                                                children: [
                                                  if (controller.remainingSeconds > 0)
                                                    Text(
                                                      "Resend OTP in ${controller.remainingSeconds}s",
                                                      style: AppTextStyle.mediumNormalText.copyWith(
                                                        color: AppColors.textGreyColor,
                                                        fontSize: 14,
                                                      ),
                                                    )
                                                  else
                                                    TextButton(
                                                      onPressed: controller.canResendOtp ? controller.resendOtp : null,
                                                      child: Text(
                                                        "Resend OTP",
                                                        style: AppTextStyle.mediumNormalText.copyWith(
                                                          color: AppColors.parentBgColor,
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.bold,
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

                          // Step 3: New Password and Confirm Password Fields
                          GetBuilder<ForgotPasswordController>(
                            id: controller.stepKey,
                            builder: (controller) {
                              return controller.currentStep == ForgotPasswordStep.resetPassword
                                  ? Column(
                                      children: [
                                        // New Password Field
                                        GetBuilder<ForgotPasswordController>(
                                          id: controller.passwordValidationKey,
                                          builder: (controller) {
                                            return CustomTextField(
                                              hintText: "Enter new password",
                                              keyboardType: TextInputType.text,
                                              controller: controller.newPasswordController,
                                              focusNode: controller.newPasswordFocusNode,  
                                              inputFormatters: [
                                                FilteringTextInputFormatter.allow(RegExp(r'[\S]')),
                                                LengthLimitingTextInputFormatter(17)
                                              ],
                                              isPassword: true,
                                              obscureText: controller.isNewPasswordObscure,
                                              toggleObscureText: controller.toggleNewPasswordVisibility,
                                              autovalidateMode: controller.autovalidateModePassword
                                                  ? AutovalidateMode.always
                                                  : AutovalidateMode.onUserInteraction,
                                              validator: (value) {
                                                String pattern = r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$';
                                                RegExp regExp = RegExp(pattern);

                                                if (value == null || value.isEmpty) {
                                                  return ValidatorErrorMsg.passwordRequired;
                                                } else if (!regExp.hasMatch(value)) {
                                 return "Password must be at least 8 characters with letters,\n numbers & special characters";
                                                }
                                                return null;
                                              },
                                              onChanged: (value) {
                                                // Validation is handled by listener
                                              },
                                            );
                                          },
                                        ),
                                        40.height,
                                        // Confirm Password Field
                                        GetBuilder<ForgotPasswordController>(
                                          id: controller.confirmPasswordValidationKey,
                                          builder: (controller) {
                                            return CustomTextField(
                                              hintText: "Confirm new password",
                                              keyboardType: TextInputType.text,
                                              controller: controller.confirmPasswordController,
                                              focusNode: controller.confirmPasswordFocusNode,
                                              inputFormatters: [
                                                FilteringTextInputFormatter.allow(RegExp(r'[\S]')),
                                                LengthLimitingTextInputFormatter(17)
                                              ],
                                              isPassword: true,
                                              obscureText: controller.isConfirmPasswordObscure,
                                              toggleObscureText: controller.toggleConfirmPasswordVisibility,
                                              autovalidateMode: controller.autovalidateModeConfirmPassword
                                                  ? AutovalidateMode.always
                                                  : AutovalidateMode.onUserInteraction,
                                              validator: (value) {
                                                if (value == null || value.isEmpty) {
                                                  return "Please confirm your password";
                                                } else if (value != controller.newPasswordController.text) {
                                                  return "Passwords do not match";
                                                }
                                                return null;
                                              },
                                              onChanged: (value) {
                                                // Validation is handled by listener
                                              },
                                            );
                                          },
                                        ),
                                      ],
                                    )
                                  : const SizedBox();
                            },
                          ),

                          80.height,
                          
                          // Action Button
                          GetBuilder<ForgotPasswordController>(
                            id: controller.buttonVisibilityKey,
                            builder: (controller) {
                              return controller.showNextButton
                                  ? Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        PrimaryElevatedButton(
                                          label: controller.getCurrentButtonText(),
                                          fontSize: 15,
                                          buttonColor: AppColors.parentBgColor,
                                          iconPath: AppImages.coreArrowRight,
                                          showIcon: true,
                                          onPressed: () {
                                            if (formKey.currentState!.validate()) {
                                              FocusScope.of(context).requestFocus(FocusNode());
                                              controller.handleNextButton();
                                            }
                                          },
                                        ),
                                      ],
                                    )
                                  : const SizedBox();
                            },
                          ),
                          20.height,
                          // Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              InkWell(
                                onTap: () {
                                controller.goBack();
                                },
                                child: GetBuilder<ForgotPasswordController>(
                                  id: controller.stepKey,
                                  builder: (controller) {
                                    return Text(
                                      controller.currentStep == ForgotPasswordStep.sendOtp 
                                          ? "Back to Login" 
                                          : "Back",
                                      style: AppTextStyle.mediumNormalText.copyWith(
                                        color: AppColors.parentBgColor,
                                        fontSize: 16,
                                      ),
                                    );
                                  },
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