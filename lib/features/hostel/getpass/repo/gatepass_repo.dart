import 'package:dio/dio.dart';

import '../../../../utils/dependency_locator.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/networks/end_point.dart';
import '../../../../utils/networks/network_service.dart';
import '../../../profile/model/workflow_trigger_model.dart';
import '../model/get_all_in_out_gatepass_model.dart';
import '../model/get_gatepass_approvals.dart';
import '../model/getepass_reqeust_response.dart';
import '../model/getpass_response_model.dart';
import '../../../../features/profile/model/workflow_trigger_model.dart';

abstract class IGatepassRepo {
  Future<GatepassResponse?> getAllGatepasses({
    required String clientId,
    int page,
    int limit,
  });

  Future<GatepassRequestResponse?> getAllGatepassesReqeust({
    required String clientId,
    Map<String, dynamic>? data,
  });

  Future<bool> createGatepass(Map<String, dynamic> data, String clientId);

  Future<bool> approveRejectGatepass({
    Map<String, dynamic>? data,
    String? clientId,
    String? gatepassId,
  });
  Future<GetGatepassApprovals?> getGatepassApprovers(
    String clientId,  String? gatepassId
  );
  Future<bool> updateGatepass({
    required String clientId,
    required String gatepassId,
    required Map<String, dynamic> data,
  });
  Future<bool> updateAttendanceGatepass({
    required String clientId,
    required String gatepassId,
    required Map<String, dynamic> data,
  });

  Future<bool> deleteGatepass({
    required String clientId,
    required String gatepassId,
  });

  Future<WorkflowTriggerModel?> getWorkflowTriggerData({
    required String clientId,
    required String triggerId,
  });

  Future<dynamic> approveWorkflowTrigger({
    required String clientId,
    required String approverId,
    Map<String, dynamic>? data,
  });
  Future<GetAllInOutGatepassModule?> getAllInOutGatepasses(String clientId,
      {int page = 1, int limit = 10, Map<String, dynamic>? queryParams});
  Future<dynamic> fineCancel({
    required String clientId,
    required String gatepassId,
    Map<String, dynamic>? data,
  });
}

class GatepassRepo implements IGatepassRepo {
  static final _instance = GatepassRepo._internal();
  GatepassRepo._internal();
  factory GatepassRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<GatepassResponse?> getAllGatepasses({
    required String clientId,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };

      final response = await _service.getRequest(
        "${EndPoint.getAllGatepassesUrl}$clientId/myown",
        queryParameters: queryParams,
      );

      return GatepassResponse.fromJson(response);
    } catch (e) {
      LoggerService.error("Error fetching gatepasses: $e");
      return null;
    }
  }

  @override
  Future<GatepassRequestResponse?> getAllGatepassesReqeust({
    required String clientId,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.getAllGatepassesUrl}$clientId/my-approvals",
        queryParameters: data,
      );
      return GatepassRequestResponse.fromJson(response);
    } catch (e) {
      LoggerService.error("❌ Error fetching gatepass requests: $e");
      return null;
    }
  }

  @override
  Future<bool> createGatepass(Map<String, dynamic> data, String clientId) async {
    try {
      await _service.postRequest("${EndPoint.getAllGatepassesUrl}$clientId", body: data);
      return true;
    } on DioException catch (e) {
      final errorMessage = e.response?.data['error'] ?? 'Something went wrong';
      LoggerService.error("API Error: $errorMessage");
      throw errorMessage;
    } catch (e) {
      LoggerService.error("Unexpected Error: $e");
      throw 'Failed to create gatepass';
    }
  }

  @override
  Future<bool> approveRejectGatepass({
    Map<String, dynamic>? data,
    String? clientId,
    String? gatepassId,
  }) async {
    try {
      await _service.putRequest(
        "${EndPoint.getAllGatepassesUrl}$clientId/approval/$gatepassId",
        body: data,
      );
      return true;
    } on DioException catch (e) {
      final errorMessage = e.response?.data['error'] ?? 'Something went wrong';
      LoggerService.error("API Error: $errorMessage");
      throw errorMessage;
    } catch (e) {
      LoggerService.error("Unexpected Error: $e");
      throw 'Failed to approve/reject gatepass';
    }
  }

  @override
  Future<GetGatepassApprovals?> getGatepassApprovers(
       String clientId,  String? gatepassId) async {
    try {
      final response =await _service.getRequest(
          "${EndPoint.getAllGatepassesUrl}$clientId/gatepass/$gatepassId/approvals");
      return GetGatepassApprovals.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> updateGatepass({
    required String clientId,
    required String gatepassId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _service.putRequest(
        "${EndPoint.getAllGatepassesUrl}$clientId/gatepass/$gatepassId",
        body: data,
      );
      return true;
    } on DioException catch (e) {
      final errorMessage = e.response?.data['error'] ?? 'Something went wrong';
      LoggerService.error("API Error: $errorMessage");
      throw errorMessage;
    } catch (e) {
      LoggerService.error("Unexpected Error: $e");
      throw 'Failed to update gatepass';
    }
  }

  @override
  Future<bool> deleteGatepass({
    required String clientId,
    required String gatepassId,
  }) async {
    try {
      await _service.deleteRequest(
        "${EndPoint.getAllGatepassesUrl}$clientId/gatepass/$gatepassId",
      );
      return true;
    } on DioException catch (e) {
      final errorMessage = e.response?.data['error'] ?? 'Something went wrong';
      LoggerService.error("API Error: $errorMessage");
      throw errorMessage;
    } catch (e) {
      LoggerService.error("Unexpected Error: $e");
      throw 'Failed to delete gatepass';
    }
  }
  @override
  Future<bool> updateAttendanceGatepass({
    required String clientId,
    required String gatepassId,
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await _service.putRequest(
        "${EndPoint.getAllGatepassesUrl}$clientId/gatepass/$gatepassId/attendance",
        body: data,
      );

      if (response != null && response is Map) {
        final responseData = response as Map<String, dynamic>;
        final message = responseData['message']?.toString() ?? '';

        if (message.toLowerCase().contains('already checked out') ||
            message.toLowerCase().contains('already checked in') ||
            message.toLowerCase().contains('please check in before') ||
            message.toLowerCase().contains('cannot')) {
          throw DioException(
            requestOptions: RequestOptions(path: ''),
            response: Response(
              requestOptions: RequestOptions(path: ''),
              data: {'message': message},
              statusCode: 400,
            ),
          );
        }
      }

      return true;
    } on DioException catch (e) {
      String errorMessage = 'Something went wrong';

      if (e.response?.data != null && e.response?.data is Map) {
        final errorData = e.response!.data as Map<String, dynamic>;
        errorMessage =
            errorData['message'] ?? errorData['error'] ?? errorMessage;
      }

      LoggerService.error("API Error: $errorMessage");
      rethrow;
    } catch (e) {
      LoggerService.error("Unexpected Error: $e");
      rethrow;
    }
  }

  @override
  Future<WorkflowTriggerModel?> getWorkflowTriggerData({
    required String clientId,
    required String triggerId,
  }) async {
    try {
      final response = await _service.getRequest(
        "/auth/api/workflow-trigger/client/$clientId/trigger/$triggerId",
      );
      if (response != null) {
        return WorkflowTriggerModel.fromJson(response);
      }
      return null;
    } catch (e) {
      LoggerService.error("Error getWorkflowTriggerData: $e");
      return null;
    }
  }

  @override
  Future<dynamic> approveWorkflowTrigger({
    required String clientId,
    required String approverId,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await _service.putRequest(
          "/auth/api/workflow-trigger/client/$clientId/approver/$approverId",
          body: data);
      return response;
    } catch (e) {
      LoggerService.log("Error approveWorkflowTrigger: $e");
      return null;
    }
  }

  @override
  Future<GetAllInOutGatepassModule?> getAllInOutGatepasses(String clientId,
      {int page = 1, int limit = 10, Map<String, dynamic>? queryParams}) async {
    try {
      final Map<String, dynamic> params = queryParams ??
          {
            'page': page.toString(),
            'limit': limit.toString(),
          };
      final response = await _service.getRequest(
        "${EndPoint.getAllGatepassesUrl}$clientId",
        queryParameters: params,
      );
      return GetAllInOutGatepassModule.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<dynamic> fineCancel({
    required String clientId,
    required String gatepassId,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await _service.putRequest(
          "/auth/api/hostel/gatepass/client/$clientId/gatepass/$gatepassId/cancel/fine",
          body: data);
      return response;
    } catch (e) {
      LoggerService.error("Error fineCancel: $e");
      return null;
    }
  }
}
