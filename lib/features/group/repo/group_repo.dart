import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/group_reponse_model.dart';
import '../model/user_role_response.dart';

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
      final response = await _service.getRequest(
        EndPoint.groupUrl,
      );
      groupReponseData = GroupResponseModel.fromJson(response);
      return groupReponseData;
    } catch (e) {
      return null;
    }
  }

  Future<UserRoleResponseModel?> getUserRole(
      {required String? clientId}) async {
    try {
      UserRoleResponseModel? userRoleResponseModel;
      final response = await _service.getRequest(
        "${EndPoint.userRoleUrl}$clientId",
      );
      userRoleResponseModel = UserRoleResponseModel.fromJson(response);
      GetStorage().write(LocalStorageKeyStrings.userRole,
          userRoleResponseModel.name.toString());
      return userRoleResponseModel;
    } catch (e) {
      return null;
    }
  }

  Future<bool> saveFirebaseToken(Map<String, dynamic> data) async {
    try {
      print("data := > $data");
      final response =
          await _service.postRequest(EndPoint.saveFirebaseToken, body: data);
      return true;
    } catch (e) {
      return false;
    }
  }
}
