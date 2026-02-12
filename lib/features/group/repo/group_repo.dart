import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/mic/device_helper.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/group_reponse_model.dart';


abstract class IGroupRepo {
  Future<GroupResponseModel?> getGroupData({required String? userId, String? orgnName, int? page, int? limit});
  Future<bool> saveFirebaseToken(Map<String, dynamic> data);
  Future<dynamic> getDeviceData({String? clientId});
}

class GroupRepo implements IGroupRepo {
  static final GroupRepo _instance = GroupRepo._internal();
  GroupRepo._internal();
  factory GroupRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<GroupResponseModel?> getGroupData({required String? userId, String? orgnName, int? page, int? limit}) async {
    try {
      String? deviceId = await DeviceHelper().getDeviceId();
      Map<String, dynamic> queryParams = {
        "device_id": deviceId ?? "",
      };
      if (userId != null && userId.isNotEmpty) {
        queryParams['user_id'] = userId;
      }
      if (orgnName != null && orgnName.isNotEmpty) {
        queryParams['k'] = orgnName;
      }

      if (page != null) {
        queryParams['page'] = page.toString();
      }
      if (limit != null) {
        queryParams['limit'] = limit.toString();
      }

      final response = await _service.getRequest(EndPoint.groupUrl, queryParameters: queryParams);
      return GroupResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> saveFirebaseToken(Map<String, dynamic> data) async {
    try {
      LoggerService.log("data := > $data");
      await _service.postRequest(EndPoint.saveFirebaseToken, body: data);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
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
