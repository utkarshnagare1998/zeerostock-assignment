import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/leave_approve_reject_model.dart';

class LeaveRequestRepo {
  static final _instance = LeaveRequestRepo._internal();
  LeaveRequestRepo._internal();
  factory LeaveRequestRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  /// get leave master data
  Future<LeaveApproveRejectModel?> getLeaveRequestData(
      {required Map<String, dynamic> data}) async {
    try {
      LeaveApproveRejectModel? leaveApproveRejectModelData;
      final response = await _service.getRequest(
        EndPoint.leaveApproveRejectRequestsUrl,
        queryParameters: data,
      );
      leaveApproveRejectModelData = LeaveApproveRejectModel.fromJson(response);
      return leaveApproveRejectModelData;
    } catch (e) {
      return null;
    }
  }

  // Add this method to your LeaveRequestRepo class
Future<bool> updateLeaveStatus({required Map<String, dynamic> data,required String clientId}) async {
  try {
    final response = await _service.putRequest("${EndPoint.leaveApproveRejectUrl}/$clientId",body: data);
    return true;
  } catch (e) {
    return false;
  }
}
}
