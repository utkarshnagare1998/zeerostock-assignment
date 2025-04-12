import 'dart:developer';

import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/visitor/model/visitor_reponse_model_by_id.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../leave/model/get_manager_response_model.dart';
import '../model/visitor_response_model.dart';

class VisitorRepo {
  static final _instance = VisitorRepo._internal();
  VisitorRepo._internal();
  factory VisitorRepo() {
    return _instance;
  }

  NetworkService _service = getIt<NetworkService>();

  // Create Visitor API
  Future<void> createVisitor({required Map<String, dynamic> data}) async {
    try {
      final response =
          await _service.postRequest(EndPoint.createVisitorUrl, body: data);
      log("Visitor Created response: $response");
    } catch (e) {
      log("Error in Creating Visitor: $e");
    }
  }

  Future<VisitorResponseModel?> getVisitorData(
      {required Map<String, dynamic> data}) async {
    try {
      VisitorResponseModel? visitorResponseModel;
      Map<String, dynamic> queryParams = {"client_id": data["client_id"]};

      if (data.containsKey("startDate") && data.containsKey("endDate")) {
        queryParams["startDate"] = data["startDate"];
        queryParams["endDate"] = data["endDate"];
      }

      final response = await _service.getRequest(EndPoint.createVisitorUrl,
          queryParameters: queryParams);
      visitorResponseModel = VisitorResponseModel.fromJson(response);
      print("Vistor Response Data: $visitorResponseModel");
      return visitorResponseModel;
    } catch (e) {
      return null;
    }
  }

  Future<VisitorResponseModelById?> getVisitorDataById(
      {required String visitorId}) async {
    try {
      VisitorResponseModelById? visitorResponseModelById;
      final response = await _service.getRequest(
        "${EndPoint.createVisitorUrl}$visitorId",
      );
      visitorResponseModelById = VisitorResponseModelById.fromJson(response);
      print("Vistor Response Data: $visitorResponseModelById");
      return visitorResponseModelById;
    } catch (e) {
      return null;
    }
  }

  Future<bool> updateVisitor(
      Map<String, dynamic> body, String visitorId) async {
    try {
      final response = await _service
          .putRequest("${EndPoint.updateVisitorUrl}/$visitorId", body: body);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// get manager master data
  Future<GetManagerResponseModel?> getManagerResponse() async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      GetManagerResponseModel? getManagerResponseData;
      final response = await _service.getRequest(
        "${EndPoint.getManagerResponseUrl}$clientId",
      );
      getManagerResponseData = GetManagerResponseModel.fromJson(response);
      return getManagerResponseData;
    } catch (e) {
      return null;
    }
  }
}
