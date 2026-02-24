import 'package:dio/dio.dart';
import 'package:office_book_app/features/asset_managment/model/asset_request_details_model.dart';
import 'package:office_book_app/features/asset_managment/widget/asset_request_details_dialog.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/get_all_checkout_requests.dart';
import '../model/get_allocation_qauntity_model.dart';
import '../model/get_approved_checkout_requests_model.dart';
import '../model/get_asset_category_model.dart';
import '../model/get_checkout_by_id_response.dart';
import '../model/get_checkout_requests_names.dart';
import '../model/get_asset_in_out_logs_model.dart';

abstract class INewAssetCheckoutRepo {
  Future<Map<String, dynamic>> createCheckoutRequest(
      {Map<String, dynamic> data, required String clientId});
  Future<GetAllCheckoutRequest?> getAllCheckoutRequest({
    required String clientId,
    int page = 1,
    int limit = 10,
    Map<String, dynamic>? data,
  });
  Future<GetCheckoutRequestNames?> getAssetCheckoutNames(
      {required String clientId,
      required int page,
      required int limit,
      required String userId,
      String? status});

  Future<AssetRequestDetailsModel?> getAssetDetailsData(
      {required String clientId, required String requestId});
  Future<GetAllocationQauntityResponseModel> getAllocationQuantityDetails(
      {required String clientId, required String asstesTypeId});
  Future<AssetCategoryResponceModel?> getAssetCategoryDetails(
      {required String clientId, required String assetTypeId});
  Future<GetCheckoutsByIdResponse?> getCheckoutbyCheckoutId(
      {required String clientId, required String checkoutId});
  Future<bool> updateCheckoutRequest(
      {String? requestId, String? clientId, Map<String, dynamic>? data});
  Future<bool> deleteCheckoutRequest(
      {required String clientId, required String requestId});
  Future<GetApprovedCheckoutRequestsModel?> getApprovedCheckoutsDetails(
      {required String clientId, Map<String, dynamic>? data});
  Future<Map<String, dynamic>> assetCheckInOut(
      String clientId, Map<String, dynamic> assetInOutData);
  Future<GetAssetInOutLogsModel?> getAssetInOutLogs(
      {required String clientId, Map<String, dynamic>? data});
}

class NewAssetCheckoutRepo implements INewAssetCheckoutRepo {
  static final _instance = NewAssetCheckoutRepo._internal();
  NewAssetCheckoutRepo._internal();
  factory NewAssetCheckoutRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<Map<String, dynamic>> createCheckoutRequest({
    Map<String, dynamic>? data,
    required String clientId,
  }) async {
    try {
      final response = await _service.postRequest(
        "/auth/api/asset-checkout/client/$clientId/checkout",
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
  Future<GetAllCheckoutRequest?> getAllCheckoutRequest({
    required String clientId,
    int page = 1,
    int limit = 10,
    Map<String, dynamic>? data,
  }) async {
    try {
      Map<String, dynamic> requestData = {
        'page': page,
        'limit': limit,
        if (data != null) ...data,
      };
      LoggerService.log("API Request - Data: $requestData");

      final response = await _service.postRequest(
          "/auth/api/asset-checkout/client/$clientId/checkouts",
          body: requestData);

      LoggerService.log("API Response: $response");
      return GetAllCheckoutRequest.fromJson(response);
    } catch (e) {
      LoggerService.log("Error fetching asset checkout requests: $e");
      return null;
    }
  }

  @override
  @override
  Future<GetCheckoutRequestNames?> getAssetCheckoutNames(
      {required String clientId, required int page, required int limit , required String userId , String? status}) async {
    try {
      Map<String, dynamic> data = {'page': page, 'limit': limit , 'user_id': userId , 'status':status};
      final response = await _service
          .postRequest("/auth/api/asset/client/$clientId/asset-allocations", body: data);
      return GetCheckoutRequestNames.fromJson(response);
    } catch (e) {
      ToastServices.error("error", "Error to Fetching asset Checkout Names");
      return null;
    }
  }

  @override
  Future<AssetRequestDetailsModel?> getAssetDetailsData(
      {required String clientId, required String requestId}) async {
    try {
      final response = await _service.getRequest(
        "/auth/api/asset-request/client/$clientId/request/$requestId",
      );
      return AssetRequestDetailsModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }
  @override
  Future<GetAllocationQauntityResponseModel> getAllocationQuantityDetails(
      {required String clientId, required String asstesTypeId}) async {
    try {
      final response = await _service.getRequest(
        "/auth/api/asset-request-detail/client/$clientId/asset_type/$asstesTypeId/allocation-qauntity",
      );
      return GetAllocationQauntityResponseModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }
  @override
  Future<AssetCategoryResponceModel?> getAssetCategoryDetails(
      {required String clientId, required String assetTypeId}) async {
    try {
      Map<String, dynamic> data = {
        'asset_category_id': assetTypeId,
        "status": "available"
      };
      final response = await _service.postRequest(
        "auth/api/asset/client/$clientId/assets",
        body: data,
      );
      return AssetCategoryResponceModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<GetCheckoutsByIdResponse?> getCheckoutbyCheckoutId(
      {required String clientId, required String checkoutId}) async {
    try {
      final response = await _service.getRequest(
        "/auth/api/asset-checkout/client/$clientId/checkout/$checkoutId",
      );
      return GetCheckoutsByIdResponse.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> updateCheckoutRequest(
      {String? requestId, String? clientId, Map<String, dynamic>? data}) async {
    try {
      await _service.putRequest(
          "/auth/api/asset-checkout/client/$clientId/checkout/$requestId",
          body: data);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> deleteCheckoutRequest(
      {required String clientId, required String requestId}) async {
    try {
      await _service.deleteRequest(
          "/auth/api/asset-checkout/client/$clientId/checkout/$requestId");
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
  Future<GetApprovedCheckoutRequestsModel?> getApprovedCheckoutsDetails(
      {required String clientId, Map<String, dynamic>? data}) async {
    try {
      final response = await _service.postRequest(
        "/auth/api/asset-checkout/client/$clientId/approved-checkouts",
        body: data,
      );
      return GetApprovedCheckoutRequestsModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Map<String, dynamic>> assetCheckInOut(
      String clientId, Map<String, dynamic> assetInOutData) async {
    try {
      final response = await _service.postRequest(
        '/auth/api/asset-log/client/$clientId/asset-in-out-log',
        body: assetInOutData,
      );
      return {
        "success": true,
        "message": response?["message"] ?? "Asset status updated successfully",
      };
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data["message"] ?? e.message ?? 'Something went wrong';
      return {"success": false, "message": errorMessage};
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  @override
  Future<GetAssetInOutLogsModel?> getAssetInOutLogs(
      {required String clientId, Map<String, dynamic>? data}) async {
    try {
      final response = await _service.postRequest(
        "/auth/api/asset-log/client/$clientId/asset-in-out-logs",
        body: data,
      );
      return GetAssetInOutLogsModel.fromJson(response);
    } catch (e) {
      LoggerService.log("Error fetching asset in out logs: $e");
      return null;
    }
  }
}
