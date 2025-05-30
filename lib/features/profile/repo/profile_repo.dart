import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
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
      "${EndPoint.profileUserUrl}client/${id}/user/${userId}",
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

    // Handle official information
    if (response.containsKey('official_information') &&
        response['official_information'] is List &&
        response['official_information'].isNotEmpty) {
      var officialInfo = response['official_information'][0];
      
      // Store role name from official_information if available
      if (officialInfo.containsKey('role') &&
          officialInfo['role'] != null &&
          officialInfo['role'].toString().isNotEmpty) {
        String roleName = officialInfo['role'].toString();
        LoggerService.log("Found role name in official_information: $roleName");
        GetStorage().write(LocalStorageKeyStrings.roleName, roleName);
        LoggerService.log("Stored role name from official_information in local storage");
      } else {
        LoggerService.log("No role name found in official_information");
      }
      
      // Handle search manager from official_information
      if (officialInfo.containsKey('search_manager') &&
          officialInfo['search_manager'] != null &&
          officialInfo['search_manager'].toString().isNotEmpty) {
        String searchManager = officialInfo['search_manager'].toString();
        LoggerService.log("Found search_manager: $searchManager");
        GetStorage().write(LocalStorageKeyStrings.searchManagerName, searchManager);
        
        // Store manager ID if available
        if (officialInfo.containsKey('manager_id') &&
            officialInfo['manager_id'] != null &&
            officialInfo['manager_id'].toString().isNotEmpty) {
          String searchManagerId = officialInfo['manager_id'].toString();
          LoggerService.log("Found manager_id: $searchManagerId");
          GetStorage().write(LocalStorageKeyStrings.searchManagerId, searchManagerId);
          LoggerService.log("Stored search_manager name and ID in local storage");
        } else {
          LoggerService.log("Search manager found but no manager_id available");
        }}
        else if (officialInfo.containsKey('manager_id') &&
          officialInfo['manager_id'] != null &&
          officialInfo['manager_id'].toString().isNotEmpty) {
        String managerId = officialInfo['manager_id'].toString();
        LoggerService.log("Found manager_id: $managerId");
        GetStorage().write(LocalStorageKeyStrings.searchManagerName, managerId);
        LoggerService.log("Stored manager_id as searchManager in local storage");
      } else {
        LoggerService.log("No search_manager or manager_id found in official_information");
      }
    } else {
      LoggerService.log("No official_information found or it's empty");
    }

    // Handle user_mappings
    if (response.containsKey('user_mappings') &&
        response['user_mappings'] is List &&
        response['user_mappings'].isNotEmpty) {
      
      // Get the current client ID from storage
      String storedClientId = GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      LoggerService.log("Current stored client ID: $storedClientId");
      
      // Find the matching user mapping
      bool foundMatchingMapping = false;
      for (var mapping in response['user_mappings']) {
        if (mapping.containsKey('client_id') && 
            mapping['client_id'] != null &&
            mapping['client_id'].toString() == storedClientId) {
          
          LoggerService.log("Found matching user mapping for client ID: $storedClientId");
          foundMatchingMapping = true;
          
          // Store client ID
          GetStorage().write(LocalStorageKeyStrings.clientId, mapping['client_id'].toString());
          LoggerService.log("Stored client_id: ${mapping['client_id']}");
          
          // Store role ID if available
          if (mapping.containsKey('role_id') && mapping['role_id'] != null) {
            String roleId = mapping['role_id'].toString();
            GetStorage().write(LocalStorageKeyStrings.roleId, roleId);
            LoggerService.log("Stored role_id: $roleId");
            
            // Store role name if role object is available
            if (mapping.containsKey('role') && 
                mapping['role'] != null && 
                mapping['role'] is Map &&
                mapping['role'].containsKey('name')) {
              String roleName = mapping['role']['name'].toString();
              GetStorage().write(LocalStorageKeyStrings.roleName, roleName);
              LoggerService.log("Stored role name from user_mappings: $roleName");
            }
          }
          
          // Store shift ID if available
          if (mapping.containsKey('shift_id') && 
              mapping['shift_id'] != null && 
              mapping['shift_id'].toString().isNotEmpty) {
            String shiftId = mapping['shift_id'].toString();
            GetStorage().write(LocalStorageKeyStrings.shiftId, shiftId);
            LoggerService.log("Successfully stored shift ID from user_mappings: $shiftId");
          } else {
            LoggerService.log("No shift ID found in the matching user mapping");
          }
          
          break; // Exit loop after finding the matching mapping
        }
      }
      
      if (!foundMatchingMapping) {
        LoggerService.log("No matching user mapping found for client ID: $storedClientId");
        
        // If no matching mapping found, store data from the first mapping as fallback
        var userMapping = response['user_mappings'][0];
        
        if (userMapping.containsKey('client_id') && userMapping['client_id'] != null) {
          String clientId = userMapping['client_id'].toString();
          GetStorage().write(LocalStorageKeyStrings.clientId, clientId);
          LoggerService.log("Stored client_id from first mapping: $clientId");
        }
        
        if (userMapping.containsKey('role_id') && userMapping['role_id'] != null) {
          String roleId = userMapping['role_id'].toString();
          GetStorage().write(LocalStorageKeyStrings.roleId, roleId);
          LoggerService.log("Stored role_id from first mapping: $roleId");
          
          // Store role name if role object is available
          if (userMapping.containsKey('role') && 
              userMapping['role'] != null && 
              userMapping['role'] is Map &&
              userMapping['role'].containsKey('name')) {
            String roleName = userMapping['role']['name'].toString();
            GetStorage().write(LocalStorageKeyStrings.roleName, roleName);
            LoggerService.log("Stored role name from first mapping: $roleName");
          }
        }
        
        if (userMapping.containsKey('shift_id') && 
            userMapping['shift_id'] != null && 
            userMapping['shift_id'].toString().isNotEmpty) {
          String shiftId = userMapping['shift_id'].toString();
          GetStorage().write(LocalStorageKeyStrings.shiftId, shiftId);
          LoggerService.log("Stored shift_id from first mapping: $shiftId");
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
