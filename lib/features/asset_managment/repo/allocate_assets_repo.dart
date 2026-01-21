import 'dart:io';
import 'package:dio/dio.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/network_service.dart';

abstract class IAllocateAssetsRepo {
  Future<List<dynamic>> assetAllocate(
      {Map<String, dynamic>? data, String? clientId});
  Future<bool> assignAsset({
    Map<String, dynamic>? data,
    String? clientId,
    File? imageFile,
    bool isUpdate = false, 
  });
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
  Future<bool> assignAsset({
    Map<String, dynamic>? data,
    String? clientId,
    File? imageFile,
    bool isUpdate = false,
  }) async {
    try {
      await _service.postFormDataRequest(
        "/auth/api/asset/client/$clientId/assign",
        data: data ?? {},
        imageFile: imageFile,
      );
      return true;
    } catch (e) {
      String errorMsg = 'Failed to assign asset';
      if (e is DioException && e.response?.data is Map) {
        errorMsg = e.response!.data['error'] ??
            e.response!.data['message'] ??
            errorMsg;
      } else if (e is Exception) {
        errorMsg = e.toString().replaceAll('Exception: ', '');
      }
      throw errorMsg;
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

      return response['assets'] ?? [] ;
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
