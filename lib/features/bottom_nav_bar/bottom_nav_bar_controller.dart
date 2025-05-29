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
  
  // Updated navigation configuration with correct permission codes from API
  final List<NavigationItem> _navigationConfig = [
    NavigationItem(
      moduleName: 'Dashboard',
      iconIndex: 0,
      route: AppRouter.dashboardScreen,
      permissionCode: null, // No specific permission required for dashboard
    ),
    NavigationItem(
      moduleName: 'My HRMS',
      iconIndex: 1,  
      route: AppRouter.leave,
      permissionCode: 'AT', // Attendance permission code (matches API)
    ),
    NavigationItem(
      moduleName: 'My TASK',
      iconIndex: 2,
      route: AppRouter.taskScreen,
      permissionCode: null, // No task permission in API response, so making it null
    ),
    NavigationItem(
      moduleName: 'VISITOR',
      iconIndex: 3,
      route: AppRouter.visitorScreen,
      permissionCode: null, // No specific permission required
    ),
    NavigationItem(
      moduleName: 'Certificates',
      iconIndex: 4,
      route: AppRouter.certificateScreen,
      permissionCode: 'C', // Certificates permission code (matches API)
    ),
    NavigationItem(
      moduleName: 'Admission & Fees',
      iconIndex: 5,
      route: AppRouter.feesDetailsScreen,
      permissionCode: 'ADS', // Admission permission code (matches API)
    ),
      NavigationItem(
      moduleName: 'Admission & Fees',
      iconIndex: 6,
      route: AppRouter.libraryScreen,
      permissionCode: 'ADS', // Admission permission code (matches API)
    ),
  ];
  
  int get getBottomNavIndex => _bottomNavIndex;
  List<String> get getBottomNavIconPaths => _bottomNavIconPaths;
  GetUserModelResponse? get getUserModelResponse => _getUserModelResponse;
  UserPermissionResponseModel? get getUserPermissionModelResponse => _userPermissionResponseModel;

  @override
  void onInit() {
    super.onInit();
    // fetchBottomNavData();
  }
  
  void updateBottomNavIndex(int newIndex) {
    if (newIndex >= 0 && newIndex < _navigationRoutes.length) {
      _bottomNavIndex = newIndex;
      LocalStorageKeyStrings.appNavKey.currentContext?.go(_navigationRoutes[newIndex]);
      update([bottomBarWidgetKey]);
    }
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
      
      // Debug: Print API response for verification
      print("=== DEBUG: API Response ===");
      print("Modules: ${_getUserModelResponse?.modules?.map((m) => m.name).toList()}");
      print("Permissions: ${_userPermissionResponseModel?.permissions?.map((p) => '${p.permission?.name} (${p.permission?.code})').toList()}");
      
      _setupNavigation();
      _setLoading(false);
    } catch (e) {
      print("Error fetching navigation data: $e");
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
        print("Added navigation item: ${navItem.moduleName}");
      } else {
        print("Skipped navigation item: ${navItem.moduleName} - Permission: ${navItem.permissionCode}");
      }
    }
    
    print("Final navigation items: $_navigationRoutes");
  }
  
  bool _shouldShowNavigationItem(NavigationItem navItem) {
    // Check if module exists (make comparison case-insensitive and flexible)
    bool moduleExists = _moduleExists(navItem.moduleName);
    print("Module '${navItem.moduleName}' exists: $moduleExists");
    
    if (!moduleExists) return false;
    
    // If no permission required, show the item
    if (navItem.permissionCode == null) {
      print("No permission required for '${navItem.moduleName}', showing item");
      return true;
    }
    
    // Check if user has the required permission
    bool hasPermission = _hasPermission(navItem.permissionCode!);
    print("Permission '${navItem.permissionCode}' for '${navItem.moduleName}': $hasPermission");
    return hasPermission;
  }
  
  bool _moduleExists(String moduleName) {
    if (_getUserModelResponse?.modules == null) {
      print("No modules found in response");
      return false;
    }
    
    bool exists = _getUserModelResponse!.modules!.any((module) {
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
    
    print("Checking module existence: '$moduleName' -> $exists");
    print("Available modules: ${_getUserModelResponse!.modules!.map((m) => m.name).toList()}");
    
    return exists;
  }
  
  bool _hasPermission(String permissionCode) {
    if (_userPermissionResponseModel?.permissions == null) {
      print("No permissions found in response");
      return false;
    }
    
    bool hasPermission = _userPermissionResponseModel!.permissions!.any(
      (permission) => permission.permission?.code == permissionCode
    );
    
    print("Checking permission: '$permissionCode' -> $hasPermission");
    print("Available permissions: ${_userPermissionResponseModel!.permissions!.map((p) => p.permission?.code).toList()}");
    
    return hasPermission;
  }
  
  void _clearNavigationData() {
    _bottomNavIconPaths = [];
    _navigationRoutes = [];
  }
  
  void _setEmergencyNavigation() {
    _bottomNavIconPaths = [AppImages.bottomNavIconPaths[0]];
    _navigationRoutes = [AppRouter.dashboardScreen];
  }
  
  // Helper method to check specific permissions for UI elements
  bool hasSpecificPermission(String permissionCode) {
    return _hasPermission(permissionCode);
  }
  
  // Helper method to check specific actions for a permission
  bool hasPermissionAction(String permissionCode, String action) {
    if (_userPermissionResponseModel?.permissions == null) {
      return false;
    }
    
    var permission = _userPermissionResponseModel!.permissions!.firstWhereOrNull(
      (p) => p.permission?.code == permissionCode
    );
    
    if (permission == null) return false;
    
    // Case-insensitive action comparison
    return permission.actions?.any((a) => 
      a.toLowerCase().trim() == action.toLowerCase().trim()
    ) ?? false;
  }
  
  // Helper method to get all available permission codes (for debugging)
  List<String> getAvailablePermissionCodes() {
    return _userPermissionResponseModel?.permissions
      ?.map((p) => p.permission?.code ?? '')
      .where((code) => code.isNotEmpty)
      .toList() ?? [];
  }
  
  // Helper method to get all available module names (for debugging)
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