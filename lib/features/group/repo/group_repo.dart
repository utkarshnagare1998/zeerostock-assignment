import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/mic/device_helper.dart';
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

  Future<GroupResponseModel?> getGroupData({required String? userId, String? orgnName}) async {
    try {
    String? deviceId = await DeviceHelper().getDeviceId();

      GroupResponseModel? groupReponseData;
      // Add query parameters
      Map<String, dynamic> queryParams = {
        "device_id": deviceId ?? "", // fallback to empty string if null
      };
      if (userId != null && userId.isNotEmpty) {
        queryParams['user_id'] = userId;
      }
      if (orgnName != null && orgnName.isNotEmpty) {
        queryParams['orgn_name'] = orgnName;
      }
      final response = await _service.getRequest(EndPoint.groupUrl,queryParameters: queryParams);
      groupReponseData = GroupResponseModel.fromJson(response);
      return groupReponseData;
    } catch (e) {
      return null;
    }
  }

  Future<bool> saveFirebaseToken(Map<String, dynamic> data) async {
    try {
      LoggerService.log("data := > $data");
      final response =
          await _service.postRequest(EndPoint.saveFirebaseToken, body: data);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<dynamic> getDeviceData({String? clientId}) async {
    try {
      String? deviceId = await DeviceHelper().getDeviceId();

      Map<String, dynamic> queryParams = {
        "device_id": deviceId ?? "",
      };

      final response = await _service.getRequest(
        "${EndPoint.getDeviceUrl}$clientId",
        queryParameters: queryParams,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }
}
