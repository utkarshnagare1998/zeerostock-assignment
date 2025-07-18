import 'dart:developer';

import 'package:dio/dio.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/attendance_response_model.dart';

class DashboardRepo {
  static final _instance = DashboardRepo._internal();
  DashboardRepo._internal();
  factory DashboardRepo() {
    return _instance;
  }
  final NetworkService _service = getIt<NetworkService>();

  Future<Map<String, dynamic>> puntchInOut(
      {required Map<String, dynamic> data}) async {
    try {
      final response =
          await _service.postRequest(EndPoint.attendanceInOut, body: data);
      log("Punch In/Out Response: $response");
      return response;
    } catch (e) {
      log("Error in punchInOut: $e");

      if (e is DioError && e.response != null) {
        final responseData = e.response!.data;
        log("Error response: $responseData");
        if (responseData is Map && responseData.containsKey('message')) {
          return {"success": false, "message": responseData['message']};
        }
      }
      return {
        "success": false,
        "message": "An unexpected error occurred. Please try again."
      };
    }
  }

// get attendace data
  Future<AttendenaceResponseModel?> getAttendanceData(
      {required Map<String, dynamic> data}) async {
    try {
      AttendenaceResponseModel? getAttendanceResponseData;
      final response = await _service.getRequest(EndPoint.attendanceGetUrl,
          queryParameters: data, baseUrl: EndPoint.appBaseUrl);
      getAttendanceResponseData = AttendenaceResponseModel.fromJson(response);
      return getAttendanceResponseData;
    } catch (e) {
      return null;
    }
  }

    // regulization api call
      Future<bool> regulationalRequest({required Map<String, dynamic> data}) async {
        try {
          await _service.postRequest(EndPoint.regulizationRequestUrl, body: data);
          return true;
        } on DioException catch (dioError) {
          throw dioError;
        } catch (e) {
          throw Exception("Unknown error: $e");
        }
      }
}
