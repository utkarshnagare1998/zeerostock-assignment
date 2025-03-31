import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/profile_user_model.dart';

class ProfileRepo {
  static final ProfileRepo _instance = ProfileRepo._internal();
  ProfileRepo._internal();
  factory ProfileRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  Future<ProfileUserModel?> getProfileUserData(
      {required Map<String, dynamic> data}) async {
    String userId =
        GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
    try {
      final response = await _service.getRequest(
          "${EndPoint.profileUserUrl} $userId",
          queryParameters: data);
      return ProfileUserModel.fromJson(response);
    } catch (e) {
      print("Error fetching profile data: \$e");
      return null;
    }
  }
}
