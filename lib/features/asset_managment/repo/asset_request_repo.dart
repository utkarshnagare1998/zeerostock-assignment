import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/asset_managment/model/assets_approved_requiest_model.dart';
import 'package:office_book_app/features/asset_managment/model/assets_pending_requiest_model.dart';
import 'package:office_book_app/features/asset_managment/model/get_all_requiest_model.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';

/// Abstract repo
abstract class IAssetRequestRepo {
  Future<dynamic> assetsRequiestPending({required Map<String, dynamic> data});
  Future<dynamic> assetsRequiestApproved({required Map<String, dynamic> data});
  Future<dynamic> getAllRequiest({required Map<String, dynamic> data});
  Future<dynamic> approverdrequest(
      {required Map<String, dynamic> data, String? approverId});
  Future<List<dynamic>> fetchAssets(Map<String, dynamic> data, String clientId);
}

/// Implementation
class AssetRequestRepo implements IAssetRequestRepo {
  static final _instance = AssetRequestRepo._internal();
  AssetRequestRepo._internal();
  factory AssetRequestRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  /// Get all asset requests
  @override
  Future<AssetsPendingRequiersResponseModel?> assetsRequiestPending(
      {required Map<String, dynamic> data}) async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      final response = await _service.postRequest(
        "${EndPoint.assetRequestUrl}$clientId/requests",
        body: {
          ...data,
        },
      );

      return AssetsPendingRequiersResponseModel.fromJson(response);
    } catch (e) {
      LoggerService.log("Error in getAssetRequests: $e");
      return null;
    }
  }

  @override
  Future<AssetsApprovedRequiersResponseModel?> assetsRequiestApproved(
      {required Map<String, dynamic> data}) async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      final response = await _service.postRequest(
        "${EndPoint.assetRequestUrl}$clientId/requests",
        body: {
          ...data,
        },
      );

      return AssetsApprovedRequiersResponseModel.fromJson(response);
    } catch (e) {
      LoggerService.log("Error in getAssetRequests: $e");
      return null;
    }
  }

  @override
  Future<GetAllRequiersResponseModel?> getAllRequiest(
      {required Map<String, dynamic> data}) async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      final response = await _service.postRequest(
        "${EndPoint.assetRequestUrl}$clientId/requests",
        body: {
          ...data,
        },
      );

      return GetAllRequiersResponseModel.fromJson(response);
    } catch (e) {
      LoggerService.log("Error in getAssetRequests: $e");
      return null;
    }
  }

  @override
  Future<void> approverdrequest(
      {required Map<String, dynamic> data, String? approverId}) async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      final response = await _service.putRequest(
        "${EndPoint.assetApprovedUrl}$clientId/approver/$approverId",
        body: {
          ...data,
        },
      );

      return response;
    } catch (e) {
      LoggerService.log("Error in getAssetRequests: $e");
      return null;
    }
  }

  @override
  Future<List<dynamic>> fetchAssets(
      Map<String, dynamic> data, String clientId) async {
    try {
      final response = await _service.postRequest(
        "/auth/api/asset/client/$clientId/assets",
        body: data,
      );

      return response['assets'] ?? [];
    } on DioException catch (e) {
      final errorMessage = e.response?.data['error'] ?? 'Something went wrong';
      LoggerService.error("API Error: $errorMessage");
      throw errorMessage;
    } catch (e) {
      LoggerService.error("Unexpected Error: $e");
      throw 'Failed to fetch assets';
    }
  }
}