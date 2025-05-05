import 'package:flutter/material.dart';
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

Future<ProfileUserModel?> getProfileUserData({String? clientId}) async {
  String userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
  String id = clientId ?? GetStorage().read(LocalStorageKeyStrings.clientId).toString();
  
  try {
    debugPrint("Fetching profile data for user ID: $userId");
    final response = await _service.getRequest(
      "${EndPoint.profileUserUrl}/$id/$userId",
    );
    
    debugPrint("Got response from API");
    
    // Handle profile image
    if (response.containsKey('profile_image') &&
        response['profile_image'] != null &&
        response['profile_image'].toString().isNotEmpty) {
      String profileImageUrl = response['profile_image'].toString();
      GetStorage().write(LocalStorageKeyStrings.profileImage, profileImageUrl);
      debugPrint("Stored profile image URL: $profileImageUrl");
    } else {
      debugPrint("No profile image found in response");
    }
    
    // Handle official information
    if (response.containsKey('official_information') &&
        response['official_information'] is List &&
        response['official_information'].isNotEmpty) {
      var officialInfo = response['official_information'][0];
      
      // Extract and store shift ID
      if (officialInfo.containsKey('shift') &&
          officialInfo['shift'] != null &&
          officialInfo['shift'].toString().isNotEmpty) {
        String shiftId = officialInfo['shift'].toString();
        debugPrint("Found shift ID: $shiftId");
        GetStorage().write(LocalStorageKeyStrings.shiftId, shiftId);
        debugPrint("Successfully stored shift ID in local storage");
      } else {
        debugPrint("No shift ID found in official_information");
      }
      
      // Handle search manager
      if (officialInfo.containsKey('search_manager') &&
          officialInfo['search_manager'] != null &&
          officialInfo['search_manager'].toString().isNotEmpty) {
        String searchManagerId = officialInfo['search_manager'].toString();
        debugPrint("Found search_manager ID: $searchManagerId");
        
        GetStorage().write(LocalStorageKeyStrings.searchManager, searchManagerId);
        
        debugPrint("Successfully stored search_manager ID in local storage");
        String? storedValue = GetStorage().read(LocalStorageKeyStrings.searchManager);
        debugPrint("Verification - stored searchManager: $storedValue");
      } else {
        debugPrint("No search_manager found in official_information");
      }

      // Handle role information from official_information
      if (officialInfo.containsKey('role') &&
          officialInfo['role'] != null &&
          officialInfo['role'].toString().isNotEmpty) {
        String roleName = officialInfo['role'].toString();
        debugPrint("Found role name in official_information: $roleName");
        GetStorage().write(LocalStorageKeyStrings.roleName, roleName);
        debugPrint("Successfully stored role name in local storage");
      } else {
        debugPrint("No role name found in official_information");
      }
    } else {
      debugPrint("No official_information found or it's empty");
    }
    
    // Handle UserMappings information (client_id and role details)
    if (response.containsKey('UserMappings') &&
        response['UserMappings'] is List &&
        response['UserMappings'].isNotEmpty) {
      var userMapping = response['UserMappings'][0];
      
      // Store client_id
      if (userMapping.containsKey('client_id') &&
          userMapping['client_id'] != null) {
        String clientId = userMapping['client_id'].toString();
        GetStorage().write(LocalStorageKeyStrings.clientId, clientId);
        debugPrint("Stored client_id: $clientId");
      }

      // Store role_id from UserMappings
      if (userMapping.containsKey('role_id') &&
          userMapping['role_id'] != null) {
        String roleId = userMapping['role_id'].toString();
        GetStorage().write(LocalStorageKeyStrings.roleId, roleId);
        debugPrint("Stored role_id: $roleId");
      }

      // Handle Role object information if available
      if (userMapping.containsKey('Role') &&
          userMapping['Role'] != null) {
        var role = userMapping['Role'];
        
        // Store role name from Role object (this is more detailed than the role in official_information)
        if (role.containsKey('name') && role['name'] != null) {
          String roleName = role['name'].toString();
          GetStorage().write(LocalStorageKeyStrings.roleName, roleName);
          debugPrint("Stored role name from Role object: $roleName");
        }
        
      }
    }
    
    return ProfileUserModel.fromJson(response);
  } catch (e) {
    debugPrint("Error in getProfileUserData: $e");
    return null;
  }
}
  Future<void> updateProfileUserData(
      Map<String, dynamic> data, String uuid) async {
    try {
      final response = await _service
          .putRequest("${EndPoint.profileUserUrl}/$uuid", body: data);
      debugPrint(
          "Profile update response: ${response.toString().substring(0, 100)}..."); // Truncate for readability
    } catch (e) {
      debugPrint("Error updating profile data: $e");
    }
  }
}
