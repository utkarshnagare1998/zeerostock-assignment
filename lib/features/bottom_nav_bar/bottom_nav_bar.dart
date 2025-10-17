import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../utils/constants/app_colors.dart';
import '../configuration/controller/configuration_controller.dart';
import 'bottom_nav_bar_controller.dart';

class BottomNavBar extends StatelessWidget {
  final bool isLast;

  const BottomNavBar({
    super.key,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    // Initialize controller
    if (!Get.isRegistered<BottomNavBarController>()) {
      Get.put<BottomNavBarController>(BottomNavBarController(),
          permanent: true);
    ConfigurationController().refreshData();
    }
    final controller = Get.find<BottomNavBarController>();
    controller.fetchAppVersion(context);
    
    return GetBuilder<BottomNavBarController>(
      id: controller.bottomBarWidgetKey,
      builder: (logic) {
        if (logic.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.parentBgColor,
            ),
          );
        }

        if (!logic.shouldShowBottomNavigation) {
          return const SizedBox();
        }

        if (logic.getBottomNavIconPaths.isEmpty) {
          return const SizedBox();
        }

        return _buildNavBar(logic);
      },
    );
  }

  Widget _buildNavBar(BottomNavBarController logic) {
    // Create a scroll controller
    final ScrollController scrollController = ScrollController();

    // If isLast is true, scroll to the end after the widget is built
    if (isLast) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scrollController.hasClients) {
          scrollController.animateTo(
            scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      });
    }

    return SafeArea(
      bottom: true,
      top: false,
      right: false,
      left: false,
      child: Align(
        alignment: Alignment.centerLeft,
        child: SingleChildScrollView(
          controller: scrollController,
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: List.generate(
              logic.getBottomNavIconPaths.length,
              (i) => _buildNavItem(logic, i),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BottomNavBarController logic, int index) {
    bool isSelected = index == logic.getBottomNavIndex;

    return Padding(
      padding: const EdgeInsets.only(right: 10.0),
      child: InkWell(
        onTap: () => logic.updateBottomNavIndex(index),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.parentBgColor
                : AppColors.bottomBarBackColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: SvgPicture.asset(
              logic.getBottomNavIconPaths[index],
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(
                isSelected ? Colors.white : Colors.grey,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Helper widget for permission-based visibility
class PermissionBasedWidget extends StatelessWidget {
  final String permissionCode;
  final Widget child;
  final Widget? fallbackWidget;
  final List<String>? requiredActions;

  const PermissionBasedWidget({
    super.key,
    required this.permissionCode,
    required this.child,
    this.fallbackWidget,
    this.requiredActions,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BottomNavBarController>();

    // Check if user has the required permission
    bool hasPermission = controller.hasSpecificPermission(permissionCode);

    // If specific actions are required, check for those
    if (hasPermission &&
        requiredActions != null &&
        requiredActions!.isNotEmpty) {
      hasPermission = requiredActions!.every(
          (action) => controller.hasPermissionAction(permissionCode, action));
    }

    if (hasPermission) {
      return child;
    } else {
      return fallbackWidget ?? const SizedBox.shrink();
    }
  }
}