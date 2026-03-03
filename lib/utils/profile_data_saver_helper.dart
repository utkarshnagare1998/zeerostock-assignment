import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';

class ProfileDataSaverHelper {
  static final ProfileDataSaverHelper _instance = ProfileDataSaverHelper._internal();
  ProfileDataSaverHelper._internal();
  factory ProfileDataSaverHelper() => _instance;

  final GetStorage _storage = GetStorage();

  /// Save profile image URL to local storage
  void saveProfileImage(String? profileImageUrl) {
    if (profileImageUrl != null && profileImageUrl.isNotEmpty) {
      _storage.write(LocalStorageKeyStrings.profileImage, profileImageUrl);
      LoggerService.log("Stored profile image URL: $profileImageUrl");
    } else {
      LoggerService.log("No profile image found in response");
      _storage.remove(LocalStorageKeyStrings.profileImage);
    }
  }

  /// Save user name to local storage with proper formatting
  void saveUserName(Map<String, dynamic> userData) {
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
      _storage.write(LocalStorageKeyStrings.userName, fullName);
      LoggerService.log("Stored user Profile Name: $fullName");
    } else {
      LoggerService.log("No valid name found in response");
      // Fallback to email if no name available
      String email = userData['email']?.toString() ?? '';
      if (email.isNotEmpty) {
        _storage.write(LocalStorageKeyStrings.userName, email.split('@')[0]);
        LoggerService.log("Stored username from email: ${email.split('@')[0]}");
      }
    }
  }

  /// Process and save user mappings data
  void saveUserMappingsData(Map<String, dynamic> userData) {
    if (!userData.containsKey('user_mappings') ||
        userData['user_mappings'] is! List ||
        userData['user_mappings'].isEmpty) {
      LoggerService.log("No user_mappings found or it's empty");
      return;
    }

    String storedClientId = _storage.read(LocalStorageKeyStrings.clientId).toString();
    LoggerService.log("Current stored client ID: $storedClientId");
    
    // Find the matching user mapping for current client
    Map<String, dynamic>? currentMapping = _findMatchingUserMapping(
      userData['user_mappings'], 
      storedClientId
    );
    
    if (currentMapping != null) {
      _saveUserMappingDetails(currentMapping);
    } else {
      LoggerService.log("No valid user mapping found");
    }
  }

  /// Find matching user mapping for current client
  Map<String, dynamic>? _findMatchingUserMapping(List userMappings, String storedClientId) {
    Map<String, dynamic>? currentMapping;
    
    // First, try to find exact client match
    for (var mapping in userMappings) {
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
      for (var mapping in userMappings) {
        if (mapping != null && 
            mapping is Map<String, dynamic> &&
            mapping.containsKey('status') &&
            mapping['status'] == 'active') {
          currentMapping = mapping;
          LoggerService.log("Using first active mapping as fallback");
          
          // Update stored client ID to match the mapping
          if (currentMapping.containsKey('client_id') && currentMapping['client_id'] != null) {
            _storage.write(LocalStorageKeyStrings.clientId, currentMapping['client_id'].toString());
            LoggerService.log("Updated stored client ID to: ${currentMapping['client_id']}");
          }
          break;
        }
      }
    }
    
    return currentMapping;
  }

  /// Save all user mapping details
  void _saveUserMappingDetails(Map<String, dynamic> currentMapping) {
    _saveRoleInformation(currentMapping);
    _saveDesignationInformation(currentMapping);
    _saveRemoteLocationInformation(currentMapping);
    _saveShiftInformation(currentMapping);
    _saveManagerInformation(currentMapping);
  }

  /// Save role information
  void _saveRoleInformation(Map<String, dynamic> currentMapping) {
    if (currentMapping.containsKey('role_id') && currentMapping['role_id'] != null) {
      String roleId = currentMapping['role_id'].toString();
      _storage.write(LocalStorageKeyStrings.roleId, roleId);
      LoggerService.log("Stored role_id: $roleId");
      
      // Store role details if role object is available
      if (currentMapping.containsKey('role') && 
          currentMapping['role'] != null && 
          currentMapping['role'] is Map) {
        var roleData = currentMapping['role'];
        
        if (roleData.containsKey('name') && roleData['name'] != null) {
          String roleName = roleData['name'].toString();
          _storage.write(LocalStorageKeyStrings.roleName, roleName);
          LoggerService.log("Stored role name: $roleName");
        }
      }
    }
  }

  /// Save designation information
  void _saveDesignationInformation(Map<String, dynamic> currentMapping) {
    if (currentMapping.containsKey('designation') && 
        currentMapping['designation'] != null && 
        currentMapping['designation'].toString().isNotEmpty) {
      String designationName = currentMapping['designation'].toString();
      _storage.write(LocalStorageKeyStrings.designationName, designationName);
      LoggerService.log("Stored designation name: $designationName");
    }
  }

  /// Save remote location information
  void _saveRemoteLocationInformation(Map<String, dynamic> currentMapping) {
    if (currentMapping.containsKey('is_remote') &&
        currentMapping['is_remote'] != null &&
        currentMapping['is_remote'].toString().isNotEmpty) {
      final isRemote = currentMapping['is_remote'].toString().toLowerCase() == 'true';
      _storage.write(LocalStorageKeyStrings.isRemoteLocation, isRemote);
      LoggerService.log("Stored isRemote: $isRemote");
    }
  }

  /// Save shift information
  void _saveShiftInformation(Map<String, dynamic> currentMapping) {
    if (currentMapping.containsKey('shift_id') && 
        currentMapping['shift_id'] != null && 
        currentMapping['shift_id'].toString().isNotEmpty &&
        currentMapping['shift_id'].toString() != 'null') {
      
      String shiftId = currentMapping['shift_id'].toString();
      _storage.write(LocalStorageKeyStrings.shiftId, shiftId);
      LoggerService.log("Stored shift ID: $shiftId");
      
      // Store shift details if shift object is available
      if (currentMapping.containsKey('shift') && 
          currentMapping['shift'] != null && 
          currentMapping['shift'] is Map) {
        var shiftData = currentMapping['shift'];
        
        if (shiftData.containsKey('shift_type') && shiftData['shift_type'] != null) {
          String shiftType = shiftData['shift_type'].toString();
          _storage.write(LocalStorageKeyStrings.shiftName, shiftType);
          LoggerService.log("Stored shift type: $shiftType");
        }
      }
    } else {
      // Clear shift data if no shift assigned
      _storage.remove(LocalStorageKeyStrings.shiftId);
      _storage.remove(LocalStorageKeyStrings.shiftName);
      LoggerService.log("No shift assigned - cleared shift data");
    }
  }

  /// Save manager information
  void _saveManagerInformation(Map<String, dynamic> currentMapping) {
    if (currentMapping.containsKey('manager') && 
        currentMapping['manager'] != null && 
        currentMapping['manager'].toString().isNotEmpty &&
        currentMapping['manager'].toString() != 'null') {
      
      String managerId = currentMapping['manager'].toString();
      _storage.write(LocalStorageKeyStrings.searchManagerId, managerId);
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
          _storage.write(LocalStorageKeyStrings.searchManagerName, managerFullName);
          LoggerService.log("Stored manager name: $managerFullName");
        }
      }
    } else {
      // Clear manager data if no manager assigned
      _storage.remove(LocalStorageKeyStrings.searchManagerId);
      _storage.remove(LocalStorageKeyStrings.searchManagerName);
      LoggerService.log("No manager assigned - cleared manager data");
    }
  }

  void saveHrmsConfigurationData(Map<String, dynamic> userData) {
    if (!userData.containsKey('user_hrms_configuration') ||
        userData['user_hrms_configuration'] is! Map<String, dynamic>) {
      LoggerService.log("No user_hrms_configuration found");
      return;
    }

    final hrmsConfig = userData['user_hrms_configuration'] as Map<String, dynamic>;

    if (hrmsConfig.containsKey('is_remote')) {
      final isRemote = hrmsConfig['is_remote'] == true || 
                       hrmsConfig['is_remote'].toString().toLowerCase() == 'true' ||
                       hrmsConfig['is_remote'] == 1;
      _storage.write(LocalStorageKeyStrings.isRemoteLocation, isRemote);
      LoggerService.log("Stored isRemote from HRMS config: $isRemote");
    }
    
  }

  /// Save admission details
  void saveAdmissionDetails(Map<String, dynamic> admissionData) {
    if (admissionData['admission_id'] != null) {
      final admissionId = admissionData['admission_id'].toString();
      _storage.write(LocalStorageKeyStrings.admissionId, admissionId);
      LoggerService.log("Successfully stored admission ID: $admissionId");
    }
    
    if (admissionData['hostel_addmission_id'] != null) {
      final hostelAdmissionId = admissionData['hostel_addmission_id'].toString();
      _storage.write(LocalStorageKeyStrings.hostelAddmissionId, hostelAdmissionId);
      LoggerService.log("Successfully stored hostel admission ID: $hostelAdmissionId");
    }
  }

  /// Process and save all profile data
  void saveAllProfileData(Map<String, dynamic> userData) {
    LoggerService.log("Starting profile data processing...");
    
    // Save profile image
    if (userData.containsKey('profile_image')) {
      saveProfileImage(userData['profile_image']?.toString());
    }
    
    // Save user name
    saveUserName(userData);
    
    // Save user mappings data
    saveUserMappingsData(userData);

    // Save HRMS configuration data
    saveHrmsConfigurationData(userData);
    
    LoggerService.log("Profile data processing completed successfully");
  }

  /// Get stored values (utility methods)
  String? getStoredValue(String key) {
    return _storage.read(key)?.toString();
  }

  bool? getStoredBoolValue(String key) {
    return _storage.read(key);
  }

  void removeStoredValue(String key) {
    _storage.remove(key);
  }

  void clearAllProfileData() {
    final keysToRemove = [
      LocalStorageKeyStrings.profileImage,
      LocalStorageKeyStrings.userName,
      LocalStorageKeyStrings.roleId,
      LocalStorageKeyStrings.roleName,
      LocalStorageKeyStrings.designationName,
      LocalStorageKeyStrings.isRemoteLocation,
      LocalStorageKeyStrings.shiftId,
      LocalStorageKeyStrings.shiftName,
      LocalStorageKeyStrings.searchManagerId,
      LocalStorageKeyStrings.searchManagerName,
      LocalStorageKeyStrings.admissionId,
      LocalStorageKeyStrings.hostelAddmissionId,
    ];
    
    for (String key in keysToRemove) {
      _storage.remove(key);
    }
    
    LoggerService.log("Cleared all profile data from storage");
  }
}