import 'package:dio/dio.dart';
import 'package:office_book_app/features/asset_managment/model/asset_list_response.dart';
import 'package:office_book_app/utils/networks/end_point.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/network_service.dart';
import '../model/asset_request_response.dart';

abstract class INewAssetManagementRepo {
  Future<AssetRequestResponse?> assetRequests({
    required String clientId,
    Map<String, dynamic> data,
    int page = 1,
    int limit = 10,
  });

  Future<AssetListResponse?> getAssetNames({required String clientId});
  Future<bool> createRequest(
      {Map<String, dynamic> data, required String clientId});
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
  }) async {
    try {
      Map<String, dynamic> data = {'page': page, 'limit': limit};
      final response = await _service.postRequest(
          '${EndPoint.assetRequests}$clientId/requests',
          body: data);
      return AssetRequestResponse.fromJson(response);
    } catch (e) {
      ToastServices.error("error", "Error to Fetching asset Requests");
      return null;
    }
  }

  @override
  Future<AssetListResponse?> getAssetNames({required String clientId}) async {
    try {
      final response = await _service.postRequest(
        '${EndPoint.assetCategories}$clientId/list',
      );
      return AssetListResponse.fromJson(response);
    } catch (e) {
      ToastServices.error("error", "Error to Fetching asset Names");
      return null;
    }
  }

  @override
  Future<bool> createRequest({
    Map<String, dynamic>? data,
    required String clientId,
  }) async {
    try {
      final response = await _service.postRequest(
        "/auth/api/asset-request/client/$clientId",
        body: data,
      );
      LoggerService.log("Create Request API Response: $response");
      return true;
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data ?? e.message ?? 'Something went wrong';
      LoggerService.error("API Error: $errorMessage");
      return false;
    } catch (e) {
      LoggerService.error("Unexpected Error: $e");
      return false;
    }
  }
}
