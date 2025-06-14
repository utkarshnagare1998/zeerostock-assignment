// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';

import 'bottom_nav_bar_controller.dart';

/// Mixin to handle consistent back navigation across all screens
mixin BackNavigationHandler {
  /// Handle back button press with sequential navigation
  Future<bool> handleBackPress(BuildContext context) async {
    try {
      if (!Get.isRegistered<BottomNavBarController>()) {
        return await _showExitConfirmationDialog(context);
      }

      final BottomNavBarController bottomNavBarController =
          Get.find<BottomNavBarController>();

      if (bottomNavBarController.getBottomNavIconPaths.isEmpty) {
        await bottomNavBarController.fetchBottomNavData();
      }

      bool shouldStayInApp = bottomNavBarController.handleBackNavigation();

      if (!shouldStayInApp) {
        return await _showExitConfirmationDialog(context);
      }

      return false; // Don't exit, navigation was handled
    } catch (e) {
      return await _showExitConfirmationDialog(context);
    }
  }

  /// Show exit confirmation dialog with gradient background
  Future<bool> _showExitConfirmationDialog(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: Colors.transparent,
              contentPadding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              content: Container(
                decoration: BoxDecoration(
                  color: AppColors.bottomBarBackColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Exit App',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Are you sure you want to exit the app?',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Cancel Button
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  backgroundColor:
                                      Colors.white.withOpacity(0.2),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    side: const BorderSide(
                                      color: Colors.white,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                                child: const Text(
                                  'Cancel',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                onPressed: () => Navigator.of(context).pop(false),
                              ),
                            ),
                          ),
                          // Exit Button
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.only(left: 8),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.shade600,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  elevation: 3,
                                ),
                                child: const Text(
                                  'Exit',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.of(context).pop(true);
                                  SystemNavigator.pop();
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ) ??
        false;
  }
}

/// Base screen widget that handles back navigation with PopScope
abstract class BaseScreen extends StatelessWidget with BackNavigationHandler {
  const BaseScreen({super.key});

  /// Override this method to provide the screen content
  Widget buildScreenContent(BuildContext context);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        if (didPop) return;

        bool shouldExit = await handleBackPress(context);
        if (shouldExit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: buildScreenContent(context),
    );
  }
}

/// Extension with PopScope support for easy back navigation
extension BackNavigationExtension on StatelessWidget {
  Widget withBackNavigation() {
    return Builder(
      builder: (context) => PopScope(
        canPop: false,
        onPopInvoked: (bool didPop) async {
          if (didPop) return;

          try {
            if (!Get.isRegistered<BottomNavBarController>()) {
              Navigator.of(context).pop();
              return;
            }

            final BottomNavBarController bottomNavBarController =
                Get.find<BottomNavBarController>();

            bool shouldStayInApp =
                bottomNavBarController.handleBackNavigation();

            if (!shouldStayInApp) {
              bool shouldExit = await showDialog<bool>(
                    context: context,
                    barrierDismissible: false,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        backgroundColor: Colors.transparent,
                        contentPadding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        content: Container(
                          decoration: BoxDecoration(
                            color: AppColors.bottomBarBackColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'Exit App',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Are you sure you want to exit the app?',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 20),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        margin: const EdgeInsets.only(right: 8),
                                        child: TextButton(
                                          style: TextButton.styleFrom(
                                            backgroundColor:
                                                Colors.white.withOpacity(0.2),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 16, vertical: 12),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              side: const BorderSide(
                                                color: Colors.white,
                                                width: 1.5,
                                              ),
                                            ),
                                          ),
                                          child: const Text(
                                            'Cancel',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          onPressed: () =>
                                              Navigator.of(context).pop(false),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        margin: const EdgeInsets.only(left: 8),
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                Colors.red.shade600,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 16, vertical: 12),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            elevation: 3,
                                          ),
                                          child: const Text(
                                            'Exit',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          onPressed: () {
                                            Navigator.of(context).pop(true);
                                            SystemNavigator.pop();
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ) ??
                  false;

              if (shouldExit && context.mounted) {
                Navigator.of(context).pop();
              }
            }
          } catch (e) {
            Navigator.of(context).pop();
          }
        },
        child: this,
      ),
    );
  }
}