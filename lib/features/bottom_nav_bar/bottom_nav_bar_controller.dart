import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../utils/constants/app_images.dart';
import '../../utils/constants/local_storage_key_strings.dart';
import '../../utils/navigation/route_manager.dart';

class BottomNavBarController extends GetxController {
  int _bottomNavIndex = 0;

  ///Getters Below
  int get getBottomNavIndex => _bottomNavIndex;
  List<String> get getBottomNavIconPaths => AppImages.bottomNavIconPaths;

  ///This will set the index
  void updateBottomNavIndex(int newIndex) {
    _bottomNavIndex = newIndex;
    navigateToNewRoute(newIndex);
  }

  void navigateToNewRoute(int index) {
    switch (index) {
      case 0:
        LocalStorageKeyStrings.appNavKey.currentContext
            ?.go(AppRouter.dashboardScreen);
      case 1:
        LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRouter.leave);
      // case 3:
      // LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRouter.feesDetailsScreen);
      case 2:
        LocalStorageKeyStrings.appNavKey.currentContext
            ?.go(AppRouter.taskScreen);
      case 3:
        LocalStorageKeyStrings.appNavKey.currentContext
            ?.go(AppRouter.visitorScreen);
      case 4:
        LocalStorageKeyStrings.appNavKey.currentContext
            ?.go(AppRouter.certificateScreen);
      case 5:
        LocalStorageKeyStrings.appNavKey.currentContext
            ?.go(AppRouter.feesDetailsScreen);

      default:
        LocalStorageKeyStrings.appNavKey.currentContext
            ?.go(AppRouter.dashboardScreen);
    }
  }
}
