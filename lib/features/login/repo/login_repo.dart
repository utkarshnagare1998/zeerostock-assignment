import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';

class LoginRepo {
  static final LoginRepo _instance = LoginRepo._internal();
  LoginRepo._internal();
  factory LoginRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  // Send OTP API
Future<void> sendOtp({required Map<String, dynamic> data}) async {
  try {
    final response = await _service.postRequest(EndPoint.sendOtpUrl, body: data,);
    LoggerService.log("Send OTP Response: $response");
  } on DioException catch (dioError) {
    String errorMessage = "Failed to send OTP.";
    
    if (dioError.response?.data != null) {
      final responseData = dioError.response!.data;
      
      if (responseData is Map<String, dynamic>) {
        errorMessage = responseData['message'] ?? errorMessage;
      } else if (responseData is String) {
        try {
          final decoded = jsonDecode(responseData);
          errorMessage = decoded['message'] ?? errorMessage;
        } catch (e) {
          // Keep default message if parsing fails
        }
      }
    }
    
    throw Exception(errorMessage);
  } catch (e) {
    LoggerService.log("Error in sendOtp: $e");
    rethrow;
  }
}  // Verify OTP API
  Future<void> verifyOtp({required Map<String, dynamic> data}) async {
    try {
      final response =
          await _service.postRequest(EndPoint.verifyOtpUrl, body: data, unauthorizedFallback: true,);
      LoggerService.log("Verify OTP Response: $response");
      if (response != null && response.containsKey('user')) {
        GetStorage().write(
            LocalStorageKeyStrings.loggedInUserId, response['user']['id']);
        final userName = response['user']['first_name'] +
            " " +
            response['user']['last_name'];
        await GetStorage().write(LocalStorageKeyStrings.userName, userName);
        await GetStorage().write(
            LocalStorageKeyStrings.accessToken, response['access_token']);
        LoggerService.log("Verify Email And Password Response: $response");
        // Update the Dio service with the new token
        _service.updateAuthToken(response['access_token']);
      } else {
        throw Exception("Invalid response from server");
      }
    } catch (e) {
      LoggerService.log("Error in verifyOtp: $e");
      throw Exception("Failed to verify OTP.");
    }
  }

  Future<bool> verifyEmailPassword({required Map<String, dynamic> data}) async {
    try {
      final response =
          await _service.postRequest(EndPoint.loginUrl, body: data,unauthorizedFallback: true);
      if (response != null && response.containsKey('user')) {
        GetStorage().write(
            LocalStorageKeyStrings.loggedInUserId, response['user']['id']);
        final userName = response['user']['first_name'] +
            " " +
            response['user']['last_name'];
        await GetStorage().write(LocalStorageKeyStrings.userName, userName);
        await GetStorage().write(
            LocalStorageKeyStrings.accessToken, response['access_token']);
        LoggerService.log("Verify Email And Password Response: $response");
        // Update the Dio service with the new token
        _service.updateAuthToken(response['access_token']);
        return true;
      } else {
        throw Exception("Invalid response from server");
      }
    } catch (e, stackTrace) {
      LoggerService.log("Error in Verifying Email and Password: $e");
      LoggerService.log(stackTrace.toString());
      return false;
    }
  }
}
