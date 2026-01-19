import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/networks/app_interceptor.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/profile_data_saver_helper.dart';
import '../model/admission_details_response_model.dart';
import '../model/profile_user_model.dart';

abstract class IProfileRepo {
  Future<ProfileUserModel?> getProfileUserData({String? clientId});
  Future<AdmissionDetailsResponseModel?> getAdmissionUserData({String? clientId, String? userId});
  Future<void> updateProfileUserData(Map<String, dynamic> data, String uuid, String clientId);
    Future<bool> userAvailability(String clientId, String userId, int availability);
}

class ProfileRepo implements IProfileRepo {
  static final ProfileRepo _instance = ProfileRepo._internal();
  ProfileRepo._internal();
  factory ProfileRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();
  final ProfileDataSaverHelper _dataSaver = ProfileDataSaverHelper();

  @override
  Future<ProfileUserModel?> getProfileUserData({String? clientId}) async {
    String userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
    String id = clientId ?? GetStorage().read(LocalStorageKeyStrings.clientId).toString();

    try {
      LoggerService.log("Fetching profile data for user ID: $userId");

      final response = await _service.getRequest(
        "${EndPoint.profileUserUrl}client/$id/user/$userId",
      );

      LoggerService.log("Got response from API");

      if (response == null || response['user'] == null) {
        LoggerService.log("Invalid response structure - missing user data");
        return null;
      }

      Map<String, dynamic> userData = response['user'];

      final String userStatus = userData['status'].toString().trim() ?? "";

      if (userStatus.toLowerCase() == "inactive") {
        ToastServices.error("Error !","User is inactive — logging out...");
        logout();
        return null;
      }

      _dataSaver.saveAllProfileData(userData);

      LoggerService.log("Profile data processed successfully");

      return ProfileUserModel.fromJson(response);

    } catch (e) {
      LoggerService.log("Error in getProfileUserData: $e");
      return null;
    }
  }

  @override
  Future<AdmissionDetailsResponseModel?> getAdmissionUserData({String? clientId, String? userId}) async {
    try {
      String id = clientId ?? 
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      String userIds = userId ?? 
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
      
      Map<String, dynamic> data = {"user_id": userIds, "client_id": id};
      
      // Print for debugging
      LoggerService.log("Fetching admission data with params: $data");
      LoggerService.log("Endpoint URL: ${EndPoint.admissionDetailsUrl}");
      
      try {
        final response = await _service.getRequest(
          "${EndPoint.admissionDetailsUrl}$id/getaddmissionbyuserid",
          queryParameters: data
        );
        
        LoggerService.log("API Response: $response");
        
        // Check if the response contains the admission data before storing
        if (response != null && 
            response['success'] == true && 
            response['admission'] != null) {
          
          final admissionData = response['admission'];
          
          _dataSaver.saveAdmissionDetails(admissionData);
          
          return AdmissionDetailsResponseModel.fromJson(response);
        } else {
          LoggerService.log("Failed to get valid admission data from response: $response");
          return null;
        }
      } on DioException catch (dioError) {
        LoggerService.log("DioException in API call: ${dioError.message}");
        LoggerService.log("Status code: ${dioError.response?.statusCode}");
        LoggerService.log("Response data: ${dioError.response?.data}");
        
        // Error handling suggestions:
        if (dioError.response?.statusCode == 404) {
          LoggerService.log("SOLUTION: Verify that the endpoint URL is correct. Check for typos in endpoint name");
        }
        
        return null;
      }
    } catch (e) {
      LoggerService.log("Error in getAdmissionUserData: $e");
      return null;
    }
  }

  @override
  Future<void> updateProfileUserData(
      Map<String, dynamic> data, String uuid, String clientId) async {
    try {
      final response = await _service
          .putRequest("${EndPoint.profileUserUrl}client/$clientId/users/$uuid", body: data);
      LoggerService.log(
          "Profile update response: ${response.toString().substring(0, 100)}...");
    } catch (e) {
      LoggerService.log("Error updating profile data: $e");
    }
  }
  
   @override
  Future<bool> userAvailability(String clientId, String userId, int availability) async {
    try {      
      final Map<String, dynamic> data = {
        "user_availability": availability,
      };
      
      final response = await _service.putRequest(
        "${EndPoint.profileUserUrl}client/$clientId/user/$userId/update-availability",
        body: data,
      );
      
      if (response != null) {
        return true;
      }
      return false;
    } catch (e) {
      LoggerService.log("Error updating user availability: $e");
      return false;
    }
  }
}