import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_nav_bar_controller.dart';

import '../constants/app_colors.dart';
import '../constants/local_storage_key_strings.dart';
import '../navigation/route_manager.dart';
import '../themes/app_text_style.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final BottomNavBarController controller =
        Get.find<BottomNavBarController>();
    String? role = GetStorage().read(LocalStorageKeyStrings.roleName);

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.7,
      shape: const RoundedRectangleBorder(),
      child: Container(
        color: AppColors.backgroundColor,
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drawer header
            _buildDrawerHeader(context),

            const Divider(color: AppColors.white, thickness: 1),

            // Conditional menu items based on module permissions
            GetBuilder<BottomNavBarController>(
              id: controller.bottomBarWidgetKey,
              builder: (logic) {
                if (logic.isLoading) {
                  return const Center(
                      child: CircularProgressIndicator(color: Colors.white));
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if ((role == "Admin" || role == "Super Admin") &&
                        _hasModule(logic, 'My HRMS'))
                      _drawerItem(
                        title: "Scanner",
                        onTap: () {
                          _navigateAndPop(context, AppRouter.scannerScreen);
                        },
                      ),
                    // Profile - always show
                    _drawerItem(
                      title: "Profile",
                      onTap: () {
                        _navigateAndPop(context, AppRouter.profileScreen);
                      },
                    ),

                    // Leave Application - only show if MY HRMS module exists
                    if (_hasModule(logic, 'My HRMS'))
                      _drawerItem(
                        title: "Leave Application",
                        onTap: () {
                          _navigateAndPop(context, AppRouter.leaveRequest);
                        },
                      ),

                    // Regularization - only show if MY HRMS module exists
                    if (_hasModule(logic, 'My HRMS'))
                      _drawerItem(
                        title: "Regularization",
                        onTap: () {
                          _navigateAndPop(
                              context, AppRouter.regularizationRequestScreen);
                        },
                      ),

                    // Visitor - only show if VISITOR module exists
                    if (_hasModule(logic, 'VISITOR'))
                      _drawerItem(
                        title: "Visitor",
                        onTap: () {
                          _navigateAndPop(context, AppRouter.visitorAddScreen);
                        },
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Menu",
          style: AppTextStyle.largeHeader.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () {
            context.pop();
          },
        ),
      ],
    );
  }

  // Helper method to check if a module exists
  bool _hasModule(BottomNavBarController controller, String moduleName) {
    return controller.getUserModelResponse?.modules?.any((module) =>
            module.name?.toLowerCase() == moduleName.toLowerCase()) ??
        false;
  }

  // Helper method to navigate and pop the drawer
  void _navigateAndPop(BuildContext context, String route) {
    LocalStorageKeyStrings.appNavKey.currentContext?.push(route);
    context.pop();
  }

  // Helper Widget for Drawer Items
  Widget _drawerItem(
      {required String title, required VoidCallback onTap, Color? textColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: InkWell(
        onTap: onTap,
        child: Text(
          title,
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 18,
            color: textColor ?? Colors.white,
          ),
        ),
      ),
    );
  }
}
