// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/utils/dependency_locator.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../utils/constants/app_colors.dart';
import '../../utils/constants/app_images.dart';
import '../../utils/constants/local_storage_key_strings.dart';
import '../../utils/logger_service.dart';
import '../../utils/mic/office_book_webluncher.dart';
import '../../utils/navigation/app_routes.dart';
import '../../utils/networks/end_point.dart';
import '../../utils/networks/toast_services/toast_services.dart';
import '../../utils/themes/app_text_style.dart';
import '../../features/dashboard/controller/calendar_controller.dart';
import '../../features/dashboard/controller/shift_controller.dart';
import '../../features/profile/controller/profile_controller.dart';
import '../../features/leave/controller/leave_controller.dart';
import '../../features/leave_request/controller/leave_request_controller.dart';
import '../../features/regulation_request/controller/regulation_controller.dart';
import 'model/app_version_model_response.dart';
import 'model/get_user_model_repsponse.dart';
import 'model/get_user_permission_response.dart';
import 'repo/bottom_bar_repo.dart';
import '../../features/employeepip/repo/employee_pip_repo.dart';

class BottomNavBarController extends GetxController {
  final String bottomBarWidgetKey = 'bottomBarWidgetKey';
  final BottomRepo _repo = getIt<BottomRepo>();
  int _bottomNavIndex = 0;
  List<String> _bottomNavIconPaths = [];
  List<String> _navigationRoutes = [];
  GetUserModelResponse? _getUserModelResponse;
  UserPermissionResponseModel? _userPermissionResponseModel;
  bool isLoading = false;
  bool _hasNoPermissions = false;
  bool _hasApiError = false;
  bool _usingCachedData = false; // Track if we're using cached data
  bool _hasPipPermission = false; 
  bool _hasHostelPermission = false; 

  // Storage keys for caching
  static const String _cachedUserModelKey = 'cached_user_model';
  static const String _cachedPermissionsKey = 'cached_permissions';
  static const String _cacheTimestampKey = 'cache_timestamp';
  static const String _cachedClientIdKey = 'cached_client_id';
  static const String _cachedRoleIdKey = 'cached_role_id';
  static const String _cachedPipPermissionKey = 'cached_pip_permission';
  static const String _cachedHostelPermissionKey = 'cached_hostel_permission';

  // Cache validity period (24 hours)
  static const Duration _cacheValidityDuration = Duration(hours: 24);

  // Track navigation history for sequential back navigation
  List<int> _navigationHistory = [0]; // Start with dashboard (index 0)
  bool _isNavigating = false; // Add this flag

  Future<void> navigateToTabByRoute(String targetRoute) async {
    final controller = Get.find<BottomNavBarController>();

    // If navigation routes are empty, we need to fetch data first
    // This often happens when navigating from a terminated state via notification
    if (controller._navigationRoutes.isEmpty) {
      LoggerService.log(
          "Navigation routes empty in navigateToTabByRoute, fetching data...");
      await controller.fetchBottomNavData();
    }

    final targetIndex = controller._navigationRoutes.indexOf(targetRoute);
    if (targetIndex != -1) {
      controller.updateBottomNavIndex(targetIndex);
    } else {
      LocalStorageKeyStrings.appNavKey.currentContext?.push(targetRoute);
    }
  }

  // Navigation configuration with permission codes from API
  final List<NavigationItem> _navigationConfig = [
    NavigationItem(
      moduleName: 'Attendence',
      iconIndex: 0,
      route: AppRoutes.dashboardScreen,
      permissionCode: 'AT',
    ),
    NavigationItem(
      moduleName: 'My HRMS',
      iconIndex: 1,
      route: AppRoutes.leave,
      permissionCode: 'LM',
    ),
    NavigationItem(
      moduleName: 'Certificates',
      iconIndex: 4,
      route: AppRoutes.certificateScreen,
      permissionCode: 'C',
    ),
    NavigationItem(
      moduleName: 'Admission & Fees',
      iconIndex: 5,
      route: AppRoutes.feesDetailsScreen,
      permissionCode: 'MAD',
    ),
    NavigationItem(
      moduleName: 'Library',
      iconIndex: 6,
      route: AppRoutes.libraryScreen,
      permissionCode: 'RB',
    ),
    NavigationItem(
      moduleName: 'Hostel',
      iconIndex: 7,
      route: AppRoutes.gatePassScreen,
      permissionCode: 'GR',
    ),
    NavigationItem(
      moduleName: 'transport_management',
      iconIndex: 8,
      route: AppRoutes.tripMainScreen,
      permissionCode: 'TM',
    ),
    NavigationItem(
      moduleName: 'documents',
      iconIndex: 9,
      route: AppRoutes.documentScreen,
      permissionCode: 'D',
    ),
    NavigationItem(
      moduleName: 'hostel_fees_details',
      iconIndex: 10,
      route: AppRoutes.hostelFess,
      permissionCode: 'HFD',
    ),
    NavigationItem(
      moduleName: 'my_assignment',
      iconIndex: 11,
      route: AppRoutes.assigmentScreen,
      permissionCode: 'MA',
    ),
    NavigationItem(
        moduleName: "Organization Settings",
        iconIndex: 12,
        route: AppRoutes.noticeBoardScreen,
        permissionCode: 'NB'),
    NavigationItem(
        moduleName: "Syllabus Planner",
        iconIndex: 13,
        route: AppRoutes.syllabusScreen,
        permissionCode: 'CP'),
    NavigationItem(
        moduleName: "Asset Management",
        iconIndex: 13,
        route: AppRoutes.assetManagmentScreen,
        additionalPermissionCodes: ['ASCH', 'MAR']),

    NavigationItem(
        moduleName: "Timetable",
        iconIndex: 14,
        route: AppRoutes.timeTableScreen,
        permissionCode: 'WT',
        permissionAction: 'read'),

    // PayRole
    NavigationItem(
        moduleName: 'Payroll Management',
        iconIndex: 15,
        route: AppRoutes.payrollScreen,
        permissionCode: 'PMP',
        permissionAction: 'read'),

    // Trip Details Module
    NavigationItem(
      moduleName: 'transport_management',
      iconIndex: 16,
      route: AppRoutes.tripDetailsScreen,
      permissionCode: 'TM',
    ),

    // Hostel Attendance Screen
    NavigationItem(
        moduleName: 'hostel_attendance',
        iconIndex: 17,
        route: AppRoutes.hostelAttendanceScreen,
        permissionCode: 'HLA',
        permissionAction: 'create'),
    NavigationItem(
      moduleName: 'hostel_attendance',
      iconIndex: 18,
      route: AppRoutes.hostelAttendanceDetailScreen,
      permissionCode: 'HLA',
      isHostel: true,
    ),
    NavigationItem(
        moduleName: 'Exam',
        iconIndex: 19,
        route: AppRoutes.examScreen,
        permissionCode: 'EME',
        permissionAction: 'read'),
    NavigationItem(
      moduleName: 'My HRMS',
      iconIndex: 20,
      route: AppRoutes.employeePipScreen,
      permissionCode: 'LM',
      isPip: true,
    ),
  ];

  // Getters
  int get getBottomNavIndex => _bottomNavIndex;
  List<String> get getBottomNavIconPaths => _bottomNavIconPaths;
  GetUserModelResponse? get getUserModelResponse => _getUserModelResponse;
  UserPermissionResponseModel? get getUserPermissionModelResponse =>
      _userPermissionResponseModel;
  List<int> get navigationHistory => List.unmodifiable(_navigationHistory);
  bool get hasNoPermissions => _hasNoPermissions;
  bool get hasApiError => _hasApiError;
  bool get usingCachedData => _usingCachedData; // Expose cached data status

  void updateBottomNavIndex(int newIndex) async {
    if (_isNavigating) return; // Prevent rapid tab switching
    _isNavigating = true;

    if (newIndex >= 0 && newIndex < _navigationRoutes.length) {
      // Remove index if it already exists to ensure uniqueness
      _navigationHistory.remove(newIndex);
      _navigationHistory.add(newIndex); // Push new index to top

      // Limit history size (optional)
      if (_navigationHistory.length > 20) {
        _navigationHistory.removeAt(0);
      }

      _bottomNavIndex = newIndex;

      // Add null check for context
      try {
        LocalStorageKeyStrings.appNavKey.currentContext
            ?.go(_navigationRoutes[newIndex]);
      } catch (e) {
        LoggerService.log("Navigation error: $e");
        // Fallback to basic navigation setup
        _setEmergencyNavigation();
      }

      update([bottomBarWidgetKey]);
    }

    // Add a short delay before allowing another navigation
    await Future.delayed(const Duration(milliseconds: 300));
    _isNavigating = false;
  }

  /// Handle back button press with unique reverse navigation
  /// Returns true if back navigation was handled, false if app should exit
  bool handleBackNavigation() {
    if (_navigationRoutes.isEmpty) return false;

    if (_navigationHistory.length <= 1) return false;

    // Remove current screen
    _navigationHistory.removeLast();

    // Get the previous screen (now top of the stack)
    int previousIndex = _navigationHistory.last;

    if (previousIndex < 0 || previousIndex >= _navigationRoutes.length) {
      previousIndex = 0;
      _navigationHistory = [0];
    }

    _bottomNavIndex = previousIndex;

    try {
      String targetRoute = _navigationRoutes[previousIndex];
      LocalStorageKeyStrings.appNavKey.currentContext?.go(targetRoute);
      update([bottomBarWidgetKey]);
    } catch (e) {
      LoggerService.log("Back navigation error: $e");
      return false;
    }

    return true;
  }

  /// Reset navigation history (useful when navigating to dashboard from drawer)
  void resetNavigationHistory() {
    _navigationHistory.clear();
    _navigationHistory.add(0);
    _bottomNavIndex = 0;
    update([bottomBarWidgetKey]);
  }

  /// Clear navigation history for logout or similar actions
  void clearNavigationHistory() {
    _navigationHistory.clear();
    _bottomNavIndex = 0;
  }

  /// Get current navigation path as string (for debugging)
  String getNavigationPath() {
    return _navigationHistory.join(' → ');
  }

  /// Get unique navigation path (what user sees during reverse)
  String getUniqueNavigationPath() {
    return _navigationHistory.reversed.join(' → ');
  }

  /// Check if cached data is valid
  bool _isCacheValid(String? currentClientId, String? currentRoleId) {
    final box = GetStorage();

    // Check if cache timestamp exists
    final cacheTimestamp = box.read<int>(_cacheTimestampKey);
    if (cacheTimestamp == null) {
      LoggerService.log("No cache timestamp found");
      return false;
    }

    // Check if cache is within validity period
    final cacheTime = DateTime.fromMillisecondsSinceEpoch(cacheTimestamp);
    final now = DateTime.now();
    final isWithinValidityPeriod =
        now.difference(cacheTime) < _cacheValidityDuration;

    if (!isWithinValidityPeriod) {
      LoggerService.log(
          "Cache expired: ${now.difference(cacheTime)} > ${_cacheValidityDuration}");
      return false;
    }

    // Check if client ID and role ID match
    final cachedClientId = box.read<String>(_cachedClientIdKey);
    final cachedRoleId = box.read<String>(_cachedRoleIdKey);

    final clientIdMatches = cachedClientId == currentClientId;
    final roleIdMatches = cachedRoleId == currentRoleId;

    if (!clientIdMatches || !roleIdMatches) {
      LoggerService.log(
          "Cache ID mismatch - Client: $clientIdMatches, Role: $roleIdMatches");
      return false;
    }

    LoggerService.log("Cache is valid - Age: ${now.difference(cacheTime)}");
    return true;
  }

  /// Load cached permissions data
  bool _loadCachedData() {
    try {
      final box = GetStorage();

      // Load cached user model
      final cachedUserModelJson =
          box.read<Map<String, dynamic>>(_cachedUserModelKey);
      if (cachedUserModelJson != null) {
        _getUserModelResponse =
            GetUserModelResponse.fromJson(cachedUserModelJson);
        LoggerService.log(
            "Loaded cached user model with ${_getUserModelResponse?.modules?.length ?? 0} modules");
      }

      // Load cached permissions
      final cachedPermissionsJson =
          box.read<Map<String, dynamic>>(_cachedPermissionsKey);
      if (cachedPermissionsJson != null) {
        _userPermissionResponseModel =
            UserPermissionResponseModel.fromJson(cachedPermissionsJson);
        LoggerService.log(
            "Loaded cached permissions with ${_userPermissionResponseModel?.permissions?.length ?? 0} permissions");
      }

      _hasPipPermission = box.read<bool>(_cachedPipPermissionKey) ?? false;
      _hasHostelPermission = box.read<bool>(_cachedHostelPermissionKey) ?? false;

      // Return true if we have at least some data
      bool hasData =
          _getUserModelResponse != null || _userPermissionResponseModel != null;

      if (hasData) {
        _usingCachedData = true;
        LoggerService.log("Successfully loaded cached data");
      } else {
        LoggerService.log("No cached data available");
      }

      return hasData;
    } catch (e) {
      LoggerService.log("Error loading cached data: $e");
      return false;
    }
  }

  /// Save permissions data to cache
  void _saveCachedData(String? clientId, String? roleId) {
    try {
      final box = GetStorage();
      final now = DateTime.now();

      // Save user model if available
      if (_getUserModelResponse != null) {
        box.write(_cachedUserModelKey, _getUserModelResponse!.toJson());
        LoggerService.log("Saved user model to cache");
      }

      // Save permissions if available
      if (_userPermissionResponseModel != null) {
        box.write(
            _cachedPermissionsKey, _userPermissionResponseModel!.toJson());
        LoggerService.log("Saved permissions to cache");
      }

      // Save metadata
      box.write(_cacheTimestampKey, now.millisecondsSinceEpoch);
      box.write(_cachedClientIdKey, clientId);
      box.write(_cachedRoleIdKey, roleId);
      box.write(_cachedPipPermissionKey, _hasPipPermission);
      box.write(_cachedHostelPermissionKey, _hasHostelPermission);

      LoggerService.log(
          "Saved cache metadata - Timestamp: ${now.toIso8601String()}, PIP: $_hasPipPermission, Hostel: $_hasHostelPermission");
    } catch (e) {
      LoggerService.log("Error saving cached data: $e");
    }
  }

  /// Clear cached data
  void _clearCachedData() {
    try {
      final box = GetStorage();
      box.remove(_cachedUserModelKey);
      box.remove(_cachedPermissionsKey);
      box.remove(_cacheTimestampKey);
      box.remove(_cachedClientIdKey);
      box.remove(_cachedRoleIdKey);
      box.remove(_cachedPipPermissionKey);
      box.remove(_cachedHostelPermissionKey);
      LoggerService.log("Cleared cached permissions data");
    } catch (e) {
      LoggerService.log("Error clearing cached data: $e");
    }
  }

  Future<void> fetchBottomNavData({bool navigateAfterFetch = false}) async {
    try {
      _setLoading(true);
      _hasApiError = false;
      _usingCachedData = false;

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      String? roleId =
          GetStorage().read(LocalStorageKeyStrings.roleId.toString());

      LoggerService.log("=== FETCHING DATA ===");
      LoggerService.log("Client ID: $clientId");
      LoggerService.log("Role ID: $roleId");

      // Validate required IDs
      if (clientId == null || clientId.isEmpty) {
        LoggerService.log("Client ID is null or empty");
        _handleMissingClientId();
        return;
      }

      if (roleId == null || roleId.isEmpty) {
        LoggerService.log("Role ID is null or empty");
        _handleMissingRoleId();
        return;
      }

      // Check if we can use cached data
      if (_isCacheValid(clientId, roleId)) {
        LoggerService.log("Using valid cached data");
        if (_loadCachedData()) {
          _setupNavigation();
          _setLoading(false);

          // Show toast indicating cached data is being used
          // ToastServices.info("Offline Mode", "Using cached data");

          if (navigateAfterFetch && !_shouldNavigateToNoPermissionScreen()) {
            LoggerService.log("Navigating to dashboard with cached data");
            LocalStorageKeyStrings.appNavKey.currentContext
                ?.go(AppRoutes.dashboardScreen);
          }
          return;
        }
      }

      // Try to fetch fresh data from API
      bool apiSuccess = false;

      // 🔄 Fetch user model
      try {
        LoggerService.log("Fetching user model data...");
        _getUserModelResponse = await _repo
            .getBottomModel(clienId: clientId)
            .timeout(const Duration(seconds: 30));
        LoggerService.log("User Model Response: Success");
        apiSuccess = true;
      } catch (e) {
        LoggerService.log("Error fetching user model: $e");
        _getUserModelResponse = null;
        _hasApiError = true;
      }

      // 🔄 Fetch permissions
      try {
        LoggerService.log("Fetching permissions data...");
        _userPermissionResponseModel = await _repo
            .getBottomUserPermission(
                clienId: GetStorage().read(LocalStorageKeyStrings.clientId),
                roleId: roleId)
            .timeout(const Duration(seconds: 30));
        LoggerService.log("Permission Response: Success");
        apiSuccess = true;
      } catch (e) {
        LoggerService.log("Error fetching permissions: $e");
        _userPermissionResponseModel = null;
        _hasApiError = true;
      }

      try {
        final pipRepo = EmployeePipRepo();
        final pipPermission =
            await pipRepo.checkPipPermission(clientId: clientId);
        _hasPipPermission = pipPermission?.pip.hasPermission ?? false;
        _hasHostelPermission = pipPermission?.hostel.hasPermission ?? false;
        LoggerService.log("PIP Permission: $_hasPipPermission, Hostel Permission: $_hasHostelPermission");
      } catch (e) {
        LoggerService.log("Error fetching permissions: $e");
        _hasPipPermission = false;
        _hasHostelPermission = false;
      }

      // If API failed, try to use cached data as fallback
      if (_hasApiError && !apiSuccess) {
        LoggerService.log(
            "API failed, attempting to load cached data as fallback");

        if (_loadCachedData()) {
          LoggerService.log("Successfully loaded cached data as fallback");
          _setupNavigation();
          _setLoading(false);

          // Show toast indicating fallback to cached data
          ToastServices.warning("Connection Issue",
              "Using cached data. Some information may be outdated.");

          if (navigateAfterFetch && !_shouldNavigateToNoPermissionScreen()) {
            LoggerService.log(
                "Navigating to dashboard with fallback cached data");
            LocalStorageKeyStrings.appNavKey.currentContext
                ?.go(AppRoutes.dashboardScreen);
          }
          return;
        } else {
          LoggerService.log("No cached data available for fallback");
        }
      } else if (apiSuccess) {
        // API succeeded, save fresh data to cache
        LoggerService.log("API successful, saving fresh data to cache");
        _saveCachedData(clientId, roleId);
        _usingCachedData = false;
      }

      // Continue with normal flow
      if (_hasApiError && !_usingCachedData) {
        LoggerService.log("API errors occurred and no cached data available");
        ToastServices.error("Connection Error",
            "Unable to load data. Please check your internet connection.");
      } else if (_shouldNavigateToNoPermissionScreen()) {
        LoggerService.log("Navigating to no permission screen");
        _setLoading(false);
        LocalStorageKeyStrings.appNavKey.currentContext
            ?.go(AppRoutes.permissioinDeniedScreen);
        return;
      } else {
        LoggerService.log("Setting up navigation");
        _setupNavigation();

        if (navigateAfterFetch && !_shouldNavigateToNoPermissionScreen()) {
          LoggerService.log(
              "🔄 Group switch successful - navigating to dashboard");
          LocalStorageKeyStrings.appNavKey.currentContext
              ?.go(AppRoutes.dashboardScreen);
        }
      }

      _setLoading(false);
      LoggerService.log("=== DATA FETCH COMPLETED ===");
    } catch (e) {
      _setLoading(false);
      _hasApiError = true;
      LoggerService.log("Unexpected error in fetchBottomNavData: $e");

      // Try cached data as final fallback
      if (_loadCachedData()) {
        LoggerService.log("Using cached data after unexpected error");
        _setupNavigation();
        ToastServices.warning(
            "Error", "Using cached data due to unexpected error");
      } else {
        _handleDataFetchError(e);
      }
    }
  }

  // Handle missing client ID
  void _handleMissingClientId() {
    LoggerService.log("Client ID missing - redirecting to login");
    _setLoading(false);
    _hasApiError = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // ToastServices.error("Session Error", "Please login again");
      try {
        LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRoutes.splash);
      } catch (e) {
        LoggerService.log("Navigation error: $e");
      }
    });
  }

  // Handle missing role ID
  void _handleMissingRoleId() {
    LoggerService.log(
        "Role ID missing - trying cached data or setting up basic navigation");

    // Try to load cached data first
    if (_loadCachedData()) {
      LoggerService.log("Using cached data for missing role ID");
      _setupNavigation();
      _setLoading(false);
      ToastServices.warning("Limited Access",
          "Using cached data - some features may not be available");
      return;
    }

    _setLoading(false);
    _hasApiError = true;
    _setEmergencyNavigation();
    ToastServices.warning(
        "Limited Access", "Some features may not be available");
  }

  // Helper method to check if navigation to no permission screen is needed
  bool _shouldNavigateToNoPermissionScreen() {
    // If we have API errors and no cached data, don't navigate to no permission screen
    if (_hasApiError && !_usingCachedData) return false;

    // Check if user model response is null or empty
    bool hasNoModules = _getUserModelResponse == null ||
        _getUserModelResponse?.modules == null ||
        _getUserModelResponse!.modules!.isEmpty;

    // Check if permission response is null, empty array, or count is 0
    bool hasNoPermissions = _userPermissionResponseModel == null ||
        _userPermissionResponseModel?.permissions == null ||
        _userPermissionResponseModel!.permissions!.isEmpty ||
        (_userPermissionResponseModel?.count != null &&
            _userPermissionResponseModel?.count == 0);

    // Additional check for API response structure
    if (_userPermissionResponseModel != null) {
      // Check if success is false
      if (_userPermissionResponseModel!.success == false) {
        LoggerService.log("API returned success: false");
        return true;
      }

      // Check if count explicitly shows 0 permissions
      if (_userPermissionResponseModel?.count != null &&
          _userPermissionResponseModel!.count! <= 0) {
        LoggerService.log("Permission count is 0 or negative");
        return true;
      }
    }

    // Check if user has only very basic access (no meaningful permissions)
    bool hasMinimalAccess = false;
    if (_userPermissionResponseModel?.permissions != null &&
        _userPermissionResponseModel!.permissions!.isNotEmpty) {
      // Count meaningful permissions (exclude basic ones like 'Read' only)
      int meaningfulPermissions = _userPermissionResponseModel!.permissions!
          .where((permission) =>
              permission.actions != null &&
              permission.actions!.isNotEmpty &&
              (permission.actions!.length > 1 || // More than just 'Read'
                  !permission.actions!.every(
                      (action) => action.toLowerCase().trim() == 'read')))
          .length;

      hasMinimalAccess = meaningfulPermissions == 0;
    }

    LoggerService.log("=== PERMISSION CHECK ===");
    LoggerService.log(
        "User Model Response: ${_getUserModelResponse != null ? 'Available' : 'Null'}");
    LoggerService.log(
        "Permission Response: ${_userPermissionResponseModel != null ? 'Available' : 'Null'}");
    LoggerService.log(
        "Permission Success: ${_userPermissionResponseModel?.success}");
    LoggerService.log(
        "Permission Count: ${_userPermissionResponseModel?.count}");
    LoggerService.log(
        "Permission Array Length: ${_userPermissionResponseModel?.permissions?.length}");
    LoggerService.log("Has no modules: $hasNoModules");
    LoggerService.log("Has no permissions: $hasNoPermissions");
    LoggerService.log("Has minimal access: $hasMinimalAccess");
    LoggerService.log("Has PIP Permission: $_hasPipPermission");
    LoggerService.log("Has Hostel Permission: $_hasHostelPermission");
    LoggerService.log("API Error: $_hasApiError");
    LoggerService.log("Using cached data: $_usingCachedData");
    
    if (_hasPipPermission || _hasHostelPermission) {
      return false;
    }

    LoggerService.log(
        "Should navigate to no permission: ${hasNoModules || hasNoPermissions || hasMinimalAccess}");
    LoggerService.log("========================");

    return hasNoModules || hasNoPermissions || hasMinimalAccess;
  }

  // Enhanced error handling
  void _handleDataFetchError(dynamic error) {
    LoggerService.log("Error fetching bottom nav data: $error");
    _hasApiError = true;

    // Determine error type and show appropriate message
    String errorMessage = "Something went wrong. Please try again later.";

    if (error.toString().contains('401') ||
        error.toString().contains('Unauthorized')) {
      errorMessage = "Your session has expired. Please login again.";
      _handleUnauthorizedError();
      return;
    } else if (error.toString().contains('403') ||
        error.toString().contains('Forbidden')) {
      errorMessage = "You don't have permission to access this data.";
      _setEmergencyNavigation();
    } else if (error.toString().contains('404') ||
        error.toString().contains('Not Found')) {
      errorMessage = "User data not found. Please contact your administrator.";
      _setEmergencyNavigation();
    } else if (error.toString().contains('timeout') ||
        error.toString().contains('connection')) {
      errorMessage =
          "Connection timeout. Please check your internet connection.";
      _setEmergencyNavigation();
    } else {
      // For any other error, set up emergency navigation
      _setEmergencyNavigation();
    }

    ToastServices.error("Error", errorMessage);
  }

  // Handle unauthorized access
  void _handleUnauthorizedError() {
    // Clear user data and cache
    GetStorage().erase();
    _clearCachedData();

    // Navigate to login screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        if (LocalStorageKeyStrings.appNavKey.currentContext != null) {
          LocalStorageKeyStrings.appNavKey.currentContext!.go(AppRoutes.splash);
        }
      } catch (e) {
        LoggerService.log("Error navigating to splash: $e");
      }
    });
  }

  void _setLoading(bool value) {
    isLoading = value;
    update([bottomBarWidgetKey]);
  }

  void _setupNavigation() {
    _clearNavigationData();

    // Always show dashboard as first item
    _bottomNavIconPaths.add(AppImages.bottomNavIconPaths[0]);
    _navigationRoutes.add(AppRoutes.dashboardScreen);

    // Setup other navigation items based on modules and permissions
    int accessibleItems = 1; // Dashboard is always accessible

    for (int i = 1; i < _navigationConfig.length; i++) {
      NavigationItem navItem = _navigationConfig[i];
      if (_shouldShowNavigationItem(navItem)) {
        // Ensure we don't exceed available icons
        if (navItem.iconIndex < AppImages.bottomNavIconPaths.length) {
          _bottomNavIconPaths
              .add(AppImages.bottomNavIconPaths[navItem.iconIndex]);
          _navigationRoutes.add(navItem.route);
          accessibleItems++;
        }
      }
    }

    // Check if user has very limited access (only dashboard)
    _hasNoPermissions = accessibleItems <= 1;

    LoggerService.log("=== NAVIGATION SETUP ===");
    LoggerService.log("Accessible items: $accessibleItems");
    LoggerService.log("Has no permissions: $_hasNoPermissions");
    LoggerService.log("Using cached data: $_usingCachedData");
    LoggerService.log("Navigation routes: $_navigationRoutes");
    LoggerService.log("Navigation icons: ${_bottomNavIconPaths.length}");
    LoggerService.log("========================");
  }

  bool _shouldShowNavigationItem(NavigationItem navItem) {
    if (navItem.isPip && !_hasPipPermission) {
      return false;
    }

    if (navItem.isHostel && !_hasHostelPermission) {
      return false;
    }

    // If using cached data or API error, be more permissive
    if (_usingCachedData || _hasApiError) {
      // If we have cached data, use it; otherwise only show items without permissions
      if (_usingCachedData) {
        return _checkNavigationItemWithData(navItem);
      } else {
        if (navItem.isPip && _hasPipPermission) return true;
        if (navItem.isHostel && _hasHostelPermission) return true;

        return navItem.permissionCode == null;
      }
    }

    return _checkNavigationItemWithData(navItem);
  }

  bool _checkNavigationItemWithData(NavigationItem navItem) {
    if (navItem.isPip && _hasPipPermission) {
      return true;
    }
    
    if (navItem.isHostel && _hasHostelPermission) {
      return true;
    }
    
    if (navItem.isHostel && _hasHostelPermission) {
      return true;
    }
    
    // Check if module exists
    bool moduleExists = _moduleExists(navItem.moduleName);
    if (!moduleExists) {
      LoggerService.log("Module '${navItem.moduleName}' does not exist");
      return false;
    }

    // If no permission required (primary or additional), show the item
    if (navItem.permissionCode == null &&
        (navItem.additionalPermissionCodes == null ||
            navItem.additionalPermissionCodes!.isEmpty)) {
      LoggerService.log(
          "No permission required for '${navItem.moduleName}' - showing");
      return true;
    }

    // Check primary permission code
    bool hasPrimaryPermission = false;
    if (navItem.permissionCode != null) {
      if (navItem.permissionAction != null) {
        hasPrimaryPermission = hasPermissionAction(
            navItem.permissionCode!, navItem.permissionAction!);
        LoggerService.log("Timetable action check: $hasPrimaryPermission");
      } else {
        hasPrimaryPermission = _hasPermission(navItem.permissionCode!);
      }
    }
    if (hasPrimaryPermission) return true;
    if (navItem.additionalPermissionCodes != null &&
        navItem.additionalPermissionCodes!.isNotEmpty) {
      for (String code in navItem.additionalPermissionCodes!) {
        if (_hasPermission(code)) {
          LoggerService.log("Additional permission check passed: $code");
          return true;
        }
      }
    }

    return false;
  }

  bool _moduleExists(String moduleName) {
    if (_getUserModelResponse?.modules == null ||
        _getUserModelResponse!.modules!.isEmpty) {
      return false;
    }

    return _getUserModelResponse!.modules!.any((module) {
      String moduleNameFromApi = (module.name ?? '').trim();
      String configModuleName = moduleName.trim();

      if (moduleNameFromApi.isEmpty || configModuleName.isEmpty) {
        return false;
      }

      // Try exact match first
      if (moduleNameFromApi.toLowerCase() == configModuleName.toLowerCase()) {
        return true;
      }

      // Try contains match for flexibility
      return moduleNameFromApi
              .toLowerCase()
              .contains(configModuleName.toLowerCase()) ||
          configModuleName
              .toLowerCase()
              .contains(moduleNameFromApi.toLowerCase());
    });
  }

  bool _hasPermission(String permissionCode) {
    if (_userPermissionResponseModel?.permissions == null ||
        _userPermissionResponseModel!.permissions!.isEmpty) {
      return false;
    }

    return _userPermissionResponseModel!.permissions!.any((permission) {
      String? code = permission.permission?.code;
      return code != null &&
          code.trim().toLowerCase() == permissionCode.trim().toLowerCase();
    });
  }

  void _clearNavigationData() {
    _bottomNavIconPaths = [];
    _navigationRoutes = [];
    _hasNoPermissions = false;
  }

  void clearPermissionsData() {
    LoggerService.log("🔄 Clearing permissions data for group switch");
    _userPermissionResponseModel = null;
    _hasApiError = false;
    _hasNoPermissions = false;
    _usingCachedData = false;
    _clearNavigationData();
    // Note: We don't clear cached data here as it might be useful for fallback
    update([bottomBarWidgetKey]);
  }

  void refreshPermissionsUI() {
    LoggerService.log("🔄 Refreshing permissions UI");

    _clearNavigationData();

    update([bottomBarWidgetKey]);

    LoggerService.log("✅ Permissions UI refreshed");
  }

  void handleGroupSwitch() {
    LoggerService.log("🔄 Handling group switch");

    _clearNavigationData();

    _setLoading(true);

    update([bottomBarWidgetKey]);

    LoggerService.log("✅ Group switch handled - bottom nav hidden");
  }

  Future<void> refreshAllControllers() async {
    LoggerService.log("Refreshing all controllers after group switch");

    try {
      if (Get.isRegistered<CalendarController>()) {
        final calendarController = Get.find<CalendarController>();

        calendarController.clearAttendanceCache();
        await calendarController.getAttendanceData();

        if (Get.isRegistered<ProfileController>()) {
          final profileController = Get.find<ProfileController>();
          await profileController.getAllProfileUserData();
        }

        if (Get.isRegistered<ShiftController>()) {
          final shiftController = Get.find<ShiftController>();
          await shiftController.fetchShifts();
        }
      }

      if (Get.isRegistered<LeaveController>()) {
        final leaveController = Get.find<LeaveController>();
        leaveController.currentPage = 1;
        leaveController.lastFetchedPage = 0;
        leaveController.paginatedLeaveRequests.clear();
        leaveController.totalItems = 0;
        leaveController.isFetchingMore = false;

        leaveController.regularizationData.clear();
        leaveController.compensatoryOffData.clear();
        leaveController.regularizationCurrentPage = 1;
        leaveController.compensatoryOffCurrentPage = 1;
        leaveController.regularizationTotalItems = 0;
        leaveController.compensatoryOffTotalItems = 0;

        await leaveController.getAllLeaveRequest(isInitial: true);
        await leaveController.getAllLeaveCount();
        await leaveController.getAllManagerResponse();
      }

      if (Get.isRegistered<LeaveRequestController>()) {
        final leaveRequestController = Get.find<LeaveRequestController>();
        leaveRequestController.resetToPendingDefault();
        await leaveRequestController.getAllLeaveRequest();
      }

      if (Get.isRegistered<RegulationController>()) {
        final regulationController = Get.find<RegulationController>();
        regulationController.allregularizationrequests.clear();
        regulationController.allcompensatoryOffRequests.clear();
        regulationController.totalRequests = 0;
        regulationController.currentPage = 1;
        regulationController.hasMoreData = true;
        regulationController.resetAllStatusesToPending();
        regulationController.clearSelectionsForCurrentTab();

        await regulationController.getAllRegulizationRequest(
          page: 1,
          pageSize: regulationController.pageSize,
          reset: true,
        );
      }

      LoggerService.log("All controllers refreshed successfully");
    } catch (e) {
      LoggerService.log("Error refreshing controllers: $e");
    }
  }

  void _setEmergencyNavigation() {
    _clearNavigationData();

    // Ensure we have at least the dashboard icon
    if (AppImages.bottomNavIconPaths.isNotEmpty) {
      _bottomNavIconPaths = [AppImages.bottomNavIconPaths[0]];
      _navigationRoutes = [AppRoutes.dashboardScreen];
    } else {
      // Fallback if even icons are not available
      _bottomNavIconPaths = ['default_icon'];
      _navigationRoutes = [AppRoutes.dashboardScreen];
    }

    _hasNoPermissions = false;
    _bottomNavIndex = 0;
    _navigationHistory = [0];

    LoggerService.log("=== EMERGENCY NAVIGATION SET ===");
    LoggerService.log("Routes: $_navigationRoutes");
    LoggerService.log("Icons: ${_bottomNavIconPaths.length}");
    LoggerService.log("================================");
  }

  /// Navigate to no permission screen
  void navigateToNoPermissionScreen() {
    try {
      LocalStorageKeyStrings.appNavKey.currentContext
          ?.go(AppRoutes.permissioinDeniedScreen);
    } catch (e) {
      LoggerService.log("Error navigating to no permission screen: $e");
    }
  }

  /// Check if current user has sufficient permissions
  bool hasSufficientPermissions() {
    if ((_hasApiError && !_usingCachedData) ||
        _userPermissionResponseModel?.permissions == null) return false;

    // User should have at least one meaningful permission beyond basic access
    return _userPermissionResponseModel!.permissions!.length > 1;
  }

  bool get isOnPermissionDeniedScreen {
    try {
      final context = LocalStorageKeyStrings.appNavKey.currentContext;
      if (context == null) return false;

      final route = GoRouterState.of(context).uri.path;
      return route == AppRoutes.permissioinDeniedScreen;
    } catch (e) {
      LoggerService.log("Error checking current route: $e");
      return false;
    }
  }

  bool get shouldShowBottomNavigation {
    LoggerService.log("=== BOTTOM NAV VISIBILITY CHECK ===");
    LoggerService.log(
        "Is on permission denied screen: $isOnPermissionDeniedScreen");
    LoggerService.log("Has no permissions: $hasNoPermissions");
    LoggerService.log("Is loading: $isLoading");
    LoggerService.log("Using cached data: $_usingCachedData");
    LoggerService.log("Navigation routes count: ${_navigationRoutes.length}");

    if (isOnPermissionDeniedScreen) {
      LoggerService.log("❌ Hiding bottom nav: On permission denied screen");
      return false;
    }

    if (hasNoPermissions && !_usingCachedData) {
      LoggerService.log(
          "❌ Hiding bottom nav: User has no permissions and no cached data");
      return false;
    }

    if (isLoading) {
      LoggerService.log("❌ Hiding bottom nav: Currently loading");
      return false;
    }

    if (_navigationRoutes.isEmpty) {
      LoggerService.log("❌ Hiding bottom nav: No navigation routes available");
      return false;
    }

    LoggerService.log("✅ Showing bottom nav: All conditions met");
    LoggerService.log("================================");
    return true;
  }

  /// Get permission status message for user
  String getPermissionStatusMessage() {
    if (_hasApiError && !_usingCachedData) {
      return "Unable to verify permissions due to connection issues.";
    }

    if (_usingCachedData) {
      return "Using cached permissions data. Some information may be outdated.";
    }

    if (_hasNoPermissions) {
      return "You have limited access to the application. Please contact your administrator to request additional permissions.";
    }

    int permissionCount =
        _userPermissionResponseModel?.permissions?.length ?? 0;
    int moduleCount = _getUserModelResponse?.modules?.length ?? 0;

    return "You have access to $moduleCount modules with $permissionCount permissions.";
  }

  /// Get list of denied features for user information
  List<String> getDeniedFeatures() {
    List<String> deniedFeatures = [];

    for (var navItem in _navigationConfig) {
      if (navItem.permissionCode != null &&
          !_shouldShowNavigationItem(navItem)) {
        deniedFeatures.add(navItem.moduleName);
      }
    }

    return deniedFeatures;
  }

  // Helper methods for UI elements
  bool hasSpecificPermission(String permissionCode) {
    return _hasPermission(permissionCode);
  }

  bool hasPermissionAction(String permissionCode, String action) {
    if ((_hasApiError && !_usingCachedData) ||
        _userPermissionResponseModel?.permissions == null ||
        _userPermissionResponseModel!.permissions!.isEmpty) {
      return false;
    }

    try {
      var permission = _userPermissionResponseModel!.permissions!
          .firstWhereOrNull((p) =>
              p.permission?.code?.trim().toLowerCase() ==
              permissionCode.trim().toLowerCase());

      if (permission == null ||
          permission.actions == null ||
          permission.actions!.isEmpty) {
        return false;
      }

      return permission.actions!.any(
          (a) => (a ?? '').toLowerCase().trim() == action.toLowerCase().trim());
    } catch (e) {
      LoggerService.log("Error checking permission action: $e");
      return false;
    }
  }

  List<String> getAvailablePermissionCodes() {
    if ((_hasApiError && !_usingCachedData) ||
        _userPermissionResponseModel?.permissions == null) return [];

    return _userPermissionResponseModel!.permissions!
        .map((p) => p.permission?.code ?? '')
        .where((code) => code.isNotEmpty)
        .toList();
  }

  List<String> getAvailableModuleNames() {
    if ((_hasApiError && !_usingCachedData) ||
        _getUserModelResponse?.modules == null) return [];

    return _getUserModelResponse!.modules!
        .map((m) => m.name ?? '')
        .where((name) => name.isNotEmpty)
        .toList();
  }

  /// Force refresh permissions (clear cache and fetch fresh data)
  Future<void> forceRefreshPermissions(
      {bool navigateAfterFetch = false}) async {
    LoggerService.log("🔄 Force refreshing permissions - clearing cache");

    // Clear cached data to force fresh API call
    _clearCachedData();
    _usingCachedData = false;

    // Fetch fresh data
    await fetchBottomNavData(navigateAfterFetch: navigateAfterFetch);
  }

  /// Get cache information for debugging
  Map<String, dynamic> getCacheInfo() {
    final box = GetStorage();
    final cacheTimestamp = box.read<int>(_cacheTimestampKey);
    final cachedClientId = box.read<String>(_cachedClientIdKey);
    final cachedRoleId = box.read<String>(_cachedRoleIdKey);

    return {
      'hasCachedUserModel': box.hasData(_cachedUserModelKey),
      'hasCachedPermissions': box.hasData(_cachedPermissionsKey),
      'cacheTimestamp': cacheTimestamp != null
          ? DateTime.fromMillisecondsSinceEpoch(cacheTimestamp)
              .toIso8601String()
          : null,
      'cachedClientId': cachedClientId,
      'cachedRoleId': cachedRoleId,
      'usingCachedData': _usingCachedData,
      'cacheAge': cacheTimestamp != null
          ? DateTime.now()
              .difference(DateTime.fromMillisecondsSinceEpoch(cacheTimestamp))
              .toString()
          : null,
    };
  }

  // App version checking code remains the same...
  AppVersionModelResponse? _appVersionModelResponse;
  AppVersionModelResponse? get appVersionModelResponse =>
      _appVersionModelResponse;
  final String _dismissedVersionKey = 'dissmiss version key';
  bool _isVersionChecked = false;

  Future<bool> fetchAppVersion(BuildContext context) async {
    if (_isVersionChecked) return false;
    try {
      _appVersionModelResponse = await _repo.getAppVersionCheck();
      _isVersionChecked = true;
      final currentPlatform = Platform.isAndroid ? "android" : "ios";

      if (_appVersionModelResponse != null &&
          _appVersionModelResponse?.data != null) {
        final versionData = _appVersionModelResponse?.data?.firstWhere(
          (d) =>
              d.appName?.toLowerCase() == "schoolbook" &&
              d.platform?.toLowerCase() == currentPlatform,
          orElse: () => Datum(),
        );

        if (versionData?.latestVersion == null ||
            versionData?.minSupportedVersion == null) return false;

        final minSupported = versionData?.minSupportedVersion ?? '0.0.0';
        final latest = versionData?.latestVersion ?? '0.0.0';
        final storeUrl = versionData?.storeUrl ?? '';
        const currentVersion = EndPoint.currentAppVersion;

        final box = GetStorage();
        final dismissedVersion = box.read<String>(_dismissedVersionKey);

        if (_isVersionLess(currentVersion, minSupported)) {
          _showUpdateDialog(context, storeUrl, forceUpdate: true);
          return true; // Force update required
        } else if (_isVersionLess(currentVersion, latest)) {
          if (dismissedVersion != latest) {
            _showUpdateDialog(context, storeUrl,
                forceUpdate: false, version: latest);
          }
        }
      }
    } catch (e) {
      LoggerService.log('Version check error: $e');
    }
    return false;
  }

  bool _isVersionLess(String current, String latest) {
    List<int> curr = _normalizeVersion(current);
    List<int> lat = _normalizeVersion(latest);

    for (int i = 0; i < 3; i++) {
      if (curr[i] < lat[i]) return true;
      if (curr[i] > lat[i]) return false;
    }
    return false;
  }

  List<int> _normalizeVersion(String version) {
    return version
        .split('.')
        .map((e) => int.tryParse(e) ?? 0)
        .toList()
        .followedBy([0, 0, 0]) // pad to at least 3 parts
        .take(3)
        .toList();
  }

  void _showUpdateDialog(BuildContext context, String url,
      {bool forceUpdate = false, String? version}) {
    showDialog(
      context: context,
      barrierDismissible: !forceUpdate,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bottomBarBackColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: AppColors.redColorDark),
            const SizedBox(width: 8),
            Text(
              "Update Available",
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        content: Text(
          forceUpdate
              ? "A new version of the app is required to continue using it."
              : "A new version of the app is available. Would you like to update now?",
          style: AppTextStyle.mediumNormalText
              .copyWith(fontSize: 16, color: Colors.white70),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        actions: [
          if (!forceUpdate)
            TextButton(
              onPressed: () {
                if (version != null) {
                  final box = GetStorage();
                  box.write(_dismissedVersionKey, version);
                }
                Navigator.pop(context);
              },
              style: TextButton.styleFrom(
                foregroundColor: AppColors.parentBgColor,
              ),
              child: Text(
                "Later",
                style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 16,
                    color: AppColors.parentBgColor,
                    fontWeight: FontWeight.bold),
              ),
            ),
          20.width,
          ElevatedButton(
            onPressed: () {
              launchWebUrl(url);
              if (!forceUpdate) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.parentBgColor,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              "Update",
              style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 16,
                  color: Colors.white70,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

// Helper class for navigation configuration
class NavigationItem {
  final String moduleName;
  final int iconIndex;
  final String route;
  final String? permissionCode;
  final List<String>? additionalPermissionCodes;
  final String? permissionAction;
  final bool isPip;
  final bool isHostel;

  NavigationItem({
    required this.moduleName,
    required this.iconIndex,
    required this.route,
    this.permissionCode,
    this.additionalPermissionCodes,
    this.permissionAction,
    this.isPip = false,
    this.isHostel = false,
  });
}
