import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/bottom_nav_bar/model/app_version_model_response.dart';
import 'package:office_book_app/features/bottom_nav_bar/model/get_user_permission_response.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/mic/office_book_webluncher.dart';
import 'package:office_book_app/utils/networks/end_point.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../utils/constants/app_colors.dart';
import '../../utils/constants/app_images.dart';
import '../../utils/constants/local_storage_key_strings.dart';
import '../../utils/navigation/route_manager.dart';
import '../../utils/networks/toast_services/toast_services.dart';
import 'model/get_user_model_repsponse.dart';
import 'repo/bottom_bar_repo.dart';

class BottomNavBarController extends GetxController {
  final String bottomBarWidgetKey = 'bottomBarWidgetKey';
  final BottomBarRepo _repo = BottomBarRepo();

  int _bottomNavIndex = 0;
  List<String> _bottomNavIconPaths = [];
  List<String> _navigationRoutes = [];
  GetUserModelResponse? _getUserModelResponse;
  UserPermissionResponseModel? _userPermissionResponseModel;
  bool isLoading = false;
  
  // Track navigation history for sequential back navigation
  List<int> _navigationHistory = [0]; // Start with dashboard (index 0)
  
  // Navigation configuration with permission codes from API

  // Updated navigation configuration with correct permission codes from API
  final List<NavigationItem> _navigationConfig = [
    NavigationItem(
      moduleName: 'Dashboard',
      iconIndex: 0,
      route: AppRouter.dashboardScreen,
      permissionCode: null,
    ),
    NavigationItem(
      moduleName: 'My HRMS',
      iconIndex: 1,
      route: AppRouter.leave,
      permissionCode: 'AT',
    ),
    NavigationItem(
      moduleName: 'My TASK',
      iconIndex: 2,
      route: AppRouter.taskScreen,
      permissionCode: null,
    ),
    NavigationItem(
      moduleName: 'VISITOR',
      iconIndex: 3,
      route: AppRouter.visitorScreen,
      permissionCode: null,
    ),
    NavigationItem(
      moduleName: 'Certificates',
      iconIndex: 4,
      route: AppRouter.certificateScreen,
      permissionCode: 'C',
    ),
    NavigationItem(
      moduleName: 'Admission & Fees',
      iconIndex: 5,
      route: AppRouter.feesDetailsScreen,
      permissionCode: 'ADS',
    ),
    NavigationItem(
      moduleName: 'Library',
      iconIndex: 6,
      route: AppRouter.libraryScreen,
      permissionCode: 'BK',
    ),
    // NavigationItem(
    //   moduleName: 'Hostel',
    //   iconIndex: 6,
    //   route: AppRouter.gatePassScreen,
    //   permissionCode: 'BK',
    // ),
  ];
  
  // Getters
  int get getBottomNavIndex => _bottomNavIndex;
  List<String> get getBottomNavIconPaths => _bottomNavIconPaths;
  GetUserModelResponse? get getUserModelResponse => _getUserModelResponse;
  UserPermissionResponseModel? get getUserPermissionModelResponse => _userPermissionResponseModel;
  List<int> get navigationHistory => List.unmodifiable(_navigationHistory);

void updateBottomNavIndex(int newIndex) {
  if (newIndex >= 0 && newIndex < _navigationRoutes.length) {
    // Remove index if it already exists to ensure uniqueness
    _navigationHistory.remove(newIndex);
    _navigationHistory.add(newIndex); // Push new index to top

    // Limit history size (optional)
    if (_navigationHistory.length > 20) {
      _navigationHistory.removeAt(0);
    }

    _bottomNavIndex = newIndex;
    LocalStorageKeyStrings.appNavKey.currentContext?.go(_navigationRoutes[newIndex]);
    update([bottomBarWidgetKey]);
  }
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

  Future<void> fetchBottomNavData() async {
    try {
      _setLoading(true);

      // Fetch modules data
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      _getUserModelResponse = await _repo.getBottomModel(clienId: clientId);

      // Fetch permissions data
      String? roleId = GetStorage().read(LocalStorageKeyStrings.roleId.toString());
      _userPermissionResponseModel = await _repo.getBottomeUserPermission(roleId: roleId);
      
      _setupNavigation();
      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      _setEmergencyNavigation();
      ToastServices.error(
          "Error", "Something went wrong. Please try again later.");
    }
  }

  void _setLoading(bool value) {
    isLoading = value;
    update([bottomBarWidgetKey]);
  }

  void _setupNavigation() {
    _clearNavigationData();

    // Always show dashboard as first item
    _bottomNavIconPaths.add(AppImages.bottomNavIconPaths[0]);
    _navigationRoutes.add(AppRouter.dashboardScreen);

    // Setup other navigation items based on modules and permissions
    for (int i = 1; i < _navigationConfig.length; i++) {
      NavigationItem navItem = _navigationConfig[i];
      if (_shouldShowNavigationItem(navItem)) {
        _bottomNavIconPaths
            .add(AppImages.bottomNavIconPaths[navItem.iconIndex]);
        _navigationRoutes.add(navItem.route);
      }
    }
  }

  bool _shouldShowNavigationItem(NavigationItem navItem) {
    // Check if module exists
    bool moduleExists = _moduleExists(navItem.moduleName);
    if (!moduleExists) return false;

    // If no permission required, show the item
    if (navItem.permissionCode == null) return true;
    
    // Check if user has the required permission
    return _hasPermission(navItem.permissionCode!);
  }

  bool _moduleExists(String moduleName) {
    if (_getUserModelResponse?.modules == null) return false;
    
    return _getUserModelResponse!.modules!.any((module) {
      String moduleNameFromApi = module.name?.trim() ?? '';
      String configModuleName = moduleName.trim();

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
    if (_userPermissionResponseModel?.permissions == null) return false;
    
    return _userPermissionResponseModel!.permissions!.any(
      (permission) => permission.permission?.code == permissionCode
    );
  }

  void _clearNavigationData() {
    _bottomNavIconPaths = [];
    _navigationRoutes = [];
  }

  void _setEmergencyNavigation() {
    _bottomNavIconPaths = [AppImages.bottomNavIconPaths[0]];
    _navigationRoutes = [AppRouter.dashboardScreen];
  }
  
  // Helper methods for UI elements
  bool hasSpecificPermission(String permissionCode) {
    return _hasPermission(permissionCode);
  }
  
  bool hasPermissionAction(String permissionCode, String action) {
    if (_userPermissionResponseModel?.permissions == null) return false;
    
    var permission = _userPermissionResponseModel!.permissions!.firstWhereOrNull(
      (p) => p.permission?.code == permissionCode
    );
    
    if (permission == null) return false;
    
    return permission.actions?.any((a) => 
      a.toLowerCase().trim() == action.toLowerCase().trim()
    ) ?? false;
  }
  
  List<String> getAvailablePermissionCodes() {
    return _userPermissionResponseModel?.permissions
            ?.map((p) => p.permission?.code ?? '')
            .where((code) => code.isNotEmpty)
            .toList() ??
        [];
  }
  
  List<String> getAvailableModuleNames() {
    return _getUserModelResponse?.modules
            ?.map((m) => m.name ?? '')
            .where((name) => name.isNotEmpty)
            .toList() ??
        [];
  }

  AppVersionModelResponse? _appVersionModelResponse;
  AppVersionModelResponse? get appVersionModelResponse =>
      _appVersionModelResponse;
  String _dismissedVersionKey = 'dissmiss version key';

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
      // final storeUrl = Platform.isAndroid
      //     ? versionData?.storeUrl ?? ''
      //     : versionData?.iosStoreUrl ?? '';
        final currentVersion = EndPoint.currentAppVersion;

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
      debugPrint('Version check error: $e');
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

  // void _showUpdateDialog(BuildContext context, String url,
  //     {bool forceUpdate = false, String? version}) {
  //   showDialog(
  //     context: context,
  //     barrierDismissible: !forceUpdate,
  //     builder: (context) => AlertDialog(
  //       title: Text("Update Available"),
  //       content: Text(forceUpdate
  //           ? "A new version is required to continue."
  //           : "A new version is available. Would you like to update?"),
  //       actions: [
  //         if (!forceUpdate)
  //           TextButton(
  //             onPressed: () {
  //               if (version != null) {
  //                 final box = GetStorage();
  //                 box.write(_dismissedVersionKey, version);
  //               }
  //               Navigator.pop(context);
  //             },
  //             child: Text("Later"),
  //           ),
  //         TextButton(
  //           onPressed: () {
  //             launchWebUrl(url);
  //             if (!forceUpdate) Navigator.pop(context);
  //           },
  //           child: Text("Update"),
  //         ),
  //       ],
  //     ),
  //   );
  // }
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
          Icon(Icons.warning_amber_rounded, color: AppColors.redColorDark),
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
        style: AppTextStyle.mediumNormalText.copyWith(fontSize: 16, color: Colors.white70),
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
            child: Text("Later",style: AppTextStyle.mediumNormalText.copyWith(fontSize: 16, color: AppColors.parentBgColor,fontWeight: FontWeight.bold),),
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
          child: Text("Update",style: AppTextStyle.mediumNormalText.copyWith(fontSize: 16, color: Colors.white70,fontWeight: FontWeight.bold),),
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

  NavigationItem({
    required this.moduleName,
    required this.iconIndex,
    required this.route,
    this.permissionCode,
  });
}
