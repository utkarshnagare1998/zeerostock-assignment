import 'dart:developer';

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
  // Verify OTP API
  Future<bool> regulationalRequest({required Map<String, dynamic> data}) async {
    try {
      final response = await _service
          .postRequest(EndPoint.regulizationRequestUrl, body: data);
      return true;
    } catch (e) {
      return false;
    }
  }
}
