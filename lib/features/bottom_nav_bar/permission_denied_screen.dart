// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_navigation_handler.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../utils/constants/app_colors.dart';
import '../../utils/constants/app_images.dart';
import '../../utils/logger_service.dart';
import '../../utils/navigation/app_routes.dart';
import '../../utils/themes/app_text_style.dart';
import '../../utils/widgets/backgourn_image_widget.dart';
import '../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../utils/widgets/custom_drawer_widget.dart';
import '../../utils/widgets/footer_widget.dart';
import 'bottom_nav_bar_controller.dart';

class NoPermissionScreen extends StatelessWidget with BackNavigationHandler {
  final String? title;
  final String? message;
  final String? featureName;
  final IconData? icon;
  final bool showContactAdmin;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final VoidCallback? onContactAdmin;

  const NoPermissionScreen({
    super.key,
    this.title,
    this.message,
    this.featureName,
    this.icon,
    this.showContactAdmin = true,
    this.showBackButton = true,
    this.onBackPressed,
    this.onContactAdmin,
  });

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    
    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        if (didPop) return;
        
        if (onBackPressed != null) {
          onBackPressed!();
          return;
        }
        
        bool shouldExit = await handleBackPress(context);
        if (shouldExit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: AppColors.backgroundColor,
        drawer: const CustomDrawer(),
        body: _buildSafeContent(context, scaffoldKey),
      ),
    );
  }

  Widget _buildSafeContent(BuildContext context, GlobalKey<ScaffoldState> scaffoldKey) {
    return GetBuilder<BottomNavBarController>(
      init: BottomNavBarController(), // Initialize if not found
      builder: (controller) {
        // Null safety check
        if (controller == null) {
          return _buildFallbackUI(context, scaffoldKey);
        }

        try {
          return _buildMainContent(context, scaffoldKey, controller);
        } catch (e) {
          LoggerService.log("Error building main content: $e");
          return _buildFallbackUI(context, scaffoldKey);
        }
      },
    );
  }

  Widget _buildMainContent(BuildContext context, GlobalKey<ScaffoldState> scaffoldKey, BottomNavBarController controller) {
    // Default values with null safety
    final displayTitle = title ?? 'Access Denied';
    final displayMessage = message ?? _getDefaultMessage(controller);
    final displayIcon = icon ?? _getAppropriateIcon(controller);

    return Stack(
      children: [
        Column(
          children: [
            const BackgroundImageWidget(
              mobileHeightFactor: 0.25,
              webHeight: 0.2,
              imagePath: AppImages.dashboardScreenBgImage,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Permission denied illustration
                              _buildPermissionDeniedIllustration(displayIcon, controller),
                              40.height,
                              
                              // Title
                              Text(
                                displayTitle,
                                style: AppTextStyle.mediumHeader.copyWith(
                                  fontSize: 28,
                                  color: AppColors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              20.height,
                              
                              // Message
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: AppColors.bottomBarBackColor.withOpacity(0.7),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.parentBgColor.withOpacity(0.3),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      displayMessage,
                                      style: AppTextStyle.mediumNormalText.copyWith(
                                        fontSize: 16,
                                        color: AppColors.white.withOpacity(0.9),
                                        height: 1.5,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    20.height,
                                    
                                    // Permission info
                                    _buildPermissionInfo(controller),
                                  ],
                                ),
                              ),
                              40.height,
                              
                              // Action buttons
                              _buildActionButtons(context, controller),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 20.0, bottom: 20),
              child: FooterWidget(getStart: false, showBottomNavBar: false),
            ),
          ],
        ),
        // Safe User Header Widget
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: _buildSafeUserHeader(scaffoldKey),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFallbackUI(BuildContext context, GlobalKey<ScaffoldState> scaffoldKey) {
    return Stack(
      children: [
        Column(
          children: [
            const BackgroundImageWidget(
              mobileHeightFactor: 0.25,
              webHeight: 0.2,
              imagePath: AppImages.dashboardScreenBgImage,
            ),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 80,
                      color: AppColors.redColorDark,
                    ),
                    20.height,
                    Text(
                      "Something went wrong",
                      style: AppTextStyle.mediumHeader.copyWith(
                        fontSize: 24,
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    20.height,
                    Text(
                      "Please restart the app or contact support",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 16,
                        color: AppColors.white.withOpacity(0.8),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    40.height,
                    PrimaryElevatedButton(
                      label: "Return to Dashboard",
                      onPressed: () {
                        try {
                          Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.defaultLocation, (route) => false);
                        } catch (e) {
                          LoggerService.log("Error navigating: $e");
                        }
                      },
                      buttonColor: AppColors.parentBgColor,
                      borderRadius: 12,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        // Fallback header
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: _buildSafeUserHeader(scaffoldKey),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSafeUserHeader(GlobalKey<ScaffoldState> scaffoldKey) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Menu button
          InkWell(
            onTap: () {
              try {
                scaffoldKey.currentState?.openDrawer();
              } catch (e) {
                LoggerService.log("Error opening drawer: $e");
                // Try alternative method
                try {
                  Scaffold.of(scaffoldKey.currentContext!).openDrawer();
                } catch (e2) {
                  LoggerService.log("Alternative drawer method failed: $e2");
                }
              }
            },
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.menu,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          
          const Spacer(),
          
          // Title
          Text(
            title ?? "Access Control",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          
          const Spacer(),
          
          // Back button if needed
          if (showBackButton)
            InkWell(
              onTap: () {
                if (onBackPressed != null) {
                  onBackPressed!();
                } else {
                  try {
                    Navigator.of(scaffoldKey.currentContext!).pop();
                  } catch (e) {
                    LoggerService.log("Error navigating back: $e");
                  }
                }
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _getDefaultMessage(BottomNavBarController? controller) {
    if (controller?.hasApiError == true) {
      return 'Unable to connect to the server. Please check your internet connection and try again.';
    }
    
    return 'You don\'t have permission to access ${featureName ?? 'this feature'}. Please contact your administrator to request access.';
  }

  IconData _getAppropriateIcon(BottomNavBarController? controller) {
    if (controller?.hasApiError == true) {
      return Icons.wifi_off_outlined;
    }
    return Icons.lock_outline;
  }

  Widget _buildPermissionDeniedIllustration(IconData iconData, BottomNavBarController? controller) {
    Color primaryColor = (controller?.hasApiError == true)
        ? AppColors.textGreyColor 
        : AppColors.redColorDark;
    
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: primaryColor.withOpacity(0.1),
        border: Border.all(
          color: primaryColor.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            iconData,
            size: 60,
            color: primaryColor,
          ),
          if (controller?.hasApiError != true)
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primaryColor,
                ),
                child: const Icon(
                  Icons.close,
                  color: AppColors.white,
                  size: 20,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPermissionInfo(BottomNavBarController? controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.parentBgColor.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                (controller?.hasApiError == true) ? Icons.info_outline : Icons.info_outline,
                color: AppColors.parentBgColor,
                size: 20,
              ),
              10.width,
              Expanded(
                child: Text(
                  (controller?.hasApiError == true) ? 'Connection Issue:' : 'What you can do:',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 14,
                    color: AppColors.parentBgColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          12.height,
          
          // Permission suggestions
          if (controller?.hasApiError == true) ...[
            _buildPermissionSuggestion(
              Icons.refresh_outlined,
              'Check your internet connection',
            ),
            _buildPermissionSuggestion(
              Icons.signal_wifi_4_bar_outlined,
              'Try connecting to a different network',
            ),
            _buildPermissionSuggestion(
              Icons.refresh,
              'Pull down to refresh the screen',
            ),
          ] else ...[
            _buildPermissionSuggestion(
              Icons.person_outline,
              'Contact your administrator to request access',
            ),
            _buildPermissionSuggestion(
              Icons.arrow_back_outlined,
              'Go back to the previous screen',
            ),
            _buildPermissionSuggestion(
              Icons.home_outlined,
              'Return to the dashboard',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPermissionSuggestion(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.white.withOpacity(0.7),
            size: 16,
          ),
          10.width,
          Expanded(
            child: Text(
              text,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 13,
                color: AppColors.white.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, BottomNavBarController? controller) {
    return Column(
      children: [
        // Primary action buttons
        Row(
          children: [
            if (showBackButton)
              Expanded(
                child: PrimaryElevatedButton(
                  label: (controller?.hasApiError == true) ? "Retry" : "Go Back",
                  onPressed: () {
                        LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRoutes.dashboardScreen);
                        controller?.fetchBottomNavData();

                    // if (controller?.hasApiError == true) {
                    //   // Retry loading data
                    //   try {
                    //     LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRoutes.dashboardScreen);
                    //     controller?.fetchBottomNavData();
                    //   } catch (e) {
                    //     LoggerService.log("Error retrying: $e");
                    //   }
                    // } else if (onBackPressed != null) {
                    //   onBackPressed!();
                    // } else {
                    //   try {
                    //     bool handled = controller?.handleBackNavigation() ?? false;
                    //     if (!handled && context.mounted) {
                    //       Navigator.of(context).pop();
                    //     }
                    //   } catch (e) {
                    //     LoggerService.log("Error handling back navigation: $e");
                    //     Navigator.of(context).pop();
                    //   }
                    // }
                  },
                  buttonColor: (controller?.hasApiError == true)
                      ? AppColors.parentBgColor 
                      : AppColors.textGreyColor,
                  borderRadius: 12,
                ),
              ),
            if (showBackButton && showContactAdmin) 15.width,
            if (showContactAdmin && controller?.hasApiError != true)
              Expanded(
                child: PrimaryElevatedButton(
                  label: "Contact Admin",
                  onPressed: () {
                    if (onContactAdmin != null) {
                      onContactAdmin!();
                    } else {
                      _showContactAdminDialog(context, controller);
                    }
                  },
                  buttonColor: AppColors.parentBgColor,
                  borderRadius: 12,
                ),
              ),
          ],
        ),
        20.height,
        
        // Secondary action
        PrimaryElevatedButton(
          label: "Return to Dashboard",
          onPressed: () {
          LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRoutes.dashboardScreen);
           controller?.fetchBottomNavData();
            // try {
            //   controller?.resetNavigationHistory();
            //   controller?.updateBottomNavIndex(0);
            // } catch (e) {
            //   LoggerService.log("Error returning to dashboard: $e");
            //   // Fallback navigation
            //   try {
            //     Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
            //   } catch (e2) {
            //     LoggerService.log("Fallback navigation failed: $e2");
            //   }
            // }
          },
          buttonColor: AppColors.backgroundColor,
          borderRadius: 12,
          showIcon: true,
          iconPath: AppImages.coreArrowRight,
        ),
      ],
    );
  }

  void _showContactAdminDialog(BuildContext context, BottomNavBarController? controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bottomBarBackColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.support_agent, color: AppColors.parentBgColor),
            10.width,
            Text(
              'Contact Administrator',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'To request access to this feature, please contact your system administrator with the following information:',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                color: AppColors.white.withOpacity(0.9),
              ),
            ),
            15.height,
            _buildContactInfo('Feature:', featureName ?? 'Unknown Feature'),
            _buildContactInfo('User:', GetStorage().read(LocalStorageKeyStrings.userName)),
            _buildContactInfo('Issue:', 'Permission Request'),
            _buildContactInfo('Status:', controller?.getPermissionStatusMessage() ?? 'Unable to determine status'),
            15.height,
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.parentBgColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Your administrator can grant you access through the user management system.',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 12,
                  color: AppColors.parentBgColor,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.parentBgColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60,
            child: Text(
              label,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 13,
                color: AppColors.white.withOpacity(0.7),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 13,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}