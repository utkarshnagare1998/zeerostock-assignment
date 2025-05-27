
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/get_user_model_repsponse.dart';
import '../model/get_user_permission_response.dart';

class BottomBarRepo {
  static final _instance = BottomBarRepo._internal();
  BottomBarRepo._internal();
  factory BottomBarRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  Future<GetUserModelResponse?> getBottomModel({required String? clienId}) async {
    try {
      GetUserModelResponse? getUserModelResponse;
      final response = await _service.getRequest(
        "${EndPoint.groupUrl}/$clienId/modules",
      );
      print("sucessed");
      getUserModelResponse = GetUserModelResponse.fromJson(response);
      return getUserModelResponse;
    } catch (e) {
      return null;
    }
  }
    Future<UserPermissionResponseModel?> getBottomeUserPermission({required String? roleId}) async {
    try {
      UserPermissionResponseModel? userPermissionResponseModel;
      final response = await _service.getRequest(
        "${EndPoint.getUserRolePermission}/$roleId",
      );
      print("sucessed");
      userPermissionResponseModel = UserPermissionResponseModel.fromJson(response);
      return userPermissionResponseModel;
    } catch (e) {
      return null;
    }
  }

}
