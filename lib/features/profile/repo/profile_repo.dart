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

  Future<ProfileUserModel?> getProfileUserData() async {
    String userId =
        GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
    try {
      final response = await _service.getRequest(
        "${EndPoint.profileUserUrl}$userId",
      );

      // Check if the data exists and has official_information
      if (response.containsKey('data') &&
          response['data'] is List &&
          response['data'].isNotEmpty) {
        final userData = response['data'][0];

        if (userData.containsKey('official_information') &&
            userData['official_information'] is List &&
            userData['official_information'].isNotEmpty) {
          // Extract all search_manager values
          List<String> searchManagerList = [];

          for (var info in userData['official_information']) {
            if (info.containsKey('search_manager') &&
                info['search_manager'] != null) {
              // Add non-empty search_manager values
              String searchManager = info['search_manager'].toString();
              if (searchManager.isNotEmpty) {
                searchManagerList.add(searchManager);
              }
            }
          }
          // Store directly as comma-separated string, without JSON encoding
          String searchManagerString = searchManagerList.join(',');
          GetStorage().write(LocalStorageKeyStrings.searchManager, searchManagerString);
          print("Stored search_manager list: $searchManagerString");
        }
      }
      
      return ProfileUserModel.fromJson(response);
    } catch (e) {
      print("Error fetching profile data: $e");
      return null;
    }
  }

    Future<bool> updateProfileUserData(Map<String, dynamic> data) async {
    // final String? userId = _storage.read(LocalStorageKeyStrings.loggedInUserId.toString());
    // final String? token = _storage.read(LocalStorageKeyStrings.token.toString());
    
    // // Add userId to data if not already present
    // if (!data.containsKey('userId')) {
    //   data['userId'] = userId;
    // }
    
    // final response = await PostApiServices.postData(
    //   url: BackendUrls.updateProfileUserData, // Make sure this URL is defined in your BackendUrls class
    //   jsonBody: data,
    //   token: token ?? '',
    // );
    return true;
    
    // return response['success'] == true;
  }

}