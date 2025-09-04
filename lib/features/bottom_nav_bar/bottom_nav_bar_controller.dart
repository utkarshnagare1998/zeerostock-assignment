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
import 'model/app_version_model_response.dart';
import 'model/get_user_model_repsponse.dart';
import 'model/get_user_permission_response.dart';
import 'repo/bottom_bar_repo.dart';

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
  bool _hasApiError = false; // Add flag to track API errors

  // Track navigation history for sequential back navigation
  List<int> _navigationHistory = [0]; // Start with dashboard (index 0)
  bool _isNavigating = false; // Add this flag

  void navigateToTabByRoute(String targetRoute) {
    final controller = Get.find<BottomNavBarController>();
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
      permissionCode: 'BK',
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
      moduleName: 'hostel_fees_template',
      iconIndex: 10,
      route: AppRoutes.hostelFess,
      permissionCode: 'HFT',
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
    // NavigationItem(
    //     moduleName: "Asset Management",
    //     iconIndex: 13,
    //     route: AppRoutes.assetManagmentScreen,
    //     permissionCode: 'ASMD'),

    // NavigationItem(
    //     moduleName: "Timetable",
    //     iconIndex: 14,
    //     route: AppRoutes.timeTableScreen,
    //     permissionCode: 'WT',
    //     permissionAction: 'read'), 

    //    NavigationItem(
    //   moduleName: 'Library',
    //   iconIndex: 8,
    //   route: AppRoutes.recentTripScreen,
    //   permissionCode: 'BK',
    // ),

    // NavigationItem(
    //   moduleName: 'Library',
    //   iconIndex: 9,
    //   route: AppRoutes.,
    //   permissionCode: 'BK',
    // ),
  ];

  // Getters
  int get getBottomNavIndex => _bottomNavIndex;
  List<String> get getBottomNavIconPaths => _bottomNavIconPaths;
  GetUserModelResponse? get getUserModelResponse => _getUserModelResponse;
  UserPermissionResponseModel? get getUserPermissionModelResponse =>
      _userPermissionResponseModel;
  List<int> get navigationHistory => List.unmodifiable(_navigationHistory);
  bool get hasNoPermissions => _hasNoPermissions;
  bool get hasApiError => _hasApiError; // Expose API error status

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

  Future<void> fetchBottomNavData({bool navigateAfterFetch = false}) async {
    try {
      _setLoading(true);
      _hasApiError = false;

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

      bool needsUserModel = _getUserModelResponse == null;
      LoggerService.log("Needs User Model: $needsUserModel");

      if (needsUserModel) {
        try {
          LoggerService.log("Fetching user model data...");
          _getUserModelResponse = await _repo
              .getBottomModel(clienId: clientId)
              .timeout(const Duration(seconds: 30));
          LoggerService.log("User Model Response: Success");
        } catch (e) {
          LoggerService.log("Error fetching user model: $e");
          _getUserModelResponse = null;
          _hasApiError = true;
        }
      } else {
        LoggerService.log("User model data already present, skipping API call");
      }

      bool needsPermissions = _userPermissionResponseModel == null;
      LoggerService.log("Needs Permissions: $needsPermissions");

      if (needsPermissions) {
        try {
          LoggerService.log("Fetching permissions data...");
          _userPermissionResponseModel = await _repo
              .getBottomUserPermission(
                  clienId: GetStorage().read(LocalStorageKeyStrings.clientId),
                  roleId: roleId)
              .timeout(const Duration(seconds: 30));
          LoggerService.log("Permission Response: Success");
        } catch (e) {
          LoggerService.log("Error fetching permissions: $e");
          _userPermissionResponseModel = null;
          _hasApiError = true;
        }
      } else {
        LoggerService.log("Permission data already present, skipping API call");
      }

      if (_hasApiError) {
        LoggerService.log("API errors occurred during fetch");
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
          LoggerService.log("🔄 Group switch successful - navigating to dashboard");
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
      _handleDataFetchError(e);
    }
  }

  // Handle missing client ID
  void _handleMissingClientId() {
    LoggerService.log("Client ID missing - redirecting to login");
    _setLoading(false);
    _hasApiError = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ToastServices.error("Session Error", "Please login again");
      try {
        LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRoutes.splash);
      } catch (e) {
        LoggerService.log("Navigation error: $e");
      }
    });
  }

  // Handle missing role ID
  void _handleMissingRoleId() {
    LoggerService.log("Role ID missing - setting up basic navigation");
    _setLoading(false);
    _hasApiError = true;
    _setEmergencyNavigation();

    ToastServices.warning(
        "Limited Access", "Some features may not be available");
  }

  // Handle API error by setting up basic navigation
  // void _handleApiErrorNavigation() {
  //   LoggerService.log("API error detected - setting up basic navigation");
  //   _setEmergencyNavigation();

  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     ToastServices.warning("Connection Issue",
  //         "Some features may not be available. Please check your connection.");
  //   });
  // }

  // Helper method to check if navigation to no permission screen is needed
  bool _shouldNavigateToNoPermissionScreen() {
    // If we have API errors, don't navigate to no permission screen
    if (_hasApiError) return false;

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
    LoggerService.log("API Error: $_hasApiError");
    LoggerService.log(
        "Should navigate to no permission: ${hasNoModules || hasNoPermissions || hasMinimalAccess}");
    LoggerService.log("========================");

    return hasNoModules || hasNoPermissions || hasMinimalAccess;
  }

  // Navigate to no permission screen
  // void _navigateToNoPermissionScreen() {
  //   // Set emergency navigation state
  //   _setEmergencyNoPermissionNavigation();

  //   // Show appropriate message
  //   String message = _getNoPermissionMessage();

  //   ToastServices.warning("Access Restricted", message);

  //   // Navigate to no permission screen after a short delay
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     Future.delayed(const Duration(milliseconds: 500), () {
  //       try {
  //         if (LocalStorageKeyStrings.appNavKey.currentContext != null) {
  //           LocalStorageKeyStrings.appNavKey.currentContext!
  //               .go(AppRoutes.permissioinDeniedScreen);
  //         }
  //       } catch (e) {
  //         LoggerService.log("Error navigating to permission denied screen: $e");
  //         // Fallback navigation
  //         _setEmergencyNavigation();
  //       }
  //     });
  //   });
  // }

  // Get appropriate message based on what data is missing
  // String _getNoPermissionMessage() {
  //   if (_hasApiError) {
  //     return "Unable to connect to server. Please check your internet connection.";
  //   }

  //   if (_getUserModelResponse == null) {
  //     return "Unable to load user modules. Please contact your administrator.";
  //   }

  //   if (_getUserModelResponse!.modules == null ||
  //       _getUserModelResponse!.modules!.isEmpty) {
  //     return "No modules assigned to your account. Please contact your administrator.";
  //   }

  //   if (_userPermissionResponseModel == null) {
  //     return "Unable to load user permissions. Please contact your administrator.";
  //   }

  //   if (_userPermissionResponseModel!.success == false) {
  //     return "Permission request failed. Please contact your administrator.";
  //   }

  //   if (_userPermissionResponseModel!.permissions == null ||
  //       _userPermissionResponseModel!.permissions!.isEmpty ||
  //       (_userPermissionResponseModel!.count != null &&
  //           _userPermissionResponseModel!.count! <= 0)) {
  //     return "No permissions assigned to your role. Please contact your administrator.";
  //   }

  //   return "Your account has limited access. Please contact your administrator for additional permissions.";
  // }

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
    // Clear user data
    GetStorage().erase();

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
    LoggerService.log("Navigation routes: $_navigationRoutes");
    LoggerService.log("Navigation icons: ${_bottomNavIconPaths.length}");
    LoggerService.log("========================");
  }

  bool _shouldShowNavigationItem(NavigationItem navItem) {
 if (_hasApiError) {
    return navItem.permissionCode == null;
  }

  // Check if module exists
  bool moduleExists = _moduleExists(navItem.moduleName);
  if (!moduleExists) {
    LoggerService.log("Module '${navItem.moduleName}' does not exist");
    return false;
  }

  // If no permission required, show the item
  if (navItem.permissionCode == null) {
      LoggerService.log(
          "No permission required for '${navItem.moduleName}' - showing");
    return true;
  }

  if (navItem.permissionCode == 'WT' && navItem.permissionAction != null) {
    bool hasAction = hasPermissionAction(navItem.permissionCode!, navItem.permissionAction!);
    LoggerService.log("Timetable action check: $hasAction");
    return hasAction;
  }
  return _hasPermission(navItem.permissionCode!);
  }

  bool _moduleExists(String moduleName) {
    if (_hasApiError ||
        _getUserModelResponse?.modules == null ||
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
    if (_hasApiError ||
        _userPermissionResponseModel?.permissions == null ||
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
    _clearNavigationData();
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

  /// Set emergency navigation when user has no meaningful permissions
  // void _setEmergencyNoPermissionNavigation() {
  //   // Clear existing navigation
  //   _bottomNavIconPaths.clear();
  //   _navigationRoutes.clear();

  //   // Add dashboard (always accessible)
  //   if (AppImages.bottomNavIconPaths.isNotEmpty) {
  //     _bottomNavIconPaths.add(AppImages.bottomNavIconPaths[0]);
  //     _navigationRoutes.add(AppRoutes.dashboardScreen);

  //     // Add a "No Access" navigation item that leads to permission screen
  //     if (AppImages.bottomNavIconPaths.length > 1) {
  //       _bottomNavIconPaths
  //           .add(AppImages.bottomNavIconPaths[1]); // Use any available icon
  //       _navigationRoutes.add(AppRoutes.permissioinDeniedScreen);
  //     }
  //   } else {
  //     // Fallback if icons are not available
  //     _bottomNavIconPaths.add('default_icon');
  //     _navigationRoutes.add(AppRoutes.dashboardScreen);
  //   }

  //   _hasNoPermissions = true;

  //   LoggerService.log("=== EMERGENCY NAVIGATION SET ===");
  //   LoggerService.log("Routes: $_navigationRoutes");
  //   LoggerService.log("Icons: ${_bottomNavIconPaths.length}");
  //   LoggerService.log("================================");
  // }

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
    if (_hasApiError || _userPermissionResponseModel?.permissions == null)
      return false;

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
    LoggerService.log("Is on permission denied screen: $isOnPermissionDeniedScreen");
    LoggerService.log("Has no permissions: $hasNoPermissions");
    LoggerService.log("Is loading: $isLoading");
    LoggerService.log("Navigation routes count: ${_navigationRoutes.length}");
    
    if (isOnPermissionDeniedScreen) {
      LoggerService.log("❌ Hiding bottom nav: On permission denied screen");
      return false;
    }
    
    if (hasNoPermissions) {
      LoggerService.log("❌ Hiding bottom nav: User has no permissions");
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
    if (_hasApiError) {
      return "Unable to verify permissions due to connection issues.";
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
    if (_hasApiError ||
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
    if (_hasApiError || _userPermissionResponseModel?.permissions == null)
      return [];

    return _userPermissionResponseModel!.permissions!
        .map((p) => p.permission?.code ?? '')
        .where((code) => code.isNotEmpty)
        .toList();
  }

  List<String> getAvailableModuleNames() {
    if (_hasApiError || _getUserModelResponse?.modules == null) return [];

    return _getUserModelResponse!.modules!
        .map((m) => m.name ?? '')
        .where((name) => name.isNotEmpty)
        .toList();
  }

  // App version checking code remains the same...
  AppVersionModelResponse? _appVersionModelResponse;
  AppVersionModelResponse? get appVersionModelResponse =>
      _appVersionModelResponse;
  final String _dismissedVersionKey = 'dissmiss version key';

  Future<void> fetchAppVersion(BuildContext context) async {
    try {
      _appVersionModelResponse = await _repo.getAppVersionCheck();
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
            versionData?.minSupportedVersion == null) return;

        final minSupported = versionData?.minSupportedVersion ?? '0.0.0';
        final latest = versionData?.latestVersion ?? '0.0.0';
        final storeUrl = versionData?.storeUrl ?? '';
        const currentVersion = EndPoint.currentAppVersion;

        final box = GetStorage();
        final dismissedVersion = box.read<String>(_dismissedVersionKey);

        if (_isVersionLess(currentVersion, minSupported)) {
          _showUpdateDialog(context, storeUrl, forceUpdate: true);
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
  final String? permissionAction;

  NavigationItem({
    required this.moduleName,
    required this.iconIndex,  
    required this.route,
    this.permissionCode,
    this.permissionAction,
  });
}
