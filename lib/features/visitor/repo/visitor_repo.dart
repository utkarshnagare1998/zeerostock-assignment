import 'dart:developer';
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../leave/model/get_manager_response_model.dart';
import '../model/visitor_reponse_model_by_id.dart';
import '../model/visitor_response_model.dart';

class VisitorRepo {
  // Singleton pattern
  static final _instance = VisitorRepo._internal();
  factory VisitorRepo() => _instance;
  VisitorRepo._internal();
  
  final NetworkService _service = getIt<NetworkService>();

  // Get visitors with pagination and filter support
  Future<VisitorResponseModel?> getVisitorData({required Map<String, dynamic> data}) async {
    try {
      final Map<String, dynamic> queryParams = {
        "client_id": data["client_id"],
        if (data.containsKey("page")) "page": data["page"].toString(),
        if (data.containsKey("pageSize")) "pageSize": data["pageSize"].toString(),
        if (data.containsKey("startDate")) "startDate": data["startDate"],
        if (data.containsKey("endDate")) "endDate": data["endDate"],
      };

      final response = await _service.getRequest(
        EndPoint.createVisitorUrl,
        queryParameters: queryParams,
      );
      
      return VisitorResponseModel.fromJson(response);
    } catch (e) {
      log("Error fetching visitors: $e");
      return null;
    }
  }

  // Get visitor by ID
  Future<VisitorResponseModelById?> getVisitorDataById({required String visitorId}) async {
    try {
      final response = await _service.getRequest("${EndPoint.createVisitorUrl}$visitorId");
      return VisitorResponseModelById.fromJson(response);
    } catch (e) {
      log("Error fetching visitor by ID: $e");
      return null;
    }
  }

  // Update visitor status
  Future<bool> updateVisitor(Map<String, dynamic> body, String visitorId) async {
    try {
      await _service.putRequest("${EndPoint.updateVisitorUrl}/$visitorId", body: body);
      return true;
    } catch (e) {
      log("Error updating visitor: $e");
      return false;
    }
  }

  // Create new visitor
  Future<bool> createVisitor({required Map<String, dynamic> data}) async {
    try {
      await _service.postRequest(EndPoint.createVisitorUrl, body: data);
      return true;
    } catch (e) {
      log("Error creating visitor: $e");
      return false;
    }
  }

  // Get manager data
  Future<GetManagerResponseModel?> getManagerResponse() async {
    try {
      final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (clientId == null) throw Exception("Client ID not found");
      
      final response = await _service.getRequest("${EndPoint.getManagerResponseUrl}$clientId");
      return GetManagerResponseModel.fromJson(response);
    } catch (e) {
      log("Error fetching manager data: $e");
      return null;
    }
  }
}