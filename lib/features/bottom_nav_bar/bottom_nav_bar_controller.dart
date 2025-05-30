import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/bottom_nav_bar/model/get_user_permission_response.dart';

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
      permissionCode: 'ADS',
    ),
  ];
  
  // Getters
  int get getBottomNavIndex => _bottomNavIndex;
  List<String> get getBottomNavIconPaths => _bottomNavIconPaths;
  GetUserModelResponse? get getUserModelResponse => _getUserModelResponse;
  UserPermissionResponseModel? get getUserPermissionModelResponse => _userPermissionResponseModel;
  List<int> get navigationHistory => List.unmodifiable(_navigationHistory);

  void updateBottomNavIndex(int newIndex) {
    if (newIndex >= 0 && newIndex < _navigationRoutes.length) {
      // Only add to history if it's different from the last entry
      if (_navigationHistory.isEmpty || _navigationHistory.last != newIndex) {
        _navigationHistory.add(newIndex);
        
        // Limit history size to prevent memory issues
        if (_navigationHistory.length > 10) {
          _navigationHistory.removeAt(0);
        }
      }
      
      _bottomNavIndex = newIndex;
      LocalStorageKeyStrings.appNavKey.currentContext?.go(_navigationRoutes[newIndex]);
      update([bottomBarWidgetKey]);
    }
  }  
  
  /// Handle back button press with sequential navigation
  /// Returns true if back navigation was handled, false if app should exit
  bool handleBackNavigation() {
    // Check if navigation routes are properly initialized
    if (_navigationRoutes.isEmpty) {
      return false; // Allow app exit since navigation is broken
    }
    
    // If we're at dashboard (index 0) and it's the only item in history, allow app exit
    if (_bottomNavIndex == 0 && _navigationHistory.length <= 1) {
      return false; // Allow app to exit
    }
    
    // If history has more than one item, go back to previous
    if (_navigationHistory.length > 1) {
      // Remove current index from history
      _navigationHistory.removeLast();
      
      // Get the previous index
      int previousIndex = _navigationHistory.last;
      
      // Validate the previous index
      if (previousIndex < 0 || previousIndex >= _navigationRoutes.length) {
        _navigationHistory.clear();
        _navigationHistory.add(0);
        previousIndex = 0;
      }
      
      // Update the bottom nav index
      _bottomNavIndex = previousIndex;
      
      // Navigate to the route
      try {
        String targetRoute = _navigationRoutes[previousIndex];
        LocalStorageKeyStrings.appNavKey.currentContext?.go(targetRoute);
        update([bottomBarWidgetKey]);
      } catch (e) {
        return false;
      }
      
      return true; // Back navigation handled
    }
    
    // If only one item in history, go to dashboard
    if (_navigationHistory.length == 1 && _bottomNavIndex != 0) {
      _bottomNavIndex = 0;
      _navigationHistory.clear();
      _navigationHistory.add(0);
      
      try {
        LocalStorageKeyStrings.appNavKey.currentContext?.go(_navigationRoutes[0]);
        update([bottomBarWidgetKey]);
      } catch (e) {
        return false;
      }
      
      return true;
    }
    
    // If we're already at dashboard with one item in history, allow exit
    return false;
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
  
  Future<void> fetchBottomNavData() async {
    try {
      _setLoading(true);
      
      // Fetch modules data
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      _getUserModelResponse = await _repo.getBottomModel(clienId: clientId);
      
      // Fetch permissions data
      String? roleId = GetStorage().read(LocalStorageKeyStrings.roleId.toString());
      _userPermissionResponseModel = await _repo.getBottomeUserPermission(roleId: roleId);
      
      _setupNavigation();
      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      _setEmergencyNavigation(); 
      ToastServices.error("Error", "Something went wrong. Please try again later.");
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
        _bottomNavIconPaths.add(AppImages.bottomNavIconPaths[navItem.iconIndex]);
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
      return moduleNameFromApi.toLowerCase().contains(configModuleName.toLowerCase()) ||
             configModuleName.toLowerCase().contains(moduleNameFromApi.toLowerCase());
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
      .toList() ?? [];
  }
  
  List<String> getAvailableModuleNames() {
    return _getUserModelResponse?.modules
      ?.map((m) => m.name ?? '')
      .where((name) => name.isNotEmpty)
      .toList() ?? [];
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