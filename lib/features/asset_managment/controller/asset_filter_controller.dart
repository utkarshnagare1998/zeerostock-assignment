import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import './assets_requiest_controller.dart';
import '../repo/asset_managment_repo.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../model/get_asset_user_response.dart';

class AssetFilterController extends GetxController {
  final Map<String, dynamic>? initialFilters;
 
  AssetFilterController({this.initialFilters});

  // Text controllers
  final TextEditingController userSearchController = TextEditingController();
  Timer? _debounceTimer;

  // Get AssetsController instance
  late final AssetsController assetsController;

  // Filter options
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
    'replacement',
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

  // Selected values
  String selectedPriority = 'all priority';
  String selectedRequestType = 'all request type';
  String selectedStatus = 'all status';
  String? selectedUserId;
  String? selectedUserName;
  String userSearchDraft = '';
  bool _isInternalUpdate = false;
  bool hasLocalChanges = false;

  // User list state
  bool isUserListVisible = false;
  List<Map<String, String>> users = [];
  List<Map<String, String>> filteredUsers = [];
  bool isLoadingUsers = false;
  bool hasAttemptedLoading = false;

  final IAssetRepo _assetRepo = AssetRepo();

  @override
  void onInit() {
    super.onInit();
   
    // Get AssetsController instance
    assetsController = Get.find<AssetsController>();
   
    // Apply initial filters if provided
    if (initialFilters != null) {
      _applyInitialFilters();
    }
   
    // Load users
    loadUsers();
  }

  void _applyInitialFilters() {
    if (initialFilters == null) return;
   
    if (initialFilters!['priority'] != null) {
      selectedPriority = initialFilters!['priority'];
    }
   
    if (initialFilters!['requestType'] != null) {
      selectedRequestType = initialFilters!['requestType'];
    }
   
    if (initialFilters!['status'] != null) {
      selectedStatus = initialFilters!['status'];
    }
   
    if (initialFilters!['user'] != null) {
      selectedUserId = initialFilters!['user'];
      selectedUserName = initialFilters!['userName'];

      if (selectedUserName != null) {
        _isInternalUpdate = true;
        userSearchController.text = selectedUserName!;
        _isInternalUpdate = false;
      } else {
        final user = users.firstWhereOrNull(
          (u) => u['id'] == selectedUserId
        );
        if (user != null) {
          selectedUserName = user['name'];
          _isInternalUpdate = true;
          userSearchController.text = user['name']!;
          _isInternalUpdate = false;
        }
      }
    }
  }

  void syncFiltersFromAssetsController(AssetsController assetsCtrl) {
    selectedStatus = assetsCtrl.selectedStatus;
    // Map AssetsController 'all' to AssetFilterController 'all status'
    if (selectedStatus == 'all') {
      selectedStatus = 'all status';
    } else if (selectedStatus == 'pending') {
      selectedStatus = 'pending_approval';
    }
    
    selectedPriority = assetsCtrl.selectedPriority ?? 'all priority';
    selectedRequestType = assetsCtrl.selectedRequestType ?? 'all request type';
    
    final newUserId = assetsCtrl.selectedUser;
    
    if (newUserId != null) {
       selectedUserId = newUserId;
       
       if (assetsCtrl.selectedUserName != null) {
         selectedUserName = assetsCtrl.selectedUserName;
       }
       
       if (selectedUserName == null) {
         final user = users.firstWhereOrNull((u) => u['id'] == selectedUserId);
         selectedUserName = user?['name'];
       }
              _isInternalUpdate = true;
       userSearchController.text = selectedUserName ?? '';
       _isInternalUpdate = false;
    } else {
       selectedUserId = null;
       selectedUserName = null;
       _isInternalUpdate = true;
       userSearchController.clear();
       _isInternalUpdate = false;
    }

    update();
    update(['user_dropdown_update']);
    hasLocalChanges = false;
  }

  @override
  void onClose() {
    userSearchController.dispose();
    _debounceTimer?.cancel();
    super.onClose();
  }

  Future<void> loadUsers({String? searchQuery}) async {
    isLoadingUsers = true;
    hasAttemptedLoading = true;
    if (searchQuery != null && searchQuery.isNotEmpty) {
      filteredUsers = []; // Clear current results to show loading state
    }
    update(['user_dropdown_update']);

    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
     
      if (clientId == null) {
        users = [];
        filteredUsers = [];
        isLoadingUsers = false;
        update();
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
        LoggerService.log("=== User Search Response Debug ===");
        LoggerService.log("Response type: ${response.runtimeType}");
        
        if (response is GetAssetUserResponse) {
          LoggerService.log("Response is GetAssetUserResponse");
          LoggerService.log("Response.data is null: ${response.data == null}");
          if (response.data != null) {
            LoggerService.log("Response.data length: ${response.data!.length}");
            for (var datum in response.data!) {
              final userId = datum.id.toString();
              final userName = "${datum.firstName} ${datum.lastName}".trim();
              LoggerService.log("Adding user: $userId - $userName");
              fetchedUsers.add({
                'id': userId,
                'name': userName,
              });
            }
          }
        } else if (response is Map<String, dynamic>) {
          LoggerService.log("Response is Map<String, dynamic>");
          try {
            final userResponse = GetAssetUserResponse.fromJson(response);
            LoggerService.log("Parsed response, data length: ${userResponse.data?.length ?? 0}");
            if (userResponse.data != null) {
              for (var datum in userResponse.data!) {
                final userId = datum.id.toString();
                final userName = "${datum.firstName} ${datum.lastName}".trim();
                LoggerService.log("Adding user: $userId - $userName");
                fetchedUsers.add({
                  'id': userId,
                  'name': userName,
                });
              }
            }
          } catch (e) {
            LoggerService.log("Error parsing response: $e");
          }
        }
        LoggerService.log("Total fetched users: ${fetchedUsers.length}");
      }
     
      if (searchQuery == null || searchQuery.isEmpty) {
        users = fetchedUsers;
      }
      filteredUsers = fetchedUsers;
      
      LoggerService.log("=== After Assignment ===");
      LoggerService.log("users.length: ${users.length}");
      LoggerService.log("filteredUsers.length: ${filteredUsers.length}");
      
      // Update AssetsController users list only on full load
      if (searchQuery == null || searchQuery.isEmpty) {
        assetsController.users = fetchedUsers;
        assetsController.update([assetsController.assetsKey]);
      }
     
    } catch (e, stackTrace) {
      LoggerService.log("Error loading users: $e \nStack: $stackTrace");
      users = [];
      filteredUsers = [];
    } finally {
      isLoadingUsers = false;
            if (selectedUserId != null && selectedUserName == null) {
        final user = users.firstWhereOrNull((u) => u['id'] == selectedUserId);
        if (user != null) {
          selectedUserName = user['name'];
          assetsController.selectedUserName = selectedUserName;
          
          _isInternalUpdate = true;
          userSearchController.text = selectedUserName ?? '';
          _isInternalUpdate = false;
        }
      }
      
      update(['user_dropdown_update']);
      update();
    }
  }

  void onUserSearchChanged(String query) {
    if (_isInternalUpdate) return;
    userSearchDraft = query;
    hasLocalChanges = true;

    // If the query is actually the selected user name, don't trigger a new search
    if (selectedUserName != null && query == selectedUserName) {
      return;
    }

    _debounceTimer?.cancel();
    
    // Clear filtered users immediately to show empty/loading state in UI
    filteredUsers = [];
    isUserListVisible = true;
    update(['user_dropdown_update']);

    if (query.isEmpty) {
      selectedUserId = null;
      selectedUserName = null;
      loadUsers(); // Load all users when query is cleared
      return;
    }
   
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      loadUsers(searchQuery: query);
    });
  }

  void toggleUserList() {
    isUserListVisible = !isUserListVisible;
    update(['user_dropdown_update']);
  }

  void openUserList() {
    isUserListVisible = true;
    update(['user_dropdown_update']);
  }

  void closeUserList() {
    isUserListVisible = false;
    update(['user_dropdown_update']);
  }

  void updateSelectedUser(String? userId, String? userName) {
    selectedUserId = userId;
    selectedUserName = userName;
    userSearchDraft = userName ?? '';
    hasLocalChanges = true;
   
    _isInternalUpdate = true;
    if (userName != null && userName.isNotEmpty) {
      userSearchController.text = userName;
    } else {
      userSearchController.clear();
    }
    _isInternalUpdate = false;
   
    isUserListVisible = false;
    update(['user_dropdown_update']);
  }

  void clearUser() {
    selectedUserId = null;
    selectedUserName = null;
    userSearchDraft = '';
    hasLocalChanges = true;
    userSearchController.clear();
    loadUsers(); // Refresh the list of all users
    update(['user_dropdown_update']);
  }

  void updateSelectedPriority(String? value) {
    if (value != null) {
      selectedPriority = value;
      hasLocalChanges = true;
      update();
    }
  }

  void updateSelectedRequestType(String? value) {
    if (value != null) {
      selectedRequestType = value;
      hasLocalChanges = true;
      update();
    }
  }

  void updateSelectedStatus(String? value) {
    if (value != null) {
      selectedStatus = value;
      hasLocalChanges = true;
      update();
    }
  }

  void onClearAll() {
    selectedPriority = 'all priority';
    selectedRequestType = 'all request type';
    selectedStatus = 'all status';
    selectedUserId = null;
    selectedUserName = null;
    hasLocalChanges = true;
    userSearchController.clear();
    loadUsers(); // Refresh the list of all users from API
    update();
    update(['user_dropdown_update']);
  }

  void markStateCommitted() {
    hasLocalChanges = false;
  }

  Map<String, dynamic> getAppliedFilters() {
    final filters = <String, dynamic>{};

    if (selectedUserId != null && selectedUserId!.isNotEmpty) {
      filters['user'] = selectedUserId;
      filters['userName'] = selectedUserName; // Include name for persistence
    }

    if (selectedPriority != 'all priority') {
      filters['priority'] = selectedPriority;
    }

    if (selectedRequestType != 'all request type') {
      filters['requestType'] = selectedRequestType;
    }

    if (selectedStatus != 'all status') {
      filters['status'] = selectedStatus;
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
