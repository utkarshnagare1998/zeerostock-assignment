import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';

import '../../utils/constants/app_images.dart';
import '../../utils/constants/local_storage_key_strings.dart';
import '../../utils/navigation/route_manager.dart';
import '../../utils/networks/toast_services/toast_services.dart';
import 'model/get_user_response_model.dart';
import 'repo/bottom_bar_repo.dart';

class BottomNavBarController extends GetxController {
  // Properties
  final String bottomBarWidgetKey = 'bottomBarWidgetKey';
  final BottomBarRepo _repo = BottomBarRepo();
  
  int _bottomNavIndex = 0;
  List<String> _bottomNavIconPaths = [];
  List<String> _navigationRoutes = [];
  GetUserModelResponse? _getUserModelResponse;
  bool isLoading = false;
  
  // Getters
  int get getBottomNavIndex => _bottomNavIndex;
  List<String> get getBottomNavIconPaths => _bottomNavIconPaths;
  GetUserModelResponse? get getUserModelResponse => _getUserModelResponse;
  
  @override
  void onInit() {
    super.onInit();
    fetchBottomNavData();
  }
  
  // Public methods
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
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      _getUserModelResponse = await _repo.getBottomModel(clienId: clientId);
      _setupNavigation();
      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      _setEmergencyNavigation(); // Show only one navigation when there's an error
      ToastServices.error("Error", "Something went wrong. Please try again later.");
    }
  }
  
  // Private methods
  void _setLoading(bool value) {
    isLoading = value;
    update([bottomBarWidgetKey]);
  }
  
  void _setupNavigation() {
    _clearNavigationData();
    
    if (_getUserModelResponse?.modules == null || _getUserModelResponse!.modules!.isEmpty) {
      _setEmergencyNavigation(); // Show only one navigation item when response is null
      return;
    }
    
    _addModuleNavigation('Dashboard', 0, AppRouter.dashboardScreen);
    _addModuleNavigation('My HRMS', 1, AppRouter.leave);
    _addModuleNavigation('My TASK', 2, AppRouter.taskScreen);
    _addModuleNavigation('VISITOR', 3, AppRouter.visitorScreen);
    _addModuleNavigation('Certificates', 4, AppRouter.certificateScreen);
    _addModuleNavigation('Admission & Fees', 5, AppRouter.feesDetailsScreen);
    
    if (_bottomNavIconPaths.isEmpty) {
      _setEmergencyNavigation(); // Fallback if no modules matched
    }
  }
  
  void _addModuleNavigation(String moduleName, int iconIndex, String route) {
    if (_moduleExists(moduleName)) {
      _bottomNavIconPaths.add(AppImages.bottomNavIconPaths[iconIndex]);
      _navigationRoutes.add(route);
    }
  }
  
  bool _moduleExists(String moduleName) {
    return _getUserModelResponse?.modules?.any(
      (module) => module.name?.toLowerCase() == moduleName.toLowerCase()
    ) ?? false;
  }
  
  void _clearNavigationData() {
    _bottomNavIconPaths = [];
    _navigationRoutes = [];
  }
  
  // Show only Dashboard when there's no data
  void _setEmergencyNavigation() {
    _bottomNavIconPaths = [AppImages.bottomNavIconPaths[0]]; // Only Dashboard icon
    _navigationRoutes = [AppRouter.dashboardScreen]; // Only Dashboard route
  }
}