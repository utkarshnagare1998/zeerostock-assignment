import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/app_version_model_response.dart';
import '../model/get_user_model_repsponse.dart';
import '../model/get_user_permission_response.dart';

class BottomBarRepo {
  static final _instance = BottomBarRepo._internal();
  BottomBarRepo._internal();
  factory BottomBarRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  Future<GetUserModelResponse?> getBottomModel(
      {required String? clienId}) async {
    try {
      GetUserModelResponse? getUserModelResponse;
      final response = await _service.getRequest(
        "${EndPoint.groupUrl}/$clienId/modules",
      );
      LoggerService.log("sucessed");
      getUserModelResponse = GetUserModelResponse.fromJson(response);
      return getUserModelResponse;
    } catch (e) {
      return null;
    }
  }

  Future<UserPermissionResponseModel?> getBottomeUserPermission(
      {required String? clienId,required String? roleId}) async {
    try {
      UserPermissionResponseModel? userPermissionResponseModel;
      final response = await _service.getRequest(
        "${EndPoint.getUserRolePermission}$clienId/role/$roleId",
      );
      LoggerService.log("sucessed");
      userPermissionResponseModel =
          UserPermissionResponseModel.fromJson(response);
      return userPermissionResponseModel;
    } catch (e) {
      return null;
    }
  }

  Future<AppVersionModelResponse?> getAppVersionCheck() async {
    try {
      AppVersionModelResponse? appVersionModelResponse;
      final response = await _service.getRequest(
        EndPoint.getAppVersionCheckUrl,
      );
      // final mockResponse = {
      //   "success": true,
      //   "data": [
      //     {
      //       "id": "06f891a3-c570-490c-93ce-fce0e645e852",
      //       "app_name": "erp",
      //       "platform": "android",
      //       "latest_version": "2.0.1",
      //       "min_supported_version": "2.0.1",
      //       "updateRequired": true,
      //       "storeUrl": "https://play.google.com/store/apps/details?id=com.office.book.app"
      //     },
      //       {
      //         "id": "06f891a3-c570-490c-93ce-fce0e645e852",
      //         "app_name": "schoolbook",
      //         "platform": "ios",
      //         "latest_version": "1.01",
      //         "min_supported_version": "2.0.1",
      //         "updateRequired": true,
      //         "storeUrl": "https://play.google.com/store/apps/details?id=com.office.book.app"
      //       }
      //   ]
      // };
      appVersionModelResponse = AppVersionModelResponse.fromJson(response);
      return appVersionModelResponse;
    } catch (e) {
      return null;
    }
  }
}
