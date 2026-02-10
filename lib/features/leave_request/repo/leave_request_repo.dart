import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/leave_approve_reject_model.dart';

abstract class ILeaveRequestRepo {
  Future<LeaveApproveRejectModel?> getLeaveRequestData({required Map<String, String> data});
  Future<bool> updateLeaveStatus({required Map<String, dynamic> data, required String leaveId});
  Future<bool> bulkApproveLeaves({required String clientId, required List<String> ids, required String status});
}

class LeaveRequestRepo implements ILeaveRequestRepo {
  static final _instance = LeaveRequestRepo._internal();
  LeaveRequestRepo._internal();
  factory LeaveRequestRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<LeaveApproveRejectModel?> getLeaveRequestData({required Map<String, String> data}) async {
    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      
      if (clientId == null || clientId.toString().isEmpty) {
        LoggerService.log("Error: Client ID not found in storage");
        return null;
      }
      
      // Create query parameters
      Map<String, String> queryParams = {
        'page': data['page'] ?? '1',
        'limit': data['limit'] ?? '10',
      };
      final status = data['status'];
      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }
      final _searchQuery = data['k'] ?? '';
        if (_searchQuery.isNotEmpty) {
    queryParams["k"] = _searchQuery;
  }
      
      final response = await _service.getRequest(
        "${EndPoint.leaveApproveRejectRequestsUrl}$clientId/my-approvals",
        queryParameters: queryParams,
      );
      return LeaveApproveRejectModel.fromJson(response);
    } catch (e) {
      LoggerService.log("Error in getLeaveRequestData: $e");
      return null;
    }
  }

  @override
  Future<bool> updateLeaveStatus({required Map<String, dynamic> data, required String leaveId}) async {
    try {
      final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      await _service.putRequest("${EndPoint.leaveApproveRejectRequestsUrl}$clientId/status/$leaveId", body: data);
      return true;
    } catch (e) {
      LoggerService.log("Error in updateLeaveStatus: $e");
      return false;
    }
  }

  @override
  Future<bool> bulkApproveLeaves({required String clientId, required List<String> ids, required String status}) async {
    try {
      await _service.putRequest(
        "${EndPoint.leaveBulkApproveBase}$clientId/bulk-approve",
        body: {
          "status": status,
          "ids": ids,
        },
      );
      return true;
    } catch (e) {
      LoggerService.log("Error in bulkApproveLeaves: $e");
      return false;
    }
  }
}