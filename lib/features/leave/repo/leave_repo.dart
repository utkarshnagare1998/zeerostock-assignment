import 'dart:developer';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/leave_master_model.dart';
import '../model/leave_request_response_model.dart';

class LeaveRepo {
  static final _instance = LeaveRepo._internal();
  LeaveRepo._internal();
  factory LeaveRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  /// get leave master data
  Future<LeaveMasterResponseModel?> getLeaveData(
      {required Map<String, dynamic> data}) async {
    try {
      LeaveMasterResponseModel? leaveResponseData;
      final response = await _service.getRequest(EndPoint.leaveMasterUrl,
          queryParameters: data, baseUrl: EndPoint.appBaseUrl);
      leaveResponseData = LeaveMasterResponseModel.fromJson(response);
      return leaveResponseData;
    } catch (e) {
      return null;
    }
  }
  /// get leave master data
  Future<LeaveRequestResponseModel?> getLeaveRequest(
      {required Map<String, dynamic> data}) async {
    try {
      LeaveRequestResponseModel? leaveResponseData;
      final response = await _service.getRequest(EndPoint.leaveRequestUrl,
          queryParameters: data, baseUrl: EndPoint.appBaseUrl);
      leaveResponseData = LeaveRequestResponseModel.fromJson(response);
      return leaveResponseData;
    } catch (e) {
      return null;
    }
  }

  /// aply leave
  Future applyLeave({required Map<String, dynamic> data}) async {
    try {
      final response =
          await _service.postRequest(EndPoint.leaveApplyUrl, body: data);
      log("Verify OTP Response: $response");
      return response;
    } catch (e) {
      log("Error in verifyOtp: $e");
      throw (e.toString());
    }
  }
}
