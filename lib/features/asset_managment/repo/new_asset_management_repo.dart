import 'package:dio/dio.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/asset_list_response.dart';
import '../model/asset_request_response.dart';

abstract class INewAssetManagementRepo {
  Future<AssetRequestResponse?> assetRequests({
    required String clientId,
    Map<String, dynamic> data,
   required int page ,required int limit ,
    String? type,
  });

  Future<AssetListResponse?> getAssetNames(
      {required String clientId,required int page ,required int limit });
  Future<Map<String, dynamic>> createRequest(
      {Map<String, dynamic> data, required String clientId});
  Future<bool> updateAssetRequest(
      {String? requestId, String? clientId, Map<String, dynamic>? data});
  Future<bool> deleteAssetRequest(
      {required String clientId, required String requestId});
}

class NewAssetManagementRepo implements INewAssetManagementRepo {
  static final _instance = NewAssetManagementRepo._internal();
  NewAssetManagementRepo._internal();
  factory NewAssetManagementRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<AssetRequestResponse?> assetRequests({
    required String clientId,
    Map<String, dynamic>? data,
    int page = 1,
    int limit = 10,
    String? type,
  }) async {
    try {
      final int offset = (page - 1) * limit;
      Map<String, dynamic> requestData = {
        'page': page,
        'limit': limit,
        'offset': offset,
        if (data != null) ...data,
      };

      LoggerService.log("API Request - URL: ${EndPoint.assetRequests}$clientId/requests");
      LoggerService.log("API Request - Data: $requestData");

      final response = await _service.postRequest(
          '${EndPoint.assetRequests}$clientId/requests',
          body: requestData);

      LoggerService.log("API Response: $response");
      return AssetRequestResponse.fromJson(response);
    } catch (e) {
      LoggerService.log("Error fetching asset requests: $e");
      return null;
    }
  }

  @override
  Future<AssetListResponse?> getAssetNames(
      {required String clientId,required int page ,required int limit }) async {
    try {
      Map<String, dynamic> data = {'page': page, 'limit': limit};
      final response = await _service.postRequest(
        '${EndPoint.assetCategories}$clientId/list',body: data
      );
      return AssetListResponse.fromJson(response);
    } catch (e) {
      ToastServices.error("error", "Error to Fetching asset Names");
      return null;
    }
  }

  @override
  Future<Map<String, dynamic>> createRequest({
    Map<String, dynamic>? data,
    required String clientId,
  }) async {
    try {
      final response = await _service.postRequest(
        "/auth/api/asset-request/client/$clientId",
        body: data,
      );
      LoggerService.log("Create Request API Response: $response");
      return {
        "success": true,
        "message": response["message"] ?? "Request created successfully",
      };
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data["message"] ?? e.message ?? 'Something went wrong';
      LoggerService.error("API Error: $errorMessage");
      return {"success": false, "message": errorMessage};
    } catch (e) {
      LoggerService.error("Unexpected Error: $e");
      return {"success": false, "message": e.toString()};
    }
  }

  @override
  Future<bool> updateAssetRequest(
      {String? requestId, String? clientId, Map<String, dynamic>? data}) async {
    try {
      await _service.putRequest(
          "/auth/api/asset-request/client/$clientId/request/$requestId",
          body: data);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> deleteAssetRequest(
      {required String clientId, required String requestId}) async {
    try {
      await _service.deleteRequest(
          "/auth/api/asset-request/client/$clientId/request/$requestId");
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
}
