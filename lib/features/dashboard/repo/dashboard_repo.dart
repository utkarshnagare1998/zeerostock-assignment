import 'dart:developer';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';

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
}
