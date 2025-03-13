import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/route_manager.dart';
import 'package:go_router/go_router.dart';

class LoginController extends GetxController {
  // Widget rebuild keys
  final String phoneValidationKey = "phoneValidation";
  final String otpValidationKey = "otpValidation";
  final String buttonVisibilityKey = "buttonVisibility";

  final TextEditingController phoneNumberEditingController =
      TextEditingController();
  final TextEditingController passwordTextEditingController =
      TextEditingController();

  // Add focus nodes for the text fields
  final FocusNode phoneFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();

  var isPhoneValid = false;
  var isOtpValid = false;
  var showLoginButton = false;
  var autovalidateMode = false;
  var autovalidateModeOtp = false;

  @override
  void onInit() {
    super.onInit();
    // Add listeners to detect changes in text fields
    passwordTextEditingController.addListener(_checkOtpValidity);
  }

  @override
  void onClose() {
    // Clean up controllers and focus nodes
    phoneNumberEditingController.dispose();
    passwordTextEditingController.dispose();
    phoneFocusNode.dispose();
    passwordFocusNode.dispose();
    super.onClose();
  }

  void validatePhoneNumber() {
    isPhoneValid = true;
    update([phoneValidationKey]);

    // Reset OTP field when phone number is validated
    passwordTextEditingController.clear();
    isOtpValid = false;
    showLoginButton = false;
    update([otpValidationKey, buttonVisibilityKey]);

    // Request focus on the password field after a short delay
    // to ensure the widget is built
    Future.delayed(const Duration(milliseconds: 100), () {
      passwordFocusNode.requestFocus();
    });
  }

  void _checkOtpValidity() {
    if (isPhoneValid) {
      // Check if OTP is 6 digits
      final String otp = passwordTextEditingController.text;
      final RegExp regExp = RegExp(r'^\d{6}$');

      isOtpValid = regExp.hasMatch(otp);
      showLoginButton = isOtpValid;

      update([otpValidationKey, buttonVisibilityKey]);
    }
  }

var isObscure = true; // Password visibility toggle variable

  void togglePasswordVisibility() {
    isObscure = !isObscure;
    update([otpValidationKey]); 
  }


  void submitForm() {
    if (isPhoneValid && isOtpValid) {
      debugPrint("Phone Number: ${phoneNumberEditingController.text}");
      debugPrint("Password: ${passwordTextEditingController.text}");
      GetStorage().write(LocalStorageKeyStrings.isLogin, true);
      LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRouter.group);
    } else {
      if (!isPhoneValid) {
        autovalidateMode = true;
        update([phoneValidationKey]);
      }

      if (isPhoneValid && !isOtpValid) {
        autovalidateModeOtp = true;
        update([otpValidationKey]);
      }

      debugPrint("Please enter valid details.");
    }
  }
}
