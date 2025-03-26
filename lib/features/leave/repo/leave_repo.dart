import 'dart:developer';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/leave_dashboard_model.dart';

class LeaveRepo {
  static final _instance = LeaveRepo._internal();
  LeaveRepo._internal();
  factory LeaveRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  Future<LeaveModel?> getLeaveData({required String? userId}) async {
    try {
      LeaveModel? leaveResponseData;
      final response = await _service.getRequest(EndPoint.leaveMasterUrl,
          baseUrl: EndPoint.appBaseUrl);
      leaveResponseData = LeaveModel.fromJson(response);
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
