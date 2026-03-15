import 'package:dio/dio.dart';
import 'package:office_book_app/features/bottom_nav_bar/model/date_format_model.dart';
import 'package:office_book_app/utils/mic/device_helper.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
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
  Future<DateFormatDeviceCheck?> dateformatDeviceCheck( String ?clienId);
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
    const int maxAttempts = 3;
    int attempt = 0;
    dynamic lastError;
 
    while (attempt < maxAttempts) {
      attempt++;
      try {
        LoggerService.log("getBottomUserPermission attempt $attempt/$maxAttempts");
        final response = await _service
            .getRequest("${EndPoint.getUserRolePermission}$clienId/role/$roleId");
        LoggerService.log("getBottomUserPermission success on attempt $attempt");
        return UserPermissionResponseModel.fromJson(response);
      } catch (e, stackTrace) {
        lastError = e;
        LoggerService.log(
            "getBottomUserPermission failed on attempt $attempt: $e\n$stackTrace");
        if (attempt >= maxAttempts) {
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 120));
      }
    }
 
    LoggerService.log("getBottomUserPermission exhausted retries: $lastError");
    return null;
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
Future<DateFormatDeviceCheck?> dateformatDeviceCheck(String? clientId) async {
  try {
    final deviceId = await DeviceHelper().getDeviceId();
    if (deviceId == null) {
      LoggerService.log("dateformatDeviceCheck failed: Device ID is null");
      return null;
    }
 
    final endpoint = "${EndPoint.dateFormatDeviceCheck}$deviceId/setup";
 
    final requestBody = {
      "client_id": clientId,
    };
 
    final response = await _service.putRequest(endpoint, body: requestBody);
    LoggerService.log("dateformatDeviceCheck success");
    return DateFormatDeviceCheck.fromJson(response);
  } on DioError catch (dioError) {
    if (dioError.response != null && dioError.response?.data is Map) {
      String? errorMessage;
      if (dioError.response?.data['message'] != null) {
        errorMessage = dioError.response?.data['message'];
      } else if (dioError.response?.data['error'] != null) {
        errorMessage = dioError.response?.data['error'];
      }
       if (errorMessage != null) {
    LoggerService.log("dateformatDeviceCheck failed: $errorMessage");
    ToastServices.error("Device Error", errorMessage);
      } else {
        LoggerService.log("dateformatDeviceCheck failed: No error message in response");
      }
      } else {
       LoggerService.log("dateformatDeviceCheck failed: ${dioError.message}");
       }  
    return null;
  } catch (e, stackTrace) {
    LoggerService.log("dateformatDeviceCheck failed: $e\n$stackTrace");
    return null;
  }
}
 
}