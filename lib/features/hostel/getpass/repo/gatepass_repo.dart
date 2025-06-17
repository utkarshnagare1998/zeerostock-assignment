
import 'package:dio/dio.dart';

import '../../../../utils/dependency_locator.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/networks/end_point.dart';
import '../../../../utils/networks/network_service.dart';
import '../model/getepass_reqeust_response.dart';
import '../model/getpass_response_model.dart';

class GatepassRepo {
  static final _instance = GatepassRepo._internal();
  GatepassRepo._internal();
  factory GatepassRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  /// get leave master data
  Future<GatepassResponse?> getAllGatepasses({
    required String clientId,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      GatepassResponse? gatepassResponse;

      final Map<String, dynamic> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };

      final response = await _service.getRequest(
        "${EndPoint.getAllGatepassesUrl}$clientId",
        queryParameters: queryParams,
      );
      
      gatepassResponse = GatepassResponse.fromJson(response);
      return gatepassResponse;
    } catch (e) {
      LoggerService.error("Error fetching gatepasses: $e");
      return null;
    }
  }
  //get leave request 
    Future<GatepassRequestResponse?> getAllGatepassesReqeust({required String clientId,Map<String,dynamic>? data}) async {
    try {
      GatepassRequestResponse? gatepassRequestResponse;

      final response = await _service.getRequest(
        "${EndPoint.getAllGatepassesUrl}$clientId/approvals",queryParameters: data
      );
      gatepassRequestResponse = GatepassRequestResponse.fromJson(response);
      return gatepassRequestResponse;
    } catch (e) {
      return null;
    }
  }



Future<bool> createGatepass(Map<String, dynamic> data) async {
  try {
    await _service.postRequest(EndPoint.getAllGatepassesUrl, body: data);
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
Future<bool> approveRejectGatepass({Map<String,dynamic>? data, String? clientId, String? gatepassId}) async {
  try {
    await _service.putRequest("${EndPoint.getAllGatepassesUrl}$clientId/approval/$gatepassId", body: data);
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

}
