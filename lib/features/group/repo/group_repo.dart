import 'package:flutter/material.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/group_reponse_model.dart';

class GroupRepo {
  static final _instance = GroupRepo._internal();
  GroupRepo._internal();
  factory GroupRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  Future<GroupResponseModel?> getGroupData({required String? userId}) async {
    try {
      GroupResponseModel? groupReponseData;
      debugPrint("Fetching data from: ${EndPoint.groupUrl}/$userId");
      final response = await _service.getRequest(EndPoint.groupUrl,
          baseUrl: EndPoint.appBaseUrl);
      debugPrint("API Response: $response");
      groupReponseData = GroupResponseModel.fromJson(response);
      debugPrint("return response");
      return groupReponseData;
    } catch (e) {
      return null;
    }
  }
}
