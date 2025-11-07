import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/navigation/app_routes.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';

enum ForgotPasswordStep {
  sendOtp,
  verifyOtp,
  resetPassword,
}

class ForgotPasswordController extends GetxController {
  final NetworkService _service = getIt<NetworkService>();

  // Widget rebuild keys
  final String phoneValidationKey = "phoneValidation";
  final String otpValidationKey = "otpValidation";
  final String passwordValidationKey = "passwordValidation";
  final String confirmPasswordValidationKey = "confirmPasswordValidation";
  final String buttonVisibilityKey = "buttonVisibility";
  final String stepKey = "stepKey";
  final String otpTimerKey = "otpTimer";

  // Text Controllers
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // Focus nodes
  final FocusNode phoneFocusNode = FocusNode();
  final FocusNode otpFocusNode = FocusNode();
  final FocusNode newPasswordFocusNode = FocusNode();
  final FocusNode confirmPasswordFocusNode = FocusNode();

  // State variables
  var currentStep = ForgotPasswordStep.sendOtp;
  var isPhoneValid = false;
  var isOtpValid = false;
  var isNewPasswordValid = false;
  var isConfirmPasswordValid = false;
  var showNextButton = false;
  var autovalidateMode = false;
  var autovalidateModeOtp = false;
  var autovalidateModePassword = false;
  var autovalidateModeConfirmPassword = false;

  // Password visibility
  var isNewPasswordObscure = true;
  var isConfirmPasswordObscure = true;

  // OTP Timer
  Timer? _otpTimer;
  int remainingSeconds = 30;
  bool canResendOtp = false;

  // Reset token from verify OTP API
  String? resetToken;

  // Focus tracking
  bool hasUnfocusedAfterPhone = false;
  bool hasUnfocusedAfterOtp = false;

  @override
  void onInit() {
    super.onInit();
    // Add listeners
    phoneController.addListener(checkPhoneValidity);
    otpController.addListener(_checkOtpValidity);
    newPasswordController.addListener(_checkPasswordValidity);
    confirmPasswordController.addListener(_checkConfirmPasswordValidity);
  }

  @override
  void onClose() {
    _otpTimer?.cancel();
    phoneController.dispose();
    otpController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    phoneFocusNode.dispose();
    otpFocusNode.dispose();
    newPasswordFocusNode.dispose();
    confirmPasswordFocusNode.dispose();
    super.onClose();
  }

  void checkPhoneValidity() {
    final String phone = phoneController.text;
    final RegExp regExp = RegExp(r'^[6-9]\d{9}([+-]\d+)?$');
    isPhoneValid = regExp.hasMatch(phone);
    showNextButton = isPhoneValid && currentStep == ForgotPasswordStep.sendOtp;

    String digitsOnly = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length == 10 && !hasUnfocusedAfterPhone && phoneFocusNode.hasFocus) {
      hasUnfocusedAfterPhone = true;
      FocusScope.of(LocalStorageKeyStrings.appNavKey.currentContext!).unfocus();
    } else if (digitsOnly.length < 10 && hasUnfocusedAfterPhone) {
      hasUnfocusedAfterPhone = false;
    }

    update([phoneValidationKey, buttonVisibilityKey]);
  }

  // OTP validation
  void _checkOtpValidity() {
    final String otp = otpController.text;
    final RegExp regExp = RegExp(r'^\d{6}$');
    isOtpValid = regExp.hasMatch(otp);
    showNextButton = isOtpValid && currentStep == ForgotPasswordStep.verifyOtp;

    if (otp.length == 6 && !hasUnfocusedAfterOtp && otpFocusNode.hasFocus) {
      hasUnfocusedAfterOtp = true;
      FocusScope.of(LocalStorageKeyStrings.appNavKey.currentContext!).unfocus();
    } else if (otp.length < 6 && hasUnfocusedAfterOtp) {
      hasUnfocusedAfterOtp = false;
    }

    update([otpValidationKey, buttonVisibilityKey]);
  }
  void checkOtpValidity() {
    _checkOtpValidity();
  }

  // Password validation
  void _checkPasswordValidity() {
    final String password = newPasswordController.text;
    isNewPasswordValid = _isValidPassword(password);
    _checkAllPasswordFields();
    update([passwordValidationKey]);
  }

  // Confirm password validation
  void _checkConfirmPasswordValidity() {
    final String confirmPassword = confirmPasswordController.text;
    isConfirmPasswordValid = _isValidPassword(confirmPassword) &&
        confirmPassword == newPasswordController.text;
    _checkAllPasswordFields();
    update([confirmPasswordValidationKey]);
  }

  void _checkAllPasswordFields() {
    showNextButton = isNewPasswordValid &&
        isConfirmPasswordValid &&
        currentStep == ForgotPasswordStep.resetPassword;
    update([buttonVisibilityKey]);
  }

  bool _isValidPassword(String password) {
    String pattern =
        r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$';
    RegExp regExp = RegExp(pattern);
    return regExp.hasMatch(password);
  }


  // Toggle password visibility
  void toggleNewPasswordVisibility() {
    isNewPasswordObscure = !isNewPasswordObscure;
    update([passwordValidationKey]);
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordObscure = !isConfirmPasswordObscure;
    update([confirmPasswordValidationKey]);
  }

  // OTP Timer methods
  void startOtpTimer() {
    remainingSeconds = 30;
    canResendOtp = false;
    _otpTimer?.cancel();
    update([otpTimerKey]);

    _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      remainingSeconds--;
      update([otpTimerKey]);

      if (remainingSeconds <= 0) {
        canResendOtp = true;
        _otpTimer?.cancel();
        update([otpTimerKey]);
      }
    });
  }

  void resendOtp() {
    if (phoneController.text.isEmpty) {
      ToastServices.error("Error", "Phone number is required to resend OTP.");
      return;
    }
    canResendOtp = false;
    remainingSeconds = 30;
    
    otpController.clear();
    isOtpValid = false;
    showNextButton = false;
    hasUnfocusedAfterOtp = false; // Reset focus tracking
    
    update([otpTimerKey, otpValidationKey, buttonVisibilityKey]);
    sendOtp();
  }

  // API Calls

  // Step 1: Send OTP for forgot password
  Future<void> sendOtp() async {
    showLoadingDialog();
    bool otpSentSuccessfully = false;
    try {
      Map<String, dynamic> data = {"phone": phoneController.text};

      // You'll need to add this endpoint to your EndPoint class
      final resp = await _service
          .postRequest(
        EndPoint.sendOtpUrl,
        body: data,
        unauthorizedFallback: true,
      )
          .catchError((e) {
        LoggerService.log("Send OTP Error: $e");
        throw e;
      });

      if (resp != null) {
        currentStep = ForgotPasswordStep.verifyOtp;
        otpController.clear();
        isOtpValid = false;
        showNextButton = false;
        hasUnfocusedAfterOtp = false; // Reset focus tracking
        startOtpTimer();
        otpSentSuccessfully = true;    
        ToastServices.success("Success", "OTP sent successfully.");
      } else {
        ToastServices.error("Error", "Failed to send OTP. Please try again.");
      }
    } catch (e) {
      String errorMessage;
      if (e is DioException) {
        errorMessage =
            e.response?.data?['message']?.toString() ?? "Something went wrong.";
      } else {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      }
      ToastServices.error("Error", errorMessage);
    } finally {
      hideLoadingDialog();
    }
        if (otpSentSuccessfully) {
      Future.microtask(() {
        update([stepKey, buttonVisibilityKey, otpValidationKey, otpTimerKey]);
      });
    }
  }

  // Step 2: Verify OTP for forgot password
  Future<void> verifyOtp() async {
    showLoadingDialog();
    try {
      Map<String, dynamic> data = {
        "phone": phoneController.text,
        "otp": otpController.text
      };

      final resp = await _service
          .postRequest(
        EndPoint.forgotPasswordVerfityOtpUrl,
        body: data,
        unauthorizedFallback: true,
      )
          .catchError((e) {
        LoggerService.log("Verify OTP Error: $e");
        throw e;
      });

      // Check for "reset_token" instead of "token"
      if (resp != null && resp.containsKey('reset_token')) {
        resetToken = resp['reset_token'];
        
        // FIXED: Clear password fields and reset states when moving to reset password step
        newPasswordController.clear();
        confirmPasswordController.clear();
        isNewPasswordValid = false;
        isConfirmPasswordValid = false;
        showNextButton = false;
        
        currentStep = ForgotPasswordStep.resetPassword;
        update([stepKey, passwordValidationKey, confirmPasswordValidationKey, buttonVisibilityKey]);
        ToastServices.success(
            "Success", resp['message'] ?? "OTP verified successfully.");
      } else {
        ToastServices.error("Error", "Invalid OTP. Please try again.");
      }
    } catch (e) {
      String errorMessage;
      if (e is DioException) {
        errorMessage =
            e.response?.data?['error']?.toString() ?? "Something went wrong.";
      } else {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      }
      ToastServices.error("Error", errorMessage);
    } finally {
      hideLoadingDialog();
    }
  }

  // Step 3: Reset password
  Future<void> resetPassword() async {
    if (resetToken == null) {
      ToastServices.error("Error", "Invalid session. Please start again.");
      return;
    }

    showLoadingDialog();
    dynamic resp;
    bool passwordResetSuccess = false;
    
    try {
      Map<String, dynamic> data = {
        "new_password": newPasswordController.text,
        "confirm_password": confirmPasswordController.text,
        "token": resetToken!
      };

      resp = await _service
          .postRequest(
        EndPoint.forgotPasswordResetUrl,
        body: data,
        unauthorizedFallback: true,
      )
          .catchError((e) {
        LoggerService.log("Reset Password Error: $e");
        throw e;
      });

      if (resp != null) {
        ToastServices.success("Success", "Password reset successfully.");
        GetStorage().remove("prefillForgotPhone");
        GetStorage().write("prefillForgotPhoneReadOnly", false);
        GetStorage().write("comingFromForgotPassword", true);
        _resetAllFields();
        passwordResetSuccess = true;
      } else {
        ToastServices.error(
            "Error", "Failed to reset password. Please try again.");
      }
    } catch (e) {
      String errorMessage;
      if (e is DioException) {
        errorMessage =
            e.response?.data?['error']?.toString() ?? "Something went wrong.";
      } else {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      }
      ToastServices.error("Error", errorMessage);
    } finally {
      hideLoadingDialog();
    }
    if (passwordResetSuccess) {
      Future.delayed(const Duration(milliseconds: 500), () {
        LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRoutes.loginFields);
      });
    }
  }

  // Handle next button press based on current step
  void handleNextButton() {
    switch (currentStep) {
      case ForgotPasswordStep.sendOtp:
        if (isPhoneValid) {
          sendOtp();
        } else {
          autovalidateMode = true;
          update([phoneValidationKey]);
        }
        break;
      case ForgotPasswordStep.verifyOtp:
        if (isOtpValid) {
          verifyOtp();
        } else {
          autovalidateModeOtp = true;
          update([otpValidationKey]);
        }
        break;
      case ForgotPasswordStep.resetPassword:
        if (isNewPasswordValid && isConfirmPasswordValid) {
          resetPassword();
        } else {
          if (!isNewPasswordValid) {
            autovalidateModePassword = true;
            update([passwordValidationKey]);
          }
          if (!isConfirmPasswordValid) {
            autovalidateModeConfirmPassword = true;
            update([confirmPasswordValidationKey]);
          }
        }
        break;
    }
  }

  // FIXED: Complete reset method
  void _resetAllFields() {
    phoneController.clear();
    otpController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();
    
    currentStep = ForgotPasswordStep.sendOtp;
    isPhoneValid = false;
    isOtpValid = false;
    isNewPasswordValid = false;
    isConfirmPasswordValid = false;
    showNextButton = false;
    autovalidateMode = false;
    autovalidateModeOtp = false;
    autovalidateModePassword = false;
    autovalidateModeConfirmPassword = false;
    hasUnfocusedAfterPhone = false;
    hasUnfocusedAfterOtp = false;
    resetToken = null;
    
    _otpTimer?.cancel();
    remainingSeconds = 30;
    canResendOtp = false;
    
    update([
      stepKey,
      phoneValidationKey,
      otpValidationKey,
      passwordValidationKey,
      confirmPasswordValidationKey,
      buttonVisibilityKey,
      otpTimerKey
    ]);
  }

  void goBack() {
    FocusScope.of(LocalStorageKeyStrings.appNavKey.currentContext!).unfocus();
    switch (currentStep) {
      case ForgotPasswordStep.sendOtp:
        _resetAllFields();
        GetStorage().remove("prefillForgotPhone");
        GetStorage().write("prefillForgotPhoneReadOnly", false);
        GetStorage().write("comingFromForgotPassword", true);
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
        break;
      case ForgotPasswordStep.verifyOtp:
        currentStep = ForgotPasswordStep.sendOtp;
        otpController.clear();
        isOtpValid = false;
        showNextButton = isPhoneValid;
        autovalidateModeOtp = false;
        hasUnfocusedAfterOtp = false;
        
        _otpTimer?.cancel();
        remainingSeconds = 30;
        canResendOtp = false;
        
        update([stepKey, otpValidationKey, buttonVisibilityKey, otpTimerKey]);
        break;
      case ForgotPasswordStep.resetPassword:
        currentStep = ForgotPasswordStep.verifyOtp;
        newPasswordController.clear();
        confirmPasswordController.clear();
        isNewPasswordValid = false;
        isConfirmPasswordValid = false;
        showNextButton = isOtpValid;
        autovalidateModePassword = false;
        autovalidateModeConfirmPassword = false;
        
        // Restart OTP timer if needed
        if (remainingSeconds <= 0) {
          startOtpTimer();
        }
        
        update([
          stepKey,
          passwordValidationKey,
          confirmPasswordValidationKey,
          buttonVisibilityKey
        ]);
        break;
    }
  }

  // Get current step title
  String getCurrentStepTitle() {
    switch (currentStep) {
      case ForgotPasswordStep.sendOtp:
        return "Forgot Password";
      case ForgotPasswordStep.verifyOtp:
        return "Verify OTP";
      case ForgotPasswordStep.resetPassword:
        return "Reset Password";
    }
  }

  // Get current step subtitle
  String getCurrentStepSubtitle() {
    switch (currentStep) {
      case ForgotPasswordStep.sendOtp:
        return "Enter your phone number to receive OTP";
      case ForgotPasswordStep.verifyOtp:
        return "Enter the 6-digit OTP sent to your phone";
      case ForgotPasswordStep.resetPassword:
        return "Create your new password";
    }
  }

  // Get current button text
  String getCurrentButtonText() {
    switch (currentStep) {
      case ForgotPasswordStep.sendOtp:
        return "Send OTP";
      case ForgotPasswordStep.verifyOtp:
        return "Verify OTP";
      case ForgotPasswordStep.resetPassword:
        return "Save Password";
    }
  }
}