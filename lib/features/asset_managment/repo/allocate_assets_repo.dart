import 'package:dio/dio.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/network_service.dart';

abstract class IAllocateAssetsRepo {
  Future<List<dynamic>> assetAllocate(
      {Map<String, dynamic>? data, String? clientId});
  Future<bool> assignAsset({Map<String, dynamic>? data, String? clientId});
  Future<List<dynamic>> gettingAssetAllRequests(
      {Map<String, dynamic>? data, String? clientId});
}

class AllocateAssetsRepo implements IAllocateAssetsRepo {
  static final _instance = AllocateAssetsRepo._internal();
  AllocateAssetsRepo._internal();
  factory AllocateAssetsRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<List<dynamic>> assetAllocate(
      {Map<String, dynamic>? data, String? clientId}) async {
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

  @override
  Future<bool> assignAsset(
      {Map<String, dynamic>? data, String? clientId}) async {
    try {
       await _service
          .postRequest("/auth/api/asset/client/$clientId/assign", body: data);
      return true;
    } on DioException catch (e) {
      final errorMessage = e.response?.data['error'] ?? 'Something went wrong';
      LoggerService.error("API Error: $errorMessage");
      throw errorMessage;
    } catch (e) {
      LoggerService.error("Unexpected Error: $e");
      throw 'Failed to assign asset';
    }
  }

  @override
  Future<List<dynamic>> gettingAssetAllRequests(
      {Map<String, dynamic>? data, String? clientId}) async {
    try {
      final response = await _service.postRequest(
        "/auth/api/asset-request/client/$clientId/requests",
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
