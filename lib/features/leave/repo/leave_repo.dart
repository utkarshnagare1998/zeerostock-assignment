
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/get_count_response_model.dart';
import '../model/get_manager_response_model.dart';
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

      final response = await _service.getRequest(
        EndPoint.leaveMasterUrl,
        queryParameters: data,
      );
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
      final response = await _service.getRequest(
        EndPoint.leaveUrl,
        queryParameters: data,
      );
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
          await _service.postRequest(EndPoint.leaveUrl, body: data);
      LoggerService.log("Verify OTP Response: $response");
      return response;
    } catch (e) {
      LoggerService.log("Error in verifyOtp: $e");
      throw (e.toString());
    }
  }

  /// get manager master data
  Future<GetManagerResponseModel?> getManagerResponse() async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      GetManagerResponseModel? getManagerResponseData;
      Map<String , dynamic> data ={
        'client_id':clientId
      };
      final response = await _service.getRequest(
        EndPoint.getManagerResponseUrl, queryParameters: data
      );
      getManagerResponseData = GetManagerResponseModel.fromJson(response);
      return getManagerResponseData;
    } catch (e) {
      return null;
    }
  }

  // get leave Count 
    Future<LeaveCountResponseModel?> getLeaveRequestCount(
      {required Map<String, dynamic> data}) async {
    try {
      LeaveCountResponseModel? leaveResponseDataCount;
      final response = await _service.getRequest(
        EndPoint.leaveCountUrl,
        queryParameters: data,
      );
      leaveResponseDataCount = LeaveCountResponseModel.fromJson(response);
      return leaveResponseDataCount;
    } catch (e) {
      return null;
    }
  }
}
