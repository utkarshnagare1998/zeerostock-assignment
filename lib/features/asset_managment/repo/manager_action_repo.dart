import 'package:dio/dio.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/repair_asset_request_detail_response.dart';

abstract class IManagerActionRepo {
  Future<Map<String, dynamic>> repairAssetRequestDetail(
      {required String clientId, Map<String, dynamic>? data});

  Future<RepairAssetRequestDetailResponse?> getRepairAssetRequestDetail({
    required String clientId,
    required String requestId,
  });

  Future<Map<String, dynamic>> markAssetAsRepaired({
    required String clientId,
    required String requestId,
    String? assetId,
    String? requesterId,
  });

  Future<bool> createAllocation(Map<String, dynamic>? data, String clientId);
}

class ManagerActionRepo implements IManagerActionRepo {
  static final _instance = ManagerActionRepo._internal();
  ManagerActionRepo._internal();
  factory ManagerActionRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<Map<String, dynamic>> repairAssetRequestDetail(
      {required String clientId, Map<String, dynamic>? data}) async {
    try {
      final response = await _service.postRequest(
        "${EndPoint.assetRequestdetail}$clientId",
        body: data,
      );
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
  Future<RepairAssetRequestDetailResponse?> getRepairAssetRequestDetail({
    required String clientId,
    required String requestId,
  }) async {
    try {
      final response = await _service.getRequest(
        "/auth/api/asset-request-detail/client/$clientId/detail/$requestId",
      );
      return RepairAssetRequestDetailResponse.fromJson(response);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }
      final errorMessage =
          e.response?.data["message"] ?? e.message ?? 'Something went wrong';
      LoggerService.error("API Error: $errorMessage");
      return null;
    } catch (e) {
      LoggerService.error("Unexpected Error: $e");
      return null;
    }
  }

  @override
  Future<Map<String, dynamic>> markAssetAsRepaired({
    required String clientId,
    required String requestId,
    String? assetId,
    String? requesterId,
  }) async {
    try {
      final response = await _service.putRequest(
        "/auth/api/asset-request/client/$clientId/request/$requestId",
        body: {
          "status": "repaired",
          if (assetId != null) "asset_id": assetId,
          if (requesterId != null) "requester_id": requesterId,
        },
      );
      return {
        "success": true,
        "message": response["message"] ?? "Asset marked as repaired successfully",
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
  Future<bool> createAllocation(
      Map<String, dynamic>? data, String clientId) async {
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
}
