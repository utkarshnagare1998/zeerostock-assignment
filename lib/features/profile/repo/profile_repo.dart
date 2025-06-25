import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/profile_user_model.dart';

class ProfileRepo {
  static final ProfileRepo _instance = ProfileRepo._internal();
  ProfileRepo._internal();
  factory ProfileRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();
Future<ProfileUserModel?> getProfileUserData({String? clientId}) async {
  String userId =
      GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
  String id = clientId ??
      GetStorage().read(LocalStorageKeyStrings.clientId).toString();

  try {
    LoggerService.log("Fetching profile data for user ID: $userId");
    final response = await _service.getRequest(
      "${EndPoint.profileUserUrl}client/$id/user/$userId",
    );

    LoggerService.log("Got response from API");

    // Handle profile image
    if (response.containsKey('profile_image') &&
        response['profile_image'] != null &&
        response['profile_image'].toString().isNotEmpty) {
      String profileImageUrl = response['profile_image'].toString();
      GetStorage()
          .write(LocalStorageKeyStrings.profileImage, profileImageUrl);
      LoggerService.log("Stored profile image URL: $profileImageUrl");
    } else {
      LoggerService.log("No profile image found in response");
    }

    // Handle user name
    if ((response.containsKey('first_name') && response['first_name'] != null && response['first_name'].toString().isNotEmpty) ||
        (response.containsKey('last_name') && response['last_name'] != null && response['last_name'].toString().isNotEmpty)) {
      
      String firstName = response['first_name']?.toString() ?? '';
      String lastName = response['last_name']?.toString() ?? '';
      String fullName = "$firstName $lastName".trim();

      GetStorage().write(LocalStorageKeyStrings.userName, fullName);
      LoggerService.log("Stored user Profile Name: $fullName");

    } else {
      LoggerService.log("No valid name found in response");
    }

    // Handle user_mappings - NEW APPROACH: Store data for current client only
    if (response.containsKey('user_mappings') &&
        response['user_mappings'] is List &&
        response['user_mappings'].isNotEmpty) {
      
      // Get the current client ID from storage
      String storedClientId = GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      LoggerService.log("Current stored client ID: $storedClientId");
      
      // Find the matching user mapping for current client
      Map<String, dynamic>? currentMapping;
      
      for (var mapping in response['user_mappings']) {
        if (mapping.containsKey('client_id') && 
            mapping['client_id'] != null &&
            mapping['client_id'].toString() == storedClientId) {
          currentMapping = mapping;
          LoggerService.log("Found matching user mapping for client ID: $storedClientId");
          break;
        }
      }
      
      // If no matching mapping found, use first mapping as fallback
      if (currentMapping == null && response['user_mappings'].isNotEmpty) {
        currentMapping = response['user_mappings'][0];
        LoggerService.log("No matching mapping found, using first mapping as fallback");
        
        // Update stored client ID to match the mapping
        if (currentMapping!.containsKey('client_id') && currentMapping['client_id'] != null) {
          GetStorage().write(LocalStorageKeyStrings.clientId, currentMapping['client_id'].toString());
          LoggerService.log("Updated stored client ID to: ${currentMapping['client_id']}");
        }
      }
      
      if (currentMapping != null) {
        // Store role information
        if (currentMapping.containsKey('role_id') && currentMapping['role_id'] != null) {
          String roleId = currentMapping['role_id'].toString();
          GetStorage().write(LocalStorageKeyStrings.roleId, roleId);
          LoggerService.log("Stored role_id: $roleId");
          
          // Store role name if role object is available
          if (currentMapping.containsKey('role') && 
              currentMapping['role'] != null && 
              currentMapping['role'] is Map &&
              currentMapping['role'].containsKey('name')) {
            String roleName = currentMapping['role']['name'].toString();
            GetStorage().write(LocalStorageKeyStrings.roleName, roleName);
            LoggerService.log("Stored role name: $roleName");
          }
        }
           if (currentMapping.containsKey('designation') && currentMapping['designation'] != null) {
           String designationName = currentMapping['designation'].toString();
           GetStorage().write(LocalStorageKeyStrings.designationName, designationName);
           LoggerService.log("Stored designation name: $designationName");
           }
        
        // Store shift information
        if (currentMapping.containsKey('shift_id') && 
            currentMapping['shift_id'] != null && 
            currentMapping['shift_id'].toString().isNotEmpty) {
          String shiftId = currentMapping['shift_id'].toString();
          GetStorage().write(LocalStorageKeyStrings.shiftId, shiftId);
          LoggerService.log("Stored shift ID: $shiftId");
          
          // Store shift name if shift object is available
          if (currentMapping.containsKey('shift') && 
              currentMapping['shift'] != null && 
              currentMapping['shift'] is Map &&
              currentMapping['shift'].containsKey('shift_type')) {
            String shiftType = currentMapping['shift']['shift_type'].toString();
            GetStorage().write(LocalStorageKeyStrings.shiftName, shiftType);
            LoggerService.log("Stored shift type: $shiftType");
          }
        }
        
        // Store manager information
        if (currentMapping.containsKey('managers') &&
            currentMapping['managers'] != null &&
            currentMapping['managers'] is Map) {
          
          var managerInfo = currentMapping['managers'];
          
          // Store manager ID
          if (managerInfo.containsKey('id') && managerInfo['id'] != null) {
            String managerId = managerInfo['id'].toString();
            GetStorage().write(LocalStorageKeyStrings.searchManagerId, managerId);
            LoggerService.log("Stored manager_id: $managerId");
          }
          
          // Store manager name
          String managerFirstName = managerInfo['first_name']?.toString() ?? '';
          String managerLastName = managerInfo['last_name']?.toString() ?? '';
          String managerFullName = "$managerFirstName $managerLastName".trim();
          
          if (managerFullName.isNotEmpty) {
            GetStorage().write(LocalStorageKeyStrings.searchManagerName, managerFullName);
            LoggerService.log("Stored manager name: $managerFullName");
          }
        }
      }
    } else {
      LoggerService.log("No user_mappings found or it's empty");
    }

    return ProfileUserModel.fromJson(response);
  } catch (e) {
    LoggerService.log("Error in getProfileUserData: $e");
    return null;
  }
}

Future<ProfileUserModel?> getAdmissionUserData({String? clientId, String? userId}) async {
  try {
    String id = clientId ?? 
        GetStorage().read(LocalStorageKeyStrings.clientId).toString();
    String userIds = userId ?? 
        GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
    
    Map<String, dynamic> data = {"user_id": userIds, "client_id": id};
    
    // Print for debugging
    LoggerService.log("Fetching admission data with params: $data");
    LoggerService.log("Endpoint URL: ${EndPoint.admissionDetailsUrl}");
    
    // Verify endpoint is correct - double check this URL in your EndPoint class
    // Make sure it's 'getadmissionbyuserid' not 'getaddmissionbyuserid'
    
    try {
      final response = await _service.getRequest(
        EndPoint.admissionDetailsUrl,
        queryParameters: data
      );
      
      LoggerService.log("API Response: $response");
      
      // Check if the response contains the admission data before storing
      if (response != null && 
          response['success'] == true && 
          response['admission'] != null && 
          response['admission']['id'] != null) {
        
        // Store the admission ID for later use
        final admissionId = response['admission']['id'].toString();
        GetStorage().write(LocalStorageKeyStrings.admissionId, admissionId);
        
        LoggerService.log("Successfully stored admission ID: $admissionId");
        
        return ProfileUserModel.fromJson(response);
      } else {
        LoggerService.log("Failed to get valid admission data from response: $response");
        return null;
      }
    } on DioException catch (dioError) {
      // Handle Dio-specific errors with more detail
      LoggerService.log("DioException in API call: ${dioError.message}");
      LoggerService.log("Status code: ${dioError.response?.statusCode}");
      LoggerService.log("Response data: ${dioError.response?.data}");
      
      // Error handling suggestions:
      if (dioError.response?.statusCode == 404) {
        LoggerService.log("SOLUTION: Verify that the endpoint URL is correct. Check for typos in 'getaddmissionbyuserid'");
      }
      
      // Fallback option - temporarily hardcode the admission ID if needed
      // GetStorage().write(LocalStorageKeyStrings.admissionId, "4b1d58d0-027c-4acb-ba2d-a0d76f49012e");
      
      return null;
    }
  } catch (e) {
    LoggerService.log("Error in getAdmissionUserData: $e");
    return null;
  }
}  Future<void> updateProfileUserData(
      Map<String, dynamic> data, String uuid) async {
    try {
      final response = await _service
          .putRequest("${EndPoint.profileUserUrl}/$uuid", body: data);
      LoggerService.log(
          "Profile update response: ${response.toString().substring(0, 100)}..."); // Truncate for readability
    } catch (e) {
      LoggerService.log("Error updating profile data: $e");
    }
  }
}
