import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.7,
      shape: const RoundedRectangleBorder(),
      child: Container(
        color: AppColors.backgroundColor,
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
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
            ),
            const Divider(color: AppColors.white, thickness: 1),
            // Menu Items
            _drawerItem(
                title: "Scanner",
                onTap: () {
                  LocalStorageKeyStrings.appNavKey.currentContext
                      ?.push(AppRouter.scannerScreen);
                }),
            _drawerItem(
                title: "Profile",
                onTap: () {
                  LocalStorageKeyStrings.appNavKey.currentContext
                      ?.push(AppRouter.profileScreen);
                }),
            _drawerItem(
                title: "Leave Application",
                onTap: () {
                  LocalStorageKeyStrings.appNavKey.currentContext
                      ?.push(AppRouter.leaveRequest);
                }),
            _drawerItem(
                title: "Regularization",
                onTap: () {
                  LocalStorageKeyStrings.appNavKey.currentContext
                      ?.push(AppRouter.regularizationRequestScreen);
                }),
                 _drawerItem(
                title: "Fees Details",
                onTap: () {
                  LocalStorageKeyStrings.appNavKey.currentContext
                      ?.push(AppRouter.feesDetailsScreen);
                }),
            _drawerItem(
                title: "Visitor",
                onTap: () {
                  LocalStorageKeyStrings.appNavKey.currentContext
                      ?.push(AppRouter.visitorAddScreen);
                }),
                _drawerItem(
                title: "Task Create",
                onTap: () {
                  LocalStorageKeyStrings.appNavKey.currentContext
                      ?.push(AppRouter.taskCreateScreen);
                }),

          ],
        ),
      ),
    );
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
