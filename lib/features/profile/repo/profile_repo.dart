import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/admission_details_response_model.dart';
import '../model/profile_user_model.dart';


abstract class IProfileRepo {
  Future<ProfileUserModel?> getProfileUserData({String? clientId});
  Future<AdmissionDetailsResponseModel?> getAdmissionUserData({String? clientId, String? userId});
  Future<void> updateProfileUserData(Map<String, dynamic> data, String uuid, String clientId);
}

class ProfileRepo implements IProfileRepo {
  static final ProfileRepo _instance = ProfileRepo._internal();
  ProfileRepo._internal();
  factory ProfileRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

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

    // Validate response structure
    if (response == null || !response.containsKey('user')) {
      LoggerService.log("Invalid response structure - missing user data");
      return null;
    }

    Map<String, dynamic> userData = response['user'];

    // Handle profile image
    if (userData.containsKey('profile_image') &&
        userData['profile_image'] != null &&
        userData['profile_image'].toString().isNotEmpty) {
      String profileImageUrl = userData['profile_image'].toString();
      GetStorage().write(LocalStorageKeyStrings.profileImage, profileImageUrl);
      LoggerService.log("Stored profile image URL: $profileImageUrl");
    } else {
      LoggerService.log("No profile image found in response");
      // Clear any existing profile image
      GetStorage().remove(LocalStorageKeyStrings.profileImage);
    }

    // Handle user name - improved handling
    String firstName = userData['first_name']?.toString().trim() ?? '';
    String lastName = userData['last_name']?.toString().trim() ?? '';
    String title = userData['title']?.toString().trim() ?? '';
    
    // Build full name with proper formatting
    String fullName = '';
    if (title.isNotEmpty) {
      fullName = title;
    }
    if (firstName.isNotEmpty) {
      fullName = fullName.isEmpty ? firstName : '$fullName $firstName';
    }
    if (lastName.isNotEmpty) {
      fullName = fullName.isEmpty ? lastName : '$fullName $lastName';
    }

    if (fullName.isNotEmpty) {
      GetStorage().write(LocalStorageKeyStrings.userName, fullName);
      LoggerService.log("Stored user Profile Name: $fullName");
    } else {
      LoggerService.log("No valid name found in response");
      // Fallback to email if no name available
      String email = userData['email']?.toString() ?? '';
      if (email.isNotEmpty) {
        GetStorage().write(LocalStorageKeyStrings.userName, email.split('@')[0]);
        LoggerService.log("Stored username from email: ${email.split('@')[0]}");
      }
    }

    // // Store basic user information
    // if (userData.containsKey('email') && userData['email'] != null) {
    //   GetStorage().write(LocalStorageKeyStrings.userEmail, userData['email'].toString());
    // }
    
    // if (userData.containsKey('phone') && userData['phone'] != null) {
    //   GetStorage().write(LocalStorageKeyStrings.userPhone, userData['phone'].toString());
    // }

    // Handle user_mappings - improved approach
    if (userData.containsKey('user_mappings') &&
        userData['user_mappings'] is List &&
        userData['user_mappings'].isNotEmpty) {
      
      String storedClientId = GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      LoggerService.log("Current stored client ID: $storedClientId");
      
      // Find the matching user mapping for current client
      Map<String, dynamic>? currentMapping;
      
      for (var mapping in userData['user_mappings']) {
        if (mapping != null && 
            mapping is Map<String, dynamic> &&
            mapping.containsKey('client_id') && 
            mapping['client_id'] != null &&
            mapping['client_id'].toString() == storedClientId) {
          currentMapping = mapping;
          LoggerService.log("Found matching user mapping for client ID: $storedClientId");
          break;
        }
      }
      
      // If no matching mapping found, use first active mapping as fallback
      if (currentMapping == null) {
        for (var mapping in userData['user_mappings']) {
          if (mapping != null && 
              mapping is Map<String, dynamic> &&
              mapping.containsKey('status') &&
              mapping['status'] == 'active') {
            currentMapping = mapping;
            LoggerService.log("Using first active mapping as fallback");
            
            // Update stored client ID to match the mapping
            if (currentMapping.containsKey('client_id') && currentMapping['client_id'] != null) {
              GetStorage().write(LocalStorageKeyStrings.clientId, currentMapping['client_id'].toString());
              LoggerService.log("Updated stored client ID to: ${currentMapping['client_id']}");
            }
            break;
          }
        }
      }
      
      if (currentMapping != null) {
        // Store user mapping ID
        // if (currentMapping.containsKey('id') && currentMapping['id'] != null) {
        //   GetStorage().write(LocalStorageKeyStrings.userMappingId, currentMapping['id'].toString());
        // }

        // Store role information
        if (currentMapping.containsKey('role_id') && currentMapping['role_id'] != null) {
          String roleId = currentMapping['role_id'].toString();
          GetStorage().write(LocalStorageKeyStrings.roleId, roleId);
          LoggerService.log("Stored role_id: $roleId");
          
          // Store role details if role object is available
          if (currentMapping.containsKey('role') && 
              currentMapping['role'] != null && 
              currentMapping['role'] is Map) {
            var roleData = currentMapping['role'];
            
            if (roleData.containsKey('name') && roleData['name'] != null) {
              String roleName = roleData['name'].toString();
              GetStorage().write(LocalStorageKeyStrings.roleName, roleName);
              LoggerService.log("Stored role name: $roleName");
            }
            
            // if (roleData.containsKey('short_code') && roleData['short_code'] != null) {
            //   String roleShortCode = roleData['short_code'].toString();
            //   GetStorage().write(LocalStorageKeyStrings.roleShortCode, roleShortCode);
            // }
          }
        }

        // Store designation information
        if (currentMapping.containsKey('designation') && 
            currentMapping['designation'] != null && 
            currentMapping['designation'].toString().isNotEmpty) {
          String designationName = currentMapping['designation'].toString();
          GetStorage().write(LocalStorageKeyStrings.designationName, designationName);
          LoggerService.log("Stored designation name: $designationName");
        }

        // Store employee ID
        if (currentMapping.containsKey('is_remote') &&
            currentMapping['is_remote'] != null &&
            currentMapping['is_remote'].toString().isNotEmpty) {
          final isRemote = currentMapping['is_remote'].toString().toLowerCase() == 'true';
          GetStorage().write(LocalStorageKeyStrings.isRemoteLocation, isRemote);
          LoggerService.log("Stored isRemote: $isRemote");
        }
        
        // Store shift information - handle null values properly
        if (currentMapping.containsKey('shift_id') && 
            currentMapping['shift_id'] != null && 
            currentMapping['shift_id'].toString().isNotEmpty &&
            currentMapping['shift_id'].toString() != 'null') {
          
          String shiftId = currentMapping['shift_id'].toString();
          GetStorage().write(LocalStorageKeyStrings.shiftId, shiftId);
          LoggerService.log("Stored shift ID: $shiftId");
          
          // Store shift details if shift object is available
          if (currentMapping.containsKey('shift') && 
              currentMapping['shift'] != null && 
              currentMapping['shift'] is Map) {
            var shiftData = currentMapping['shift'];
            
            if (shiftData.containsKey('shift_type') && shiftData['shift_type'] != null) {
              String shiftType = shiftData['shift_type'].toString();
              GetStorage().write(LocalStorageKeyStrings.shiftName, shiftType);
              LoggerService.log("Stored shift type: $shiftType");
            }
          }
        } else {
          // Clear shift data if no shift assigned
          GetStorage().remove(LocalStorageKeyStrings.shiftId);
          GetStorage().remove(LocalStorageKeyStrings.shiftName);
          LoggerService.log("No shift assigned - cleared shift data");
        }

        // Store location information
        // if (currentMapping.containsKey('location_id') && currentMapping['location_id'] != null) {
        //   String locationId = currentMapping['location_id'].toString();
        //   GetStorage().write(LocalStorageKeyStrings.locationId, locationId);
          
        //   if (currentMapping.containsKey('location') && 
        //       currentMapping['location'] != null && 
        //       currentMapping['location'] is Map) {
        //     var locationData = currentMapping['location'];
            
        //     if (locationData.containsKey('name') && locationData['name'] != null) {
        //       String locationName = locationData['name'].toString();
        //       GetStorage().write(LocalStorageKeyStrings.locationName, locationName);
        //     }
        //   }
        // }
        
        // Store manager information - improved handling
        if (currentMapping.containsKey('manager') && 
            currentMapping['manager'] != null && 
            currentMapping['manager'].toString().isNotEmpty &&
            currentMapping['manager'].toString() != 'null') {
          
          String managerId = currentMapping['manager'].toString();
          GetStorage().write(LocalStorageKeyStrings.searchManagerId, managerId);
          LoggerService.log("Stored manager_id: $managerId");
          
          // Store manager details if managers object is available
          if (currentMapping.containsKey('managers') &&
              currentMapping['managers'] != null &&
              currentMapping['managers'] is Map) {
            
            var managerInfo = currentMapping['managers'];
            
            String managerFirstName = managerInfo['first_name']?.toString().trim() ?? '';
            String managerLastName = managerInfo['last_name']?.toString().trim() ?? '';
            String managerFullName = '$managerFirstName $managerLastName'.trim();
            
            if (managerFullName.isNotEmpty) {
              GetStorage().write(LocalStorageKeyStrings.searchManagerName, managerFullName);
              LoggerService.log("Stored manager name: $managerFullName");
            }
          }
        } else {
          // Clear manager data if no manager assigned
          GetStorage().remove(LocalStorageKeyStrings.searchManagerId);
          GetStorage().remove(LocalStorageKeyStrings.searchManagerName);
          LoggerService.log("No manager assigned - cleared manager data");
        }

        // Store client information
        // if (currentMapping.containsKey('client') && 
        //     currentMapping['client'] != null && 
        //     currentMapping['client'] is Map) {
        //   var clientData = currentMapping['client'];
          
        //   if (clientData.containsKey('orgn_details') && 
        //       clientData['orgn_details'] is List && 
        //       clientData['orgn_details'].isNotEmpty) {
        //     var orgnDetails = clientData['orgn_details'][0];
            
        //     if (orgnDetails.containsKey('orgn_name') && orgnDetails['orgn_name'] != null) {
        //       String companyName = orgnDetails['orgn_name'].toString();
        //       GetStorage().write(LocalStorageKeyStrings.companyName, companyName);
        //       LoggerService.log("Stored company name: $companyName");
        //     }
        //   }
        // }

        // // Store geofencing and remote work settings
        // if (currentMapping.containsKey('is_geofencing')) {
        //   bool isGeofencing = currentMapping['is_geofencing'] == true;
        //   GetStorage().write(LocalStorageKeyStrings.isGeofencing, isGeofencing);
        // }
        
        // if (currentMapping.containsKey('is_remote')) {
        //   bool isRemote = currentMapping['is_remote'] == true;
        //   GetStorage().write(LocalStorageKeyStrings.isRemote, isRemote);
        // }

      } else {
        LoggerService.log("No valid user mapping found");
      }
    } else {
      LoggerService.log("No user_mappings found or it's empty");
    }

    LoggerService.log("Profile data processing completed successfully");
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
        EndPoint.admissionDetailsUrl,
        queryParameters: data
      );
      
      LoggerService.log("API Response: $response");
      
      // Check if the response contains the admission data before storing
      if (response != null && 
          response['success'] == true && 
          response['admission'] != null) {
        
        final admissionData = response['admission'];        
        if (admissionData['admission_id'] != null) {
          final admissionId = admissionData['admission_id'].toString();
          GetStorage().write(LocalStorageKeyStrings.admissionId, admissionId);
          LoggerService.log("Successfully stored admission ID: $admissionId");
        }
        if (admissionData['hostel_addmission_id'] != null) {
          final hostelAdmissionId = admissionData['hostel_addmission_id'].toString();
          GetStorage().write(LocalStorageKeyStrings.hostelAddmissionId, hostelAdmissionId);
          LoggerService.log("Successfully stored hostel admission ID: $hostelAdmissionId");
        }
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
      Map<String, dynamic> data, String uuid, String clientId) async {    try {
      final response = await _service
          .putRequest("${EndPoint.profileUserUrl}client/$clientId/users/$uuid", body: data);
      LoggerService.log(
          "Profile update response: ${response.toString().substring(0, 100)}...");
    } catch (e) {
      LoggerService.log("Error updating profile data: $e");
    }
  }
}
