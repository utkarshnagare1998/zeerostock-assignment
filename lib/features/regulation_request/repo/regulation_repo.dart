import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/comoff_request_responce_model.dart';
import '../model/regulation_request_response_model.dart';
import '../model/leave_work_flow_model.dart';
import '../model/get_break_adjustment_requests.dart';
import '../../leave/model/get_my_own_break_attachment_model.dart';
import '../../leave/model/get_hybrid_work_approval_request_model.dart';
import '../model/invalid_attendance_request_model.dart';
import '../model/get_outdoor_duty_my_approval_requests_model.dart';

abstract class IRegulationRepo {
  Future<RegulationRequestResponseModel?> getAllRegulizationRequests({
    required Map<String, dynamic> data,
  });

   Future<ComOffResponseModel?> getAllComOffRequests({
    required Map<String, dynamic> data,
  });

  Future<bool> updateRegulizationRequest({
    required Map<String, dynamic> data,
    required String clientId,
    required List<String> ids,
  });
  
  Future<bool> updateComOffRequest({
    required Map<String, dynamic> data,
    required String clientId,
    required List<String> ids,
  });

  Future<Map<String, dynamic>?> getRegularizationDetails({
    required String clientId,
    required String regularizationId,
  });

  Future<GetBreakAdjustmentsRequests?> getAllBreakAdjustmentRequests({
    required Map<String, dynamic> data,
  });

  Future<GetMyOwnBreakAdjustmentModel?> getMyOwnBreakAdjustmentRequests({
    required Map<String, dynamic> data,
  });

  Future<dynamic> updateBreakAdjustmentRequest({
    required Map<String, dynamic> data,
    required String clientId,
    required String adjustmentId,
  });

  Future<GetHybridWorkApprovalRequestModel?> getHybridApprovalRequestsData({
    required Map<String, dynamic> data,
    required String clientId,
  });

  Future<dynamic> updateHybridApprovalStatus({
    required String clientId,
    required String id,
    required Map<String, dynamic> data,
  });

  Future<InvalidAttendanceRequestModel?> getInvalidAttendanceRequestsData({
    required Map<String, dynamic> data,
    required String clientId,
  });

  Future<GetOutdoorDutyMyApprovalRequestsModel?> getOutdoorDutyRequestsData({
    required Map<String, dynamic> data,
    required String clientId,
  });
}


class RegulationRepo implements IRegulationRepo {
  static final RegulationRepo _instance = RegulationRepo._internal();
  RegulationRepo._internal();
  factory RegulationRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<RegulationRequestResponseModel?> getAllRegulizationRequests({
    required Map<String, dynamic> data,
  }) async {
    try {
      // Build new URL: /auth/api/regularizations/client/{clientId}/pending
      final String clientId = data.remove('client_id')?.toString() ?? '';
      final String path = '${EndPoint.regulizationPendingRequestBase}$clientId/pending';
      final response = await _service.getRequest(
        path,
        queryParameters: data,
      );
      return RegulationRequestResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }
  @override
  Future<ComOffResponseModel?> getAllComOffRequests({
    required Map<String, dynamic> data,
  }) async {
    try {
      final String clientId = data.remove('client_id')?.toString() ?? '';
      final String path = '${EndPoint.comoffRequestUrl}$clientId';
      final response = await _service.getRequest(
        path,
        queryParameters: data,
      );
      return ComOffResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }
  @override
  Future<bool> updateRegulizationRequest({
    required Map<String, dynamic> data,
    required String clientId,
    required List<String> ids,
  }) async {
    await _service.putRequest(
      "${EndPoint.regulizationApproveRejectUrl}$clientId/approve",
      body: {
        "ids": ids,
        "status": data["status"],
        "cancel_reason":data["reason"]
      },
    );
    return true;
  }
  @override
  Future<bool> updateComOffRequest({
    required Map<String, dynamic> data,
    required String clientId,
    required List<String> ids,
  }) async {
    await _service.putRequest(
      "${EndPoint.comoffRequestUrl}$clientId/approve",
      body: {
        "comp_off_id": ids,
        "status": data["status"],
        "cancel_reason":data["reason"]
      },
    );
    return true;
  }

  @override
  Future<Map<String, dynamic>?> getRegularizationDetails({
    required String clientId,
    required String regularizationId,
  }) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.regulizationPendingRequestBase}$clientId/regularization/$regularizationId",
      );
      return response;
    } catch (e) {
      return null;
    }
  }

  // Added: Fetch workflow details
  Future<LeaveWorkFlowModel?> getWorkflowDetails({
    required String clientId,
    required String triggerId,
  }) async {
    final path = '${EndPoint.workflowTriggerUrl}$clientId/trigger/$triggerId';
    final response = await _service.getRequest(
      path,
      queryParameters: {'_t': DateTime.now().millisecondsSinceEpoch.toString()},
    );
    if (response is Map<String, dynamic>) {
        return LeaveWorkFlowModel.fromJson(response);
    }
    throw Exception("Invalid response format: $response");
  }
  Future<bool> updateWorkflowApproverStatus({
    required String clientId,
    required String approverId,
    required String status,
    String? reason,
  }) async {
    final path = '${EndPoint.workflowTriggerUrl}$clientId/approver/$approverId';
    try {
      final body = <String, dynamic>{"status": status};
      if (reason != null && reason.isNotEmpty) {
        body['reason'] = reason;
      }
      
      final response = await _service.putRequest(
        path,
        body: body,
      );
      return true;
    } catch (e) {
      print("Error updating workflow status: $e");
      return false;
    }
  }

  @override
  Future<GetBreakAdjustmentsRequests?> getAllBreakAdjustmentRequests({
    required Map<String, dynamic> data,
  }) async {
    try {
      final String clientId = data.remove('client_id')?.toString() ?? '';
      final String path = '${EndPoint.breakAdjustmentApprovalUrl}$clientId/my-approvals';
      final response = await _service.getRequest(
        path,
        queryParameters: data,
      );
      return GetBreakAdjustmentsRequests.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<GetMyOwnBreakAdjustmentModel?> getMyOwnBreakAdjustmentRequests({
    required Map<String, dynamic> data,
  }) async {
    try {
      final String clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      final String path = '${EndPoint.breakAdjustmentApprovalUrl}$clientId/my-own';
      final response = await _service.getRequest(
        path,
        queryParameters: data,
      );
      return GetMyOwnBreakAdjustmentModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<dynamic> updateBreakAdjustmentRequest({
    required Map<String, dynamic> data,
    required String clientId,
    required String adjustmentId,
  }) async {
    final String path = '${EndPoint.breakAdjustmentApprovalUrl}$clientId/adjustment/$adjustmentId';
    return await _service.putRequest(
      path,
      body: data,
    );
  }

  @override
  Future<GetHybridWorkApprovalRequestModel?> getHybridApprovalRequestsData(
      {required Map<String, dynamic> data, required String clientId}) async {
    try {
      final response = await _service.getRequest(
        "/auth/api/hybrid-overide-request/client/$clientId/my-approval",
        queryParameters: data,
      );
      return GetHybridWorkApprovalRequestModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<dynamic> updateHybridApprovalStatus({
    required String clientId,
    required String id,
    required Map<String, dynamic> data,
  }) async {
    final String path = "/auth/api/hybrid-overide-request/client/$clientId/status/$id";
    return await _service.putRequest(
      path,
      body: data,
    );
  }

  @override
  Future<InvalidAttendanceRequestModel?> getInvalidAttendanceRequestsData({
    required Map<String, dynamic> data,
    required String clientId,
  }) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.invalidAttendanceRequestUrl}$clientId/my-approval",
        queryParameters: data,
      );
      return InvalidAttendanceRequestModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<GetOutdoorDutyMyApprovalRequestsModel?> getOutdoorDutyRequestsData({
    required Map<String, dynamic> data,
    required String clientId,
  }) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.outdoorDutyRequestUrl}$clientId/my-approval",
        queryParameters: data,
      );
      return GetOutdoorDutyMyApprovalRequestsModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }
}
