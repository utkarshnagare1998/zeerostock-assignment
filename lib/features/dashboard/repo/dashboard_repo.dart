import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../model/attendance_response_model.dart';

class DashboardRepo {
  static final _instance = DashboardRepo._internal();
  DashboardRepo._internal();
  factory DashboardRepo() {
    return _instance;
  }
  final NetworkService _service = getIt<NetworkService>();

  Future puntchInOut({required Map<String, dynamic> data}) async {
    try {
      final response =
          await _service.postRequest(EndPoint.attendanceInOut, body: data);
      log("Verify OTP Response: $response");
      return response;
    } catch (e) {
      log("Error in verifyOtp: $e");
      return e;
    }
  }

  Future<AttendenaceResponseModel?> getAttendanceData({
    required Map<String, dynamic> data,
  }) async {
    try {
      // Create a Dio instance
      final Dio dio = Dio();

      // Get token from storage
      String? token =
          GetStorage().read(LocalStorageKeyStrings.accessToken.toString());
      if (token == null) {
        log("Warning: Authentication token is null");
        // You might want to handle this case (e.g., redirect to login)
      }

      // Build the URL explicitly
      final baseUrl =
          "https://dt1wp7hrm9.execute-api.ap-south-1.amazonaws.com/auth/api/attendance";

      log("Making request to: $baseUrl with parameters: $data");

      // Make the GET request using Dio with Bearer token
      final response = await dio.get(
        baseUrl,
        queryParameters: {
          'client_id': data['client_id'],
          'month': data['month'],
          'year': data['year']
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token', // Add Bearer token
          },
        ),
      );

      log("Response status: ${response.statusCode}");
      log("Response body: ${response.data.toString().length > 100 ? response.data.toString().substring(0, 100) + '...' : response.data}");

      if (response.statusCode == 200) {
        // Dio automatically parses JSON if the Content-Type header is application/json
        print("attendance data :=> : $response");

        return AttendenaceResponseModel.fromJson(response.data);
      } else {
        log("Error status code: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      log("Error in repository: $e");

      // Provide more detailed error information for Dio errors
      if (e is DioException) {
        log("Dio error type: ${e.type}");
        log("Dio error message: ${e.message}");
        if (e.response != null) {
          log("Dio error status code: ${e.response?.statusCode}");
          log("Dio error response data: ${e.response?.data}");
        }
      }
      return null;
    }
  }
}
