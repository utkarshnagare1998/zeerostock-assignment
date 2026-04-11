// asset_repo.dart
import 'package:dio/dio.dart';
import '../model/get_asset_allocation_response_model.dart';
import '../../../../utils/dependency_locator.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/networks/network_service.dart';
import '../model/asset_response_model.dart';
import '../model/asset_user_response_model.dart' hide Datum;
import '../model/asset_allocation_response_model.dart' hide Datum;
import '../model/get_asset_user_response.dart' hide Datum;
import '../model/my_asset_response_model.dart' hide Datum;
import '../model/get_users_data_response_model.dart';

abstract class IAssetRepo {
  Future<AssetResponse?> getAllAssetMappings({
    required String clientId,
    int page = 1,
    int limit = 10,
    
  });

  Future<AssetUserResponseModel?> getAllAssetUsers({
    required String clientId,
    int page = 1,
    int limit = 20,
    Map<String, dynamic>? data,
  });

  Future<List<dynamic>> fetchAssets(Map<String, dynamic> data, String clientId);
  Future<bool> createAllocation(Map<String, dynamic> data, String clientId);
  Future<GetAssetAllocationResponseModel?> getAllocationsByRequestId(
      {required String id, required String clientId});

  Future<AssetAllocationResponseModel?> getAssetAllocationsByRequestId({
    required String assetCategoryId,
    required String clientId,
    int page = 1,
    int limit = 100,
    String? status,
    String? userId,
  });
  Future<GetAssetUserResponse?> getAssetUsers(
  {required String clientId, int page = 1, int limit = 100, Map<String, dynamic>? data});

  Future<GetUsersDataResponseModel?> getAssetUsersData(
  {required String clientId, int page = 1, int limit = 10, Map<String, dynamic>? data});

   Future<MyAssetResponseModel?> myAssetList(
      {required String clientId, required int page, required int limit , required String userId , String? status,String? search});
}

class AssetRepo implements IAssetRepo {
  static final _instance = AssetRepo._internal();
  AssetRepo._internal();
  factory AssetRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<AssetResponse?> getAllAssetMappings({
    required String clientId,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final Map<String, dynamic> requestBody = {
        'page': page,
        'limit': limit,
      };

      final response = await _service.postRequest(
        "/auth/api/asset/client/$clientId/asset-mapping",
        body: requestBody,
      );

      return AssetResponse.fromJson(response);
    } catch (e) {
      LoggerService.error("Error fetching asset mappings: $e");
      return null;
    }
  }

  @override
  Future<AssetUserResponseModel?> getAllAssetUsers({
    required String clientId,
    int page = 1,
    int limit = 20,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await _service.getRequest(
        "/auth/api/users/client/$clientId/users",
        queryParameters: data,
      );
      return AssetUserResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<GetAssetUserResponse?> getAssetUsers(
      {required String clientId,
      int page = 1,
      int limit = 100,
      Map<String, dynamic>? data}) async {
    try {
      final response = await _service.getRequest(
        "/auth/api/users/client/$clientId/asset/users",queryParameters: data
      );
      return GetAssetUserResponse.fromJson(response);
    } catch (e) {
      return null;
    }
  }
@override
Future<GetUsersDataResponseModel?> getAssetUsersData({
  required String clientId,
  int page = 1,
  int limit = 10,
  Map<String, dynamic>? data,
}) async {
  try {
    final response = await _service.getRequest(
      "/auth/api/users/client/$clientId/asset/users",
      queryParameters: {
        'page': page.toString(),
        'limit': '100',
        'status': 'active',
        'excludeCandidate': 'false',
        if (data != null)
          ...data.map((key, value) => MapEntry(key, value.toString())),
      },
    );

    if (response == null) return null;
    return GetUsersDataResponseModel.fromJson(response);
  } catch (e) {
    LoggerService.log("getAssetUsersData error: $e");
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

  @override
  Future<bool> createAllocation(
      Map<String, dynamic> data, String clientId) async {
    try {
      await _service.postRequest("/auth/api/asset/client/$clientId/assign",
          body: data);
      return true;
    } on DioException catch (e) {
      final errorMessage = e.response?.data['error'] ?? 'Something went wrong';
      LoggerService.error("API Error: $errorMessage");
      throw errorMessage;
    } catch (e) {
      LoggerService.error("Unexpected Error: $e");
      throw 'Failed to create allocation';
    }
  }

  @override
  Future<GetAssetAllocationResponseModel?> getAllocationsByRequestId(
      {required String id, required String clientId}) async {
    try {
      final response = await _service.getRequest(
        "/auth/api/asset/client/$clientId/asset-mapping/$id",
      );
      return GetAssetAllocationResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<AssetAllocationResponseModel?> getAssetAllocationsByRequestId({
    required String assetCategoryId,
    required String clientId,
    String? status,
    String? userId,
    int page = 1,
    int limit = 100,
  }) async {
    try {
      final Map<String, dynamic> requestBody = {
        'page': page,
        'limit': limit,
        'asset_category_id': assetCategoryId,
        'status': status,
         'user_id': userId,

      };

      final response = await _service.postRequest(
        "/auth/api/asset/client/$clientId/asset-mapping",
        body: requestBody,
      );

      return AssetAllocationResponseModel.fromJson(response);
    } catch (e) {
      LoggerService.error("Error fetching asset allocations: $e");
      return null;
    }
  }
   
   @override
   Future<MyAssetResponseModel?> myAssetList({
    required String clientId,
    required int page,
    required int limit,
    required String userId,
    String? status,String? search
  }) async {
    try {
      Map<String, dynamic> data = {
        'page': page,
        'limit': limit,
        'user_id': userId,
        'status': status,
        if (search != null && search.isNotEmpty) 'k': search,
      };

      final response = await _service.postRequest(
        "/auth/api/asset/client/$clientId/asset-allocations",
        body: data,
      );

      if (response == null) {
        return null;
      }
      return  MyAssetResponseModel.fromJson(response);
      
    } catch (e) {
      rethrow;
    }
  }
}
