import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/leave_approve_reject_model.dart';

abstract class ILeaveRequestRepo {
  Future<LeaveApproveRejectModel?> getLeaveRequestData({required Map<String, dynamic> data});
  Future<bool> updateLeaveStatus({required Map<String, dynamic> data, required String clientId});
}

class LeaveRequestRepo implements ILeaveRequestRepo {
  static final _instance = LeaveRequestRepo._internal();
  LeaveRequestRepo._internal();
  factory LeaveRequestRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<LeaveApproveRejectModel?> getLeaveRequestData({required Map<String, dynamic> data}) async {
    try {
      final response = await _service.getRequest(
        EndPoint.leaveApproveRejectRequestsUrl,
        queryParameters: data,
      );
      return LeaveApproveRejectModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> updateLeaveStatus({required Map<String, dynamic> data, required String clientId}) async {
    try {
      await _service.putRequest("${EndPoint.leaveApproveRejectUrl}/$clientId", body: data);
      return true;
    } catch (e) {
      return false;
    }
  }
}
