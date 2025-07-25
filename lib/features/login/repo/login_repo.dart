import 'dart:convert';
import 'package:dio/dio.dart';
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
}

}
