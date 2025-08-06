import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/bottom_nav_bar/model/date_format_model.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/mic/device_helper.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/app_version_model_response.dart';
import '../model/get_user_model_repsponse.dart';
import '../model/get_user_permission_response.dart';

abstract class BottomRepo {
  Future<GetUserModelResponse?> getBottomModel({required String? clienId});
  Future<UserPermissionResponseModel?> getBottomUserPermission({
    required String? clienId,
    required String? roleId,
  });
  Future<AppVersionModelResponse?> getAppVersionCheck();
  Future<DateFormatDeviceCheck?> dateformatDeviceCheck();
}

/// Singleton implementation of BottomRepo
class BottomRepoImpl implements BottomRepo {
  static final BottomRepoImpl _instance = BottomRepoImpl._internal();
  BottomRepoImpl._internal();
  factory BottomRepoImpl() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<GetUserModelResponse?> getBottomModel(
      {required String? clienId}) async {
    try {
      final response =
          await _service.getRequest("${EndPoint.groupUrl}/$clienId/modules");
      LoggerService.log("getBottomModel success");
      return GetUserModelResponse.fromJson(response);
    } catch (e, stackTrace) {
      LoggerService.log("getBottomModel failed: $e\n$stackTrace");
      return null;
    }
  }

  @override
  Future<UserPermissionResponseModel?> getBottomUserPermission({
    required String? clienId,
    required String? roleId,
  }) async {
    try {
      final response = await _service
          .getRequest("${EndPoint.getUserRolePermission}$clienId/role/$roleId");
      LoggerService.log("getBottomUserPermission success");
      return UserPermissionResponseModel.fromJson(response);
    } catch (e, stackTrace) {
      LoggerService.log("getBottomUserPermission failed: $e\n$stackTrace");
      return null;
    }
  }

  @override
  Future<AppVersionModelResponse?> getAppVersionCheck() async {
    try {
      final response =
          await _service.getRequest(EndPoint.getAppVersionCheckUrl);
      LoggerService.log("getAppVersionCheck success");
      return AppVersionModelResponse.fromJson(response);
    } catch (e, stackTrace) {
      LoggerService.log("getAppVersionCheck failed: $e\n$stackTrace");
      return null;
    }
  }

  @override
  Future<DateFormatDeviceCheck?> dateformatDeviceCheck() async {
    try {
      final deviceId = await DeviceHelper().getDeviceId();
      if (deviceId == null) {
        LoggerService.log("dateformatDeviceCheck failed: Device ID is null");
        return null;
      }

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId == null) {
        LoggerService.log("dateformatDeviceCheck failed: Client ID is null");
        return null;
      }

      final endpoint = "${EndPoint.dateFormatDeviceCheck}$deviceId/setup";

      final requestBody = {
        "client_id": clientId,
      };

      final response = await _service.putRequest(endpoint, body: requestBody);
      LoggerService.log("dateformatDeviceCheck success");
      return DateFormatDeviceCheck.fromJson(response);
    } catch (e, stackTrace) {
      LoggerService.log("dateformatDeviceCheck failed: $e\n$stackTrace");
      return null;
    }
  }
}