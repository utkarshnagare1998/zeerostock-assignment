import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/asset_managment/repo/asset_managment_repo.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';

import '../../../utils/logger_service.dart';
import '../model/get_asset_user_response.dart';

class AssetFilterController extends GetxController {
  final TextEditingController searchController = TextEditingController();
  Timer? _debounceTimer;
    Timer? debounce;


  final List<String> priorities = [
    'all priority',
    'low',
    'medium',
    'high',
    'urgent',
  ];

  final List<String> requestTypes = [
    'all request type',
    'new',
    'replace',
    'repair',
    'return',
    'checkout',
  ];

  final List<String> statuses = [
    'all status',
    'pending_approval',
    'approved',
    'rejected',
    'allocated',
    'disallocated',
    'returned',
    'in_progress',
    'resolved',
    'repaired',
    'replaced',
  ];

  String selectedPriority = 'all priority';
  String selectedRequestType = 'all request type';
  String selectedStatus = 'all status';
  String? selectedUserId;
  String? selectedUser;

  List<Map<String, String>> users = [];
  List<Map<String, String>> filteredUsers = [];
  bool isLoadingUsers = false;

  final IAssetRepo _assetRepo = AssetRepo();

  

  @override
  void onInit() {
    super.onInit();
    loadUsers();
  }

  @override
  void onClose() {
    searchController.dispose();
    _debounceTimer?.cancel();
    super.onClose();
  }

Future<void> loadUsers({String? searchQuery}) async {
  if (isLoadingUsers) return;
  
  isLoadingUsers = true;
  update(['filter_update']);

  try {
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    
    if (clientId == null) {
      users = [];
      filteredUsers = [];
      update(['filter_update']);
      return;
    }

    Map<String, dynamic> data = {
      'status': 'active',
    };
    
    if (searchQuery != null && searchQuery.isNotEmpty) {
      data['k'] = searchQuery;
    }

    final dynamic response = await _assetRepo.getAssetUsers(
      clientId: clientId.toString(),
      data: data,
    );

    List<Map<String, String>> fetchedUsers = [];

    if (response != null) {
      if (response is GetAssetUserResponse) {
        for (var datum in response.data) {
          fetchedUsers.add({
            'id': datum.id,
            'name': "${datum.firstName} ${datum.lastName}".trim(),
          });
        }
      } else if (response is Map<String, dynamic>) {
        try {
          final userResponse = GetAssetUserResponse.fromJson(response);
          for (var datum in userResponse.data) {
            fetchedUsers.add({
              'id': datum.id,
              'name': "${datum.firstName} ${datum.lastName}".trim(),
            });
          }
        } catch (e) {
          LoggerService.log("Error parsing response: $e");
        }
      }
    }
    
    users = fetchedUsers;
    filteredUsers = fetchedUsers;
    
  } catch (e, stackTrace) {
    LoggerService.log("Error loading users: $e \nStack: $stackTrace");
  } finally {
    isLoadingUsers = false;
    update(['filter_update']);
  }
}

  void searchUser(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      loadUsers(searchQuery: query);
    });
  }

  void selectUser(String userId) {
    selectedUserId = userId;
    searchController.clear();
    filteredUsers = users;
    update();
  }

  void clearUser() {
    selectedUserId = null;
    searchController.clear();
    filteredUsers = users;
    update();
  }

  void setPriority(String? value) {
    if (value != null) {
      selectedPriority = value;
      update();
    }
  }

  void setRequestType(String? value) {
    if (value != null) {
      selectedRequestType = value;
      update();
    }
  }

  void setStatus(String? value) {
    if (value != null) {
      selectedStatus = value;
      update();
    }
  }

  void clearAllFilters() {
    selectedPriority = 'all priority';
    selectedRequestType = 'all request type';
    selectedStatus = 'all status';
    selectedUserId = null;
    searchController.clear();
    filteredUsers = users;
    update();
  }

  Map<String, dynamic> getFilters() {
    final filters = <String, dynamic>{};

    if (selectedUserId != null) {
      filters['user'] = selectedUserId;
    }

    if (selectedPriority != 'all priority') {
      filters['priority'] = selectedPriority;
    }

    if (selectedRequestType != 'all request type') {
      filters['requestType'] = selectedRequestType;
    }

    if (selectedStatus != 'all status') {
      String statusValue = selectedStatus;
      if (selectedStatus == 'in progress') {
        statusValue = 'in_progress';
      } else if (selectedStatus == 'pending approval') {
        statusValue = 'pending_approval';
      }
      filters['status'] = statusValue;
    }

    return filters;
  }

  bool get hasActiveFilters {
    return selectedUserId != null ||
        selectedPriority != 'all priority' ||
        selectedRequestType != 'all request type' ||
        selectedStatus != 'all status';
  }
}