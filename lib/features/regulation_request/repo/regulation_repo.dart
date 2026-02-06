import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/comoff_request_responce_model.dart';
import '../model/regulation_request_response_model.dart';
import '../model/leave_work_flow_model.dart';
import '../model/get_break_adjustment_requests.dart';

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

  Future<bool> updateBreakAdjustmentRequest({
    required Map<String, dynamic> data,
    required String clientId,
    required String adjustmentId,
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
  Future<bool> updateBreakAdjustmentRequest({
    required Map<String, dynamic> data,
    required String clientId,
    required String adjustmentId,
  }) async {
    try {
      final String path = '${EndPoint.breakAdjustmentApprovalUrl}$clientId/adjustment/$adjustmentId';
      await _service.putRequest(
        path,
        body: data,
      );
      return true;
    } catch (e) {
      return false;
    }
  }
}
