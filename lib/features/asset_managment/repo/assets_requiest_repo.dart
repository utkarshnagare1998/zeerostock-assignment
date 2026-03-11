import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/asset_managment/model/assets_pending_requiest_model.dart'
    show AssetsPendingRequiersResponseModel;
import 'package:office_book_app/features/asset_managment/model/workflow_trigger_response_model.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/assets_approved_requiest_model.dart';
import '../model/get_all_requiest_model.dart';

/// Abstract repo
abstract class IAssetRequestRepo {
  Future<dynamic> assetsRequiestPending({ Map<String, dynamic>? data , int page =1, int limit=10});
  Future<dynamic> assetsRequiestApproved({Map<String, dynamic>? data ,  int page =1, int limit=10});
  Future<dynamic> getAllRequiest({ Map<String, dynamic> data , int page =1, int limit=0});
  Future<Map<String, dynamic>> approverdrequest({required Map<String, dynamic> data, String? approverId});
  Future<List<Map<String, dynamic>>> getRequestApprovers({required String clientId, required String requestId});
  Future<WorkflowTriggerResponseModel?> getWorkflowTriggerData({required String clientId, required String triggerId});
  Future<Map<String, dynamic>> approveWorkflowTriggerRequest(
      {required String clientId,
      required String approverId, 
      Map<String, dynamic>? data});
}

/// Implementation
class AssetRequestRepo implements IAssetRequestRepo {
  static final _instance = AssetRequestRepo._internal();
  AssetRequestRepo._internal();
  factory AssetRequestRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  /// Get all asset requests
  @override
  Future<AssetsPendingRequiersResponseModel?> assetsRequiestPending({ Map<String, dynamic>? data,  int page =1, int limit=10}) async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      final int offset = (page - 1) * limit;
      final response = await _service.postRequest(
       "${ EndPoint.assetRequestUrl}$clientId/requests",
        body: {
          ...data!,
          'page': 1,
          'limit': 10000,
        },
      );

      return AssetsPendingRequiersResponseModel.fromJson(response);
    } catch (e) {
      LoggerService.log("Error in getAssetRequests: $e");
      return null;
    }
  }
  @override
  Future<AssetsApprovedRequiersResponseModel?> assetsRequiestApproved({ Map<String, dynamic>? data , int page =1, int limit=10}) async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      final int offset = (page - 1) * limit;
      final response = await _service.postRequest(
       "${ EndPoint.assetRequestUrl}$clientId/requests",
        body: {
          ...data!, 'page': page,
          'limit': limit,
          'offset': offset,
        },
      );

      return AssetsApprovedRequiersResponseModel.fromJson(response);
    } catch (e) {
      LoggerService.log("Error in getAssetRequests: $e");
      return null;
    }
  }

  @override
  Future<GetAllRequiersResponseModel?> getAllRequiest({ Map<String, dynamic>? data,int page  = 1, int limit = 0}) async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> requestData = {
        ...data!,
      };

      if (limit == 0) {
        requestData['limit'] = 50;
        requestData['page'] = 1;
      } else {
        requestData['page'] = page;
        requestData['limit'] = limit;
      }

      LoggerService.log("=== ALL TAB API REQUEST ===");
      LoggerService.log("URL: ${EndPoint.assetRequestUrl}$clientId/requests");
      LoggerService.log("Request Data: $requestData");
      LoggerService.log("Limit parameter: ${limit == 0 ? '50 (all records)' : limit}");
      LoggerService.log("Page parameter: ${limit == 0 ? '1 (all records)' : page}");

      final response = await _service.postRequest(
       "${ EndPoint.assetRequestUrl}$clientId/requests",
        body: {
          ...requestData,
        },
      );

      LoggerService.log("=== ALL TAB API RESPONSE ===");
      LoggerService.log("Response: $response");

      try {
        final model = GetAllRequiersResponseModel.fromJson(response);
        LoggerService.log("Parsed model - Total count: ${model.totalCount}");
        LoggerService.log("Parsed model - Requests count: ${model.requests.length}");

        if (model.requests.isEmpty) {
          LoggerService.log("WARNING: Model parsed successfully but requests list is empty");
        }

        return model;
      } catch (parseError, stackTrace) {
        LoggerService.log("Response data that failed to parse: $response");
        rethrow;
      }
    } catch (e, stackTrace) {
      LoggerService.log("Error in getAllRequiest: $e");
      return null;
    }
  }
  @override
  Future<Map<String, dynamic>> approverdrequest({required Map<String, dynamic> data, String? approverId}) async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      final response = await _service.putRequest(
       "${ EndPoint.assetApprovedUrl}$clientId/approver/$approverId",
        body: {
          ...data,
        },
      );

      return {
        "success": true,
        "message": (response is Map ? response['message']?.toString() : null) ?? "Request processed successfully"
      };
    } on DioException catch (e) {
      String errorMessage = 'Failed to process request';
      if (e.response?.data != null && e.response?.data is Map) {
        errorMessage = (e.response?.data["message"]?.toString() ??
                e.response?.data["error"]?.toString()) ??
            errorMessage;
      } else {
        errorMessage = e.message ?? errorMessage;
      }
      return {"success": false, "message": errorMessage};
    } catch (e) {
      final displayMessage = e.toString().replaceAll("Exception:", "").trim();
      return {"success": false, "message": displayMessage};
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getRequestApprovers({required String clientId, required String requestId}) async {
    try {
      final response = await _service.postRequest(
        "${EndPoint.assetApprovedUrl}$clientId/approvers",
        body: {
          'request_id': requestId,
        },
      );

      if (response == null) return [];
      final list = (response['approvers'] ?? response['data'] ?? []) as List<dynamic>;
      return list.map<Map<String, dynamic>>((item) => item as Map<String, dynamic>).toList();
    } catch (e) {
      LoggerService.log("Error fetching approvers: $e");
      return [];
    }
  }

  @override
  Future<WorkflowTriggerResponseModel?> getWorkflowTriggerData(
      {required String clientId, required String triggerId}) async {
    try {
      final response = await _service.getRequest(
        "/auth/api/workflow-trigger/client/$clientId/trigger/$triggerId",
      );
      return WorkflowTriggerResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

 @override
Future<Map<String, dynamic>> approveWorkflowTriggerRequest({
  required String clientId,
  required String approverId,
  Map<String, dynamic>? data,
}) async {
  try {
    final response = await _service.putRequest(
        "/auth/api/workflow-trigger/client/$clientId/approver/$approverId",
        body: data);
    return {
      "success": true,
      "message": (response is Map ? response['message']?.toString() : null) ??
          "Request updated successfully"
    };
  } on DioException catch (e) {
    final responseData = e.response?.data;
    String errorMessage = "Failed to update request";

    if (responseData is Map) {
      errorMessage = responseData['message']?.toString() ??
          responseData['error']?.toString() ??
          errorMessage;
    }

    return {"success": false, "message": errorMessage};
  } catch (e) {
    return {"success": false, "message": "Failed to update request"};
  }
}
}