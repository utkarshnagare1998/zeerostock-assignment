import 'dart:async'; // Add this import
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../group/controller/group_controller.dart';
import './group_helper.dart';
import '../../profile/repo/profile_repo.dart';
import '../../../utils/auth_storage_helper.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/constants/regex_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/mic/device_helper.dart';
import '../../../utils/navigation/app_routes.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/notification_service/notification_service.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/login_response.dart';
import '../repo/login_repo.dart';
import 'captcha_controller.dart';

class LoginController extends GetxController {
  final LoginRepo _loginRepo = LoginRepo();

  final NetworkService _service = getIt<NetworkService>();

  // Widget rebuild keys
  final String phoneValidationKey = "phoneValidation";
  final String otpValidationKey = "otpValidation";
  final String buttonVisibilityKey = "buttonVisibility";
  final String emailPassVisibilityKey = "emailPassVisibility";
  final String emailValidationKey = "emailValidation";
  final String passValidationKey = "passValidation";
  final String otpTimerKey = "otpTimer"; // Add this key for timer updates
  bool hasUnfocusedAfterOtp = false;
  bool hasUnfocusedAfterPhone = false;

  final TextEditingController phoneNumberEditingController =
      TextEditingController();
  final TextEditingController passwordTextEditingController =
      TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passTextEditingController =
      TextEditingController();

  // Add focus nodes for the text fields
  FocusNode phoneFocusNode = FocusNode();
  FocusNode passwordFocusNode = FocusNode();
  FocusNode emailFocusNode = FocusNode();

  var isPhoneValid = false;
  var isOtpValid = false;
  var showLoginButton = false;
  var autovalidateMode = false;
  var autovalidateModeOtp = false;
  var isEmailValid = false;
  var isPassValid = false;
  var proceedToPassword = false;
  final captchaController = Get.put(CaptchaController());
  String _previousEmail = '';
  // For OTP timer
  Timer? _otpTimer;
  int remainingSeconds = 30;
  bool canResendOtp = false;

  // Enhanced email validation properties
  static const List<String> allowedDomainSuffixes = [
    ".com", ".org.in", ".gov.in", ".co.in", ".net", ".edu.in", ".net.in"
  ];

  static const String specialChars = "@._+";
  static final RegExp allowedCharsRegex = RegExp(r'^[a-zA-Z0-9@._+]*$');

  @override
  void onInit() {
    super.onInit();
    // Add listeners to detect changes in text fields
    passwordTextEditingController.addListener(checkOtpValidity);

    // Email/Password listeners
    emailController.addListener(_checkEmailPasswordValidity);
    passTextEditingController.addListener(_checkEmailPasswordValidity);

    checkEmailPass();
  }

  @override
  void onClose() {
    // Clean up controllers and focus nodes
    _otpTimer?.cancel(); // Cancel timer
    phoneNumberEditingController.dispose();
    passwordTextEditingController.dispose();
    phoneFocusNode.dispose();
    passwordFocusNode.dispose();
    super.onClose();
  }

  // FIXED: Complete reset method for phone/OTP flow
  void resetPhoneOtp() {
    phoneNumberEditingController.clear();
    passwordTextEditingController.clear();

    isPhoneValid = false;
    isOtpValid = false;
    showLoginButton = false;
    autovalidateMode = false;
    autovalidateModeOtp = false;
    hasUnfocusedAfterOtp = false;
    hasUnfocusedAfterPhone = false;

    _otpTimer?.cancel();
    remainingSeconds = 30;
    canResendOtp = false;

    captchaController.reset();
    update([phoneValidationKey, otpValidationKey, buttonVisibilityKey, otpTimerKey]);
  }

  void resetEmailPassword() {
    emailController.clear();
    passTextEditingController.clear();

    // Reset all state variables
    isEmailValid = false;
    proceedToPassword = false;
    showLoginButton = false;

    if (passwordFocusNode.hasFocus) {
      passwordFocusNode.unfocus();
    }
    passwordFocusNode = FocusNode(); // Create a new instance
    emailFocusNode = FocusNode();

    captchaController.reset();
    update([emailValidationKey, emailPassVisibilityKey, passValidationKey]);
  }

  TextEditingValue processEmailInput(TextEditingValue oldValue, TextEditingValue newValue) {
    String value = newValue.text;
    int cursorPosition = newValue.selection.baseOffset;

    // Check if all characters are allowed
    if (!allowedCharsRegex.hasMatch(value)) {
      return oldValue; // Return previous value if invalid chars
    }

    // Don't allow special characters at the beginning
    if (value.length == 1 && RegExp(r'^[.@_+]').hasMatch(value)) {
      return const TextEditingValue(
        text: "",
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    // Check for consecutive special characters
    if (value.length >= 2) {
      String lastChar = value[value.length - 1];
      String secondLastChar = value[value.length - 2];

      if (specialChars.contains(lastChar) && specialChars.contains(secondLastChar)) {
        return oldValue; // Return previous value
      }
    }

    String processedValue = value;
    int adjustedCursorPosition = cursorPosition;

    // Handle domain suffix truncation
    for (String suffix in allowedDomainSuffixes) {
      int index = processedValue.indexOf(suffix);
      if (index != -1 && processedValue.length > index + suffix.length) {
        String truncatedValue = processedValue.substring(0, index + suffix.length);

        // Adjust cursor position if it was beyond the truncation point
        if (cursorPosition > truncatedValue.length) {
          adjustedCursorPosition = truncatedValue.length;
        }

        processedValue = truncatedValue;
        break;
      }
    }

    // Ensure cursor position is within bounds
    adjustedCursorPosition = adjustedCursorPosition.clamp(0, processedValue.length);

    return TextEditingValue(
      text: processedValue,
      selection: TextSelection.collapsed(offset: adjustedCursorPosition),
    );
  }

  // Enhanced email validation
  bool isValidEmail(String email) {
    String trimmedEmail = email.trim();

    if (trimmedEmail.isEmpty) return false;

    // Basic regex validation
    if (!RegexStrings.emailRegEx.hasMatch(trimmedEmail)) return false;

    // Additional validation rules
    // Must contain @ symbol
    if (!trimmedEmail.contains('@')) return false;

    // Must have at least one character before @
    if (trimmedEmail.startsWith('@')) return false;

    // Must have domain after @
    List<String> parts = trimmedEmail.split('@');
    if (parts.length != 2 || parts[0].isEmpty || parts[1].isEmpty) return false;

    // Domain must contain at least one dot
    if (!parts[1].contains('.')) return false;

   
    // bool hasValidSuffix = false;
    // for (String suffix in allowedDomainSuffixes) {
    //   if (trimmedEmail.toLowerCase().endsWith(suffix.toLowerCase())) {
    //     hasValidSuffix = true;
    //     break;
    //   }
    // }
    return true;
  }

  // Handle email input change with validation
  void onEmailChanged(String value) {
    // Just trigger validation - do not hide/reset password field on email change
    checkEmailPass();
  }

  // OTP Timer methods
  void startOtpTimer() {
    // Reset values
    remainingSeconds = 30;
    canResendOtp = false;
    // Cancel any existing timer
    _otpTimer?.cancel();
    // Force UI update to show initial timer state
    update([otpTimerKey]);
    // Start a new timer
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      // Decrease the counter
      remainingSeconds--;
      // Force update UI with each second
      update([otpTimerKey]);
      // Check if timer completed
      if (remainingSeconds <= 0) {
        // Timer complete, enable resend button
        canResendOtp = true;
        _otpTimer?.cancel();
        // Update UI one final time
        update([otpTimerKey]);
      }
    });
  }

  // Handle OTP resend
  void resendOtp() {
    // Reset timer values
    canResendOtp = false;
    remainingSeconds = 30;
    passwordTextEditingController.clear();
    isOtpValid = false;
    showLoginButton = false;
    // Update UI to show initial timer state
    update([otpTimerKey, otpValidationKey, buttonVisibilityKey]);
    // Send OTP again
    sendOtp();
    // Note: sendOtp() will call startOtpTimer() internally
  }

  void validatePhoneNumber() {
    // Reset OTP field when phone number is validated
    sendOtp();
    // Request focus on the password field after a short delay
    // to ensure the widget is built
  }

  void checkOtpValidity() {
    if (isPhoneValid) {
      final String otp = passwordTextEditingController.text;
      final RegExp regExp = RegExp(r'^\d{6}$');
      isOtpValid = regExp.hasMatch(otp);
      showLoginButton = isOtpValid;
      if (otp.length == 6 &&
          !hasUnfocusedAfterOtp &&
          passwordFocusNode.hasFocus) {
        hasUnfocusedAfterOtp = true;
        FocusScope.of(LocalStorageKeyStrings.appNavKey.currentContext!)
            .unfocus();
      } else if (otp.length < 6 && hasUnfocusedAfterOtp) {
        hasUnfocusedAfterOtp = false;
      }
      update([otpValidationKey, buttonVisibilityKey]);
    }
  }

  var isObscure = true;

  void togglePasswordVisibility() {
    isObscure = !isObscure;
    update([otpValidationKey]);
  }

  void submitForm() {
    FocusManager.instance.primaryFocus?.unfocus();
    SystemChannels.textInput.invokeMethod('TextInput.hide');
    if (isPhoneValid && isOtpValid) {
      LoggerService.log("Phone Number: ${phoneNumberEditingController.text}");
      LoggerService.log("Password: ${passwordTextEditingController.text}");
      verifyOtp();
    } else {
      if (!isPhoneValid) {
        autovalidateMode = true;
        update([phoneValidationKey]);
      }

      if (isPhoneValid && !isOtpValid) {
        autovalidateModeOtp = true;
        update([otpValidationKey]);
      }

      LoggerService.log("Please enter valid details.");
    }
  }

  // Send OTP API Call - Modified to start timer
  Future<void> sendOtp() async {
    final String enteredPhone = phoneNumberEditingController.text.trim();
    showLoadingDialog();
    try {
      final checkResult = await checkPasswordExists(enteredPhone);

      if (checkResult["success"] == false) {
        ToastServices.error("Error", checkResult["message"]);
        return;
      }
      if (checkResult["exists"] == false && checkResult["message"] != "User not found.") {
        GetStorage().write("prefillForgotPhone", enteredPhone);
        GetStorage().write("prefillForgotPhoneReadOnly", false);
        Future.delayed(const Duration(milliseconds: 50), () {
          LocalStorageKeyStrings.appNavKey.currentContext?.push(
            AppRoutes.forgotPasswordScreen,
            extra: {'isSet': 'Set Password'},
          );
        });
        return;
      }

      Map<String, dynamic> data = {"phone": phoneNumberEditingController.text};
      await _loginRepo.sendOtp(data: data);

      // FIXED: Clear OTP field and reset states properly
      passwordTextEditingController.clear();
      isPhoneValid = true;
      isOtpValid = false;
      showLoginButton = false;
      hasUnfocusedAfterOtp = false; // Reset focus tracking

      update([phoneValidationKey, otpValidationKey, buttonVisibilityKey]);
      startOtpTimer();

      ToastServices.success("Success", "OTP sent successfully.");
    } catch (e) {
      String errorMessage = e.toString().replaceFirst('Exception: ', '');
      ToastServices.error("Error", errorMessage);
    } finally {
      hideLoadingDialog();
    }
  }

  Future<void> verifyOtp() async {
    FocusManager.instance.primaryFocus?.unfocus();
    SystemChannels.textInput.invokeMethod('TextInput.hide');
    String? deviceId = await DeviceHelper().getDeviceId();
    showLoadingDialog();
    bool loaderDismissed = false;
    try {
      Map<String, dynamic> data = {
        "phone": phoneNumberEditingController.text,
        "otp": passwordTextEditingController.text,
        "device_id": deviceId ?? ""
      };

      if (captchaController.captchaToken != null) {
        data["captchaToken"] = captchaController.captchaToken;
      }

      final resp = await _service.postRequest(
        EndPoint.verifyOtpUrl,
        body: data,
        unauthorizedFallback: true,
      );

      if (resp != null && resp is Map<String, dynamic>) {
        if (resp["captchaRequired"] == true || 
            (resp["message"]?.toString().toLowerCase().contains("captcha") ?? false) ||
            (resp["error"]?.toString().toLowerCase().contains("captcha") ?? false)) {
          final String msg = resp["message"] ?? resp["error"] ?? "Captcha Required.";
          captchaController.reset();          
          ToastServices.error("Error", msg);
          hideLoadingDialog();
          loaderDismissed = true;
          if (!msg.toLowerCase().contains("otp") && !msg.toLowerCase().contains("invalid")) {
            await Future.delayed(const Duration(milliseconds: 600));
            captchaController.showCaptchaDialog(
              context: LocalStorageKeyStrings.appNavKey.currentContext!,
              onCompleted: (_) => verifyOtp(),
            );
          }
          return;
        }

        ToastServices.success("Success", "User logged in successfully!.");
        final LoginResponse loginResponse = LoginResponse.fromJson(resp);
        AuthStorageHelper.saveTokenPreferences(loginResponse);

        // After successful login, check available groups
        await _handleGroupSelectionFlow();

        resetPhoneOtp();
        captchaController.reset();
        deviceId = null;
      } else {
        ToastServices.error("Error", "Invalid Phone or OTP. Please try again.");
      }
    } on DioException catch (dioError) {
      final errorData = dioError.response?.data;

      if (errorData != null &&
          errorData is Map &&
          (errorData['captchaRequired'] == true ||
              (errorData['error']?.toString().toLowerCase().contains("captcha") ?? false) ||
              (errorData['message']?.toString().toLowerCase().contains("captcha") ?? false))) {
        final String msg = errorData['message'] ?? errorData['error'] ?? "Captcha Required.";
        
        captchaController.reset();
        
        ToastServices.error("Error", msg);
        hideLoadingDialog();
        loaderDismissed = true;
        if (!msg.toLowerCase().contains("otp") && !msg.toLowerCase().contains("invalid")) {
          await Future.delayed(const Duration(milliseconds: 600));
          captchaController.showCaptchaDialog(
            context: LocalStorageKeyStrings.appNavKey.currentContext!,
            onCompleted: (_) => verifyOtp(),
          );
        }
        return;
      }

      final errorMessage = errorData?['error'] ?? errorData?['message'] ?? dioError.message ?? "Something went wrong. Please try again.";
      ToastServices.error("Error", errorMessage);
    } catch (e) {
      LoggerService.log("Error verifying OTP: $e");
      String errorStr = e.toString().toLowerCase();
      if (errorStr.contains("captcha")) {
         captchaController.reset();
         hideLoadingDialog();
         loaderDismissed = true;
         await Future.delayed(const Duration(milliseconds: 600));
         captchaController.showCaptchaDialog(
            context: LocalStorageKeyStrings.appNavKey.currentContext!,
            onCompleted: (_) => verifyOtp(),
          );
          return;
      }
      ToastServices.error("Error", e.toString().replaceFirst("Exception: ", ""));
    } finally {
      if (!loaderDismissed) hideLoadingDialog();
    }
  }
Future<void> updateUserAvailabilityOnLogin({
  required String clientId,
  required String userId,
  required int availability,
}) async {
  try {
    final ProfileRepo profileRepo = ProfileRepo();
    
    final Map<String, dynamic> payload = await DeviceHelper().generateAvailabilityPayload(
      userId,
      availability,
    );
    
    final bool success = await profileRepo.userAvailability(clientId, userId, payload);
    
    if (success) {
      LoggerService.log(" User availability updated successfully to ${availability == 1 ? 'AVAILABLE' : 'OFFLINE'}");
    } else {
      LoggerService.log(" Failed to update user availability - API returned false");
    }
  } catch (e) {
    LoggerService.log(" Error updating user availability: $e");
    rethrow;
  }
}

  Future<void> _handleGroupSelectionFlow() async {
    try {
      // Get groups data using the same method as GroupScreen
      final groupController = GroupController();
      await groupController.getAllGroupData();

      final clients = groupController.groupDataResponse?.clients;

      if (clients == null || clients.isEmpty) {
        ToastServices.error("Error", "No groups assigned to your account.");
        return;
      }

      final validClients = clients
          .where((client) =>
              client.orgnDetails != null &&
              client.orgnDetails!.isNotEmpty &&
              client.orgnDetails!.first.orgnName != null &&
              client.orgnDetails!.first.orgnName!.isNotEmpty)
          .toList();

      if (validClients.isEmpty) {
        ToastServices.error("Error", "No valid organizations found.");
        return;
      }


      GroupHelper.saveUserGroups(validClients);
    final userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
    final firstClientId = validClients.first.id;
    
    if (firstClientId != null && userId.isNotEmpty) {
      
      try {
        await updateUserAvailabilityOnLogin(
          clientId: firstClientId,
          userId: userId,
          availability: 1, 
        );
      } catch (e) {
      }
    } else {
    }


      if (validClients.length == 1) {
        final group = validClients.first;
        final orgnDetails = group.orgnDetails!.first;
        await _autoSelectSingleGroup(group, orgnDetails);
      } else {
        LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRoutes.group);
      }
    } catch (e) {
      LoggerService.log("Error in group selection flow: $e");
      LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRoutes.group);
    }
  }

Future<void> _autoSelectSingleGroup(dynamic group, dynamic orgnDetails, {bool skipAvailabilityCall = false}) async {
    try {
      showLoadingDialog();

      final ProfileRepo profileRepo = ProfileRepo();
    final BottomNavBarController bottomNavBarController = Get.find<BottomNavBarController>();
    final GroupController controller= GroupController();
    final NotificationService notificationService = NotificationService();

      final String? clientId = group.id;
    final userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();

      final response = await profileRepo.getProfileUserData(clientId: clientId);
      await profileRepo.getAdmissionUserData(
        clientId: clientId,
        userId: userId,
      );

      if (response != null) {
        bottomNavBarController.handleGroupSwitch();

        GetStorage().write(LocalStorageKeyStrings.clientId, clientId);
      GetStorage().write(LocalStorageKeyStrings.clientName, orgnDetails.orgnName);
        GetStorage().write(LocalStorageKeyStrings.isLogin, true);

        await bottomNavBarController.fetchBottomNavData();

        await bottomNavBarController.refreshAllControllers();
        String? token = await notificationService.getDeviceToken();
        await controller.saveFirebaseToken(token ?? "");
        // Save selected group for future reference
        GroupHelper.saveSelectedGroup(group);

        hideLoadingDialog(); 
        if (!skipAvailabilityCall && clientId != null) {
          await updateUserAvailabilityOnLogin(
            clientId: clientId,
            userId: userId,
            availability: 1,
          );
        } else {
        }
        LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRoutes.dashboardScreen);
      } else {
        hideLoadingDialog();
      ToastServices.error("Error", "Something went wrong, please try again later!");
      }
    } catch (e) {
      hideLoadingDialog();
      LoggerService.log("Error auto-selecting group: $e");
      ToastServices.error("Error", "An unexpected error occurred.");
      // Fallback to group screen
      LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRoutes.group);
    }
  }

  bool isValidPassword(String password) {
    return (password.trim().isNotEmpty && password.trim().length >= 1);
  }

  bool isValidPhone(String value) {
    final String trimmed = value.trim();
    return RegExp(r'^[6-9]\d{9}(\+\d{1,3})?$').hasMatch(trimmed);
  }

  bool isValidLoginIdentifier(String value) {
    return isValidEmail(value) || isValidPhone(value);
  }

  bool isLoginValidated() {
    final String identifier = emailController.text;
    final String pass = passTextEditingController.text;
    return isValidLoginIdentifier(identifier) && isValidPassword(pass);
  }

  void emailValidation() {
    update([emailValidationKey]);
  }

  void submitEmailPassForm() async {
    FocusManager.instance.primaryFocus?.unfocus();
    SystemChannels.textInput.invokeMethod('TextInput.hide');
    final String identifier = emailController.text.trim();

    final checkResult = await checkPasswordExists(identifier);

    if (checkResult["success"] == false) {
      ToastServices.error("Error", checkResult["message"]);
      return;
    }

    if (checkResult["exists"] == false && checkResult["message"] != "User not found.") {
      if (isValidPhone(identifier)) {
        GetStorage().write("prefillForgotPhone", identifier);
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

    if (isEmailValid && isPassValid) {
      LoggerService.log("Identifier: ${emailController.text}");
      LoggerService.log("Password: ${passTextEditingController.text}");
      if (isValidPhone(identifier)) {
        await verifyPhonePasswordLogin();
      } else {
        verifyEmailPassword();
      }
    } else {
      if (!isEmailValid) {
        autovalidateMode = true;
        update([emailValidationKey]);
      }
      if (isEmailValid && !isPassValid) {
        autovalidateMode = true;
        update([passValidationKey]);
      }
      LoggerService.log("Please enter valid email and password.");
    }
  }

 void verifyEmailPassword() async {
    FocusManager.instance.primaryFocus?.unfocus();
    SystemChannels.textInput.invokeMethod('TextInput.hide');
  String? deviceId = await DeviceHelper().getDeviceId();
  showLoadingDialog();
    bool loaderDismissed = false;
  try {
    final checkResult = await checkPasswordExists(emailController.text.trim());

    if (checkResult["success"] == false) {
      ToastServices.error("Error", checkResult["message"]);
      return;
    }

    if (checkResult["exists"] == false && checkResult["message"] != "User not found.") {
      final String identifier = emailController.text.trim();
      if (isValidPhone(identifier)) {
        GetStorage().write("prefillForgotPhone", identifier);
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

    Map<String, dynamic> data = {
      "email": emailController.text.trim(),
      "password": passTextEditingController.text.trim(),
      "device_id": deviceId ?? ""
    };

      if (captchaController.captchaToken != null) {
        data["captchaToken"] = captchaController.captchaToken;
      }

    final resp = await _service.postRequest(
      EndPoint.loginUrl,
      body: data,
      unauthorizedFallback: true,
    );

    if (resp != null &&
        resp is Map<String, dynamic> &&
          (resp["captchaRequired"] == true || resp["message"] == "captchaToken required")) {
        final String msg = resp["message"] ?? "Captcha verification required.";
        captchaController.reset(); 
        
        ToastServices.error("Error", msg);
        hideLoadingDialog();
        loaderDismissed = true;
        if (!msg.toLowerCase().contains("password") && !msg.toLowerCase().contains("invalid")) {
          await Future.delayed(const Duration(milliseconds: 600));
          captchaController.showCaptchaDialog(
            context: LocalStorageKeyStrings.appNavKey.currentContext!,
            onCompleted: (_) => verifyEmailPassword(),
          );
        }
        return;
      }

      if (resp != null && resp is Map<String, dynamic> && resp.containsKey("access_token")) {
        final LoginResponse loginResponse = LoginResponse.fromJson(resp);
        AuthStorageHelper.saveTokenPreferences(loginResponse);
        GetStorage().write(LocalStorageKeyStrings.isLogin, true);

      ToastServices.success("Success", "User logged in successfully!.");

      await _handleGroupSelectionFlow();

      resetEmailPassword();
        captchaController.reset();
    } else {
      ToastServices.error(
        "Error",
        resp?["message"] ?? "Invalid email or password. Please try again.",
      );
    }
    } on DioException catch (dioError) {
      final errorData = dioError.response?.data;
      if (errorData != null &&
          errorData is Map &&
          (errorData['captchaRequired'] == true ||
              (errorData['error']?.toString().toLowerCase().contains("captcha") ?? false) ||
              (errorData['message']?.toString().toLowerCase().contains("captcha") ?? false))) {
        final String msg = errorData['message'] ?? errorData['error'] ?? "Captcha verification required.";
        captchaController.reset();       
        ToastServices.error("Error", msg);
        hideLoadingDialog();
        loaderDismissed = true;
if (!msg.toLowerCase().contains("password") && !msg.toLowerCase().contains("invalid")) {
          await Future.delayed(const Duration(milliseconds: 600));
          captchaController.showCaptchaDialog(
            context: LocalStorageKeyStrings.appNavKey.currentContext!,
            onCompleted: (_) => verifyEmailPassword(),
          );
        }
        return;
      }
      final errorMessage = errorData?['error'] ?? errorData?['message'] ?? dioError.message ?? "Something went wrong. Please try again.";

      ToastServices.error("Error", errorMessage);
    } catch (err) {
      log("Error verifying email/password: $err");
      String errorStr = err.toString().toLowerCase();
      if (errorStr.contains("captcha")) {
         captchaController.reset();
         hideLoadingDialog();
         loaderDismissed = true;
         await Future.delayed(const Duration(milliseconds: 600));
         captchaController.showCaptchaDialog(
            context: LocalStorageKeyStrings.appNavKey.currentContext!,
            onCompleted: (_) => verifyEmailPassword(),
          );
          return;
      }
      ToastServices.error("Error", err.toString().replaceFirst("Exception: ", ""));
    } finally {
      if (!loaderDismissed) hideLoadingDialog();
  }
}

  void checkEmailPass() {
    String email = emailController.text.trim();
    String pass = passTextEditingController.text.trim();

    isEmailValid = isValidLoginIdentifier(email);
    isPassValid = isValidPassword(pass);
    // Only show login button if both email and password are valid
    showLoginButton = isEmailValid && isPassValid;

    update([emailValidationKey, passValidationKey, emailPassVisibilityKey]);
  }

  void _checkEmailPasswordValidity() {
    final String email = emailController.text.trim();
    final String pass = passTextEditingController.text.trim();

    isEmailValid = isValidLoginIdentifier(email);
    isPassValid = isValidPassword(pass);
    if (_previousEmail != email) {
      _previousEmail = email;
    }
    showLoginButton = isEmailValid && isPassValid;

    update([emailPassVisibilityKey]);
  }

  Future<void> verifyPhonePasswordLogin() async {
    FocusManager.instance.primaryFocus?.unfocus();
    SystemChannels.textInput.invokeMethod('TextInput.hide');
    showLoadingDialog();
    bool loaderDismissed = false;
    try {
      final Map<String, dynamic> data = {
        "phone": emailController.text.trim(),
        "password": passTextEditingController.text.trim(),
      };

      if (captchaController.captchaToken != null) {
        data["captchaToken"] = captchaController.captchaToken;
      }

      final resp = await _service.postRequest(
        EndPoint.verifyOtpUrl,
        body: data,
        unauthorizedFallback: true,
      );

      if (resp != null &&
          resp is Map<String, dynamic> &&
          (resp["captchaRequired"] == true || 
           (resp["message"]?.toString().toLowerCase().contains("captcha") ?? false) ||
           (resp["error"]?.toString().toLowerCase().contains("captcha") ?? false))) {
        final String msg = resp["message"] ?? resp["error"] ?? "Captcha Required.";
  captchaController.reset(); 
        
        ToastServices.error("Error", msg);
        hideLoadingDialog();
        loaderDismissed = true;
if (!msg.toLowerCase().contains("password") && !msg.toLowerCase().contains("invalid")) {
          await Future.delayed(const Duration(milliseconds: 600));
          captchaController.showCaptchaDialog(
            context: LocalStorageKeyStrings.appNavKey.currentContext!,
            onCompleted: (_) => verifyPhonePasswordLogin(),
          );
        }
        return;
      }
      if (resp != null && resp is Map<String, dynamic> && resp.containsKey("access_token")) {
        final LoginResponse loginResponse = LoginResponse.fromJson(resp);
        AuthStorageHelper.saveTokenPreferences(loginResponse);
        GetStorage().write(LocalStorageKeyStrings.isLogin, true);

        ToastServices.success("Success", "User logged in successfully!.");

        await _handleGroupSelectionFlow();

        resetEmailPassword();
        captchaController.reset();
      } else {
        ToastServices.error(
          "Error",
          resp?['message'] ?? "Invalid phone or password. Please try again.",
        );
      }
    } on DioException catch (dioError) {
      final errorData = dioError.response?.data;
      if (errorData != null &&
          errorData is Map &&
          (errorData['captchaRequired'] == true ||
              (errorData['error']?.toString().toLowerCase().contains("captcha") ?? false) ||
              (errorData['message']?.toString().toLowerCase().contains("captcha") ?? false))) {
        final String msg = errorData['message'] ?? errorData['error'] ?? "Captcha verification required.";
        
        captchaController.reset();
        
        ToastServices.error("Error", msg);
        hideLoadingDialog();
        loaderDismissed = true;
 if (!msg.toLowerCase().contains("password") && !msg.toLowerCase().contains("invalid")) {
          await Future.delayed(const Duration(milliseconds: 600));
          captchaController.showCaptchaDialog(
            context: LocalStorageKeyStrings.appNavKey.currentContext!,
            onCompleted: (_) => verifyPhonePasswordLogin(),
          );
        }
        return;
      }
      final errorMessage = errorData?['error'] ?? errorData?['message'] ?? dioError.message ?? "Something went wrong. Please try again.";
      ToastServices.error("Error", errorMessage);
    } catch (err) {
      log("Error verifying phone/password: $err");
      String errorStr = err.toString().toLowerCase();
      if (errorStr.contains("captcha")) {
         captchaController.reset();
         hideLoadingDialog();
         loaderDismissed = true;
         await Future.delayed(const Duration(milliseconds: 600));
         captchaController.showCaptchaDialog(
            context: LocalStorageKeyStrings.appNavKey.currentContext!,
            onCompleted: (_) => verifyPhonePasswordLogin(),
          );
          return;
      }
      ToastServices.error("Error", err.toString().replaceFirst("Exception: ", ""));
    } finally {
      if (!loaderDismissed) hideLoadingDialog();
    }
  }

  var isPasswordObscure = true;
  void togglePassVisibility() {
    isPasswordObscure = !isPasswordObscure;
    update([passValidationKey]);
  }

  void enablePasswordFieldAfterArrow() {
    proceedToPassword = true;
    checkEmailPass();
    update([emailValidationKey, emailPassVisibilityKey, passValidationKey]);
  }

  Future<Map<String, dynamic>> checkPasswordExists(String username) async {
    try {
      final Map<String, dynamic> data = {"username": username};
      final resp = await _service.postRequest(
        EndPoint.passwordCheckpasswordUrl,
        body: data,
        unauthorizedFallback: true,
      );

      if (resp != null) {
        return {
          "success": true,
          "exists": resp['passwordExists'] ?? false,
          "message": resp['message'] ?? "No message from server",
        };
      } else {
        return {
          "success": false,
          "exists": false,
          "message": "Unable to verify user. Please try again.",
        };
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError) {
        return {
          "success": false,
          "exists": false,
          "message": "Network connection error. Please check your internet connection.",
        };
      }
      if (e.response != null && e.response?.data is Map<String, dynamic>) {
        final respData = e.response?.data as Map<String, dynamic>;
        return {
          "success": true,
          "exists": respData['passwordExists'] ?? false,
          "message": respData['message'] ?? "No message from server",
        };
      }
      return {
        "success": false,
        "exists": false,
        "message": "Something went wrong. Please try again.",
      };
    } catch (e) {
      LoggerService.log("Error checking password: $e");
      String errorMessage = e.toString();
      return {
        "success": false,
        "exists": false,
        "message": errorMessage.isNotEmpty ? errorMessage : "Something went wrong. Please try again.",
      };
    }
  }
}