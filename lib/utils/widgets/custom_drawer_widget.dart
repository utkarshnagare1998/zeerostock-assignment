import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_nav_bar_controller.dart';

import '../constants/app_colors.dart';
import '../constants/local_storage_key_strings.dart';
import '../navigation/app_routes.dart';
import '../themes/app_text_style.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final BottomNavBarController controller =
        Get.find<BottomNavBarController>();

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
                      child: CircularProgressIndicator(color: AppColors.parentBgColor));
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Scanner - Show only for users with My HRMS module and AT permission
                    if (_hasModule(logic, 'My HRMS'))
                      DrawerPermissionItem(
                        permissionCode: 'AT',
                        title: "Scanner",
                        onTap: () {
                          _navigateAndPop(context, AppRoutes.scannerScreen);
                        },
                      ),

                    // Profile - Always show (no permission required)
                    _drawerItem(
                      title: "Profile",
                      onTap: () {
                        _navigateAndPop(context, AppRoutes.profileScreen);
                      },
                    ),

                    // Leave Application - Show if My HRMS module exists and user has LM permission with Apply Leave action
                    if (_hasModule(logic, 'My HRMS'))
                      DrawerPermissionItem(
                        permissionCode: 'LM',
                        requiredActions: const ['Apply Leave'],
                        title: "Leave Application",
                        onTap: () {
                          _navigateAndPop(context, AppRoutes.leaveRequest);
                        },
                      ),

                    // Regularization - Show if My HRMS module exists and user has RR permission
                    if (_hasModule(logic, 'My HRMS'))
                      DrawerPermissionItem(
                        permissionCode: 'RR',
                        title: "Regularization",
                        onTap: () {
                          _navigateAndPop(
                              context, AppRoutes.regularizationRequestScreen);
                        },
                      ),

                    // Visitor - Show if VISITOR module exists (no specific permission required)
                    // Note: VISITOR module not found in your permissions, keeping as is
                    if (_hasModule(logic, 'VISITOR'))
                      _drawerItem(
                        title: "Visitor",
                        onTap: () {
                          _navigateAndPop(context, AppRoutes.visitorAddScreen);
                        },
                      ),
                       if (_hasModule(logic, 'My HRMS'))
                      DrawerPermissionItem(
                        permissionCode: 'LM',
                        requiredActions: const ['Apply Leave'],
                        title: "Gatepass Request",
                        onTap: () {
                          _navigateAndPop(context, AppRoutes.gatepassRequestScreen);
                        },
                      ),


                    // // Certificate Request - Show if Certificates module exists and user has C permission with Request Certificate action
                    // if (_hasModule(logic, 'Certificates'))
                    //   DrawerPermissionItem(
                    //     permissionCode: 'C',
                    //     requiredActions: ['Request Certificate'],
                    //     title: "Certificate Request",
                    //     onTap: () {
                    //       _navigateAndPop(context, AppRoutes.certificateRequestScreen);
                    //     },
                    //   ),

                    // // Fee Payment - Show if Admission & Fees module exists and user has FDS permission with Add Payment action
                    // if (_hasModule(logic, 'Admission & Fees'))
                    //   DrawerPermissionItem(
                    //     permissionCode: 'FDS',
                    //     requiredActions: ['Add Payment'],
                    //     title: "Fee Payment",
                    //     onTap: () {
                    //       _navigateAndPop(context, AppRoutes.feePaymentScreen);
                    //     },
                    //   ),

                    // // Task Management - Show if Task Management module exists and user has MT permission
                    // if (_hasModule(logic, 'Task Management'))
                    //   DrawerPermissionItem(
                    //     permissionCode: 'MT',
                    //     requiredActions: ['Create', 'Read'],
                    //     title: "Task Management",
                    //     onTap: () {
                    //       _navigateAndPop(context, AppRoutes.taskManagementScreen);
                    //     },
                    //   ),

                    // // Reports - Show if Dashboard module exists and user has DS permission with Read action
                    // if (_hasModule(logic, 'Dashboard'))
                    //   DrawerPermissionItem(
                    //     permissionCode: 'DS',
                    //     requiredActions: ['Read'],
                    //     title: "Reports",
                    //     onTap: () {
                    //       _navigateAndPop(context, AppRoutes.reportsScreen);
                    //     },
                    //   ),

                    // // ID Card Generator - Show if Tools module exists and user has ICG permission
                    // if (_hasModule(logic, 'Tools'))
                    //   DrawerPermissionItem(
                    //     permissionCode: 'ICG',
                    //     requiredActions: ['Read'],
                    //     title: "ID Card Generator",
                    //     onTap: () {
                    //       _navigateAndPop(context, AppRoutes.idCardGeneratorScreen);
                    //     },
                    //   ),

                    // // CRM Leads - Show if CRM module exists and user has CL permission
                    // if (_hasModule(logic, 'CRM'))
                    //   DrawerPermissionItem(
                    //     permissionCode: 'CL',
                    //     requiredActions: ['Read'],
                    //     title: "Leads Management",
                    //     onTap: () {
                    //       _navigateAndPop(context, AppRoutes.leadsScreen);
                    //     },
                    //   ),

                    // // Organization Settings Section - Show only for users with organization permissions
                    // ConditionalDrawerSection(
                    //   sectionTitle: "Organization",
                    //   requiredPermission: 'MO', // Manage Organization permission
                    //   children: [
                    //     // Organization Profile
                    //     DrawerPermissionItem(
                    //       permissionCode: 'OP',
                    //       requiredActions: ['Read'],
                    //       title: "Organization Profile",
                    //       onTap: () {
                    //         _navigateAndPop(context, AppRoutes.organizationProfileScreen);
                    //       },
                    //     ),
                        
                    //     // Department Management
                    //     DrawerPermissionItem(
                    //       permissionCode: 'ODL',
                    //       requiredActions: ['Read'],
                    //       title: "Department Management",
                    //       onTap: () {
                    //         _navigateAndPop(context, AppRoutes.departmentScreen);
                    //       },
                    //     ),
                        
                    //     // Holiday Management
                    //     DrawerPermissionItem(
                    //       permissionCode: 'OHL',
                    //       requiredActions: ['Read'],
                    //       title: "Holiday Management",
                    //       onTap: () {
                    //         _navigateAndPop(context, AppRoutes.holidayScreen);
                    //       },
                    //     ),
                    //   ],
                    // ),

                    // // Academic Settings Section - Show only for users with academic permissions
                    // ConditionalDrawerSection(
                    //   sectionTitle: "Academic",
                    //   requiredPermission: 'AS', // Academic Session permission
                    //   children: [
                    //     // Academic Session
                    //     DrawerPermissionItem(
                    //       permissionCode: 'AS',
                    //       requiredActions: ['Read'],
                    //       title: "Academic Session",
                    //       onTap: () {
                    //         _navigateAndPop(context, AppRoutes.academicSessionScreen);
                    //       },
                    //     ),
                        
                    //     // Class Management
                    //     DrawerPermissionItem(
                    //       permissionCode: 'ACS',
                    //       requiredActions: ['Read'],
                    //       title: "Class Management",
                    //       onTap: () {
                    //         _navigateAndPop(context, AppRoutes.classScreen);
                    //       },
                    //     ),
                        
                    //     // Course Management
                    //     DrawerPermissionItem(
                    //       permissionCode: 'AC',
                    //       requiredActions: ['Read'],
                    //       title: "Course Management",
                    //       onTap: () {
                    //         _navigateAndPop(context, AppRoutes.courseScreen);
                    //       },
                    //     ),
                        
                    //     // Subject Management
                    //     DrawerPermissionItem(
                    //       permissionCode: 'AST',
                    //       requiredActions: ['Read'],
                    //       title: "Subject Management",
                    //       onTap: () {
                    //         _navigateAndPop(context, AppRoutes.subjectScreen);
                    //       },
                    //     ),
                    //   ],
                    // ),

                    // // User Management Section - Show only for users with user management permissions
                    // ConditionalDrawerSection(
                    //   sectionTitle: "User Management",
                    //   requiredPermission: 'U', // Users permission
                    //   children: [
                    //     // User Management
                    //     DrawerPermissionItem(
                    //       permissionCode: 'U',
                    //       requiredActions: ['Read'],
                    //       title: "Users",
                    //       onTap: () {
                    //         _navigateAndPop(context, AppRoutes.userManagementScreen);
                    //       },
                    //     ),
                        
                    //     // Role Management
                    //     DrawerPermissionItem(
                    //       permissionCode: 'UR',
                    //       requiredActions: ['Read'],
                    //       title: "Roles & Permissions",
                    //       onTap: () {
                    //         _navigateAndPop(context, AppRoutes.roleManagementScreen);
                    //       },
                    //     ),
                    //   ],
                    // ),

                    // // Settings - Show only for users with configuration permissions
                    // if (_hasConfigurationPermission(logic))
                    //   _drawerItem(
                    //     title: "Settings",
                    //     onTap: () {
                    //       _navigateAndPop(context, AppRoutes.settingsScreen);
                    //     },
                    //   ),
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

  // Helper method to check if user has configuration permissions
  // bool _hasConfigurationPermission(BottomNavBarController controller) {
  //   return controller.hasSpecificPermission('OCS') || // Configuration Settings
  //          controller.hasSpecificPermission('MO');   // Manage Organization
  // }

  // Helper method to navigate and pop the drawer
  void _navigateAndPop(BuildContext context, String route) {
    LocalStorageKeyStrings.appNavKey.currentContext?.push(route);
    context.pop();
  }

  // Helper Widget for Drawer Items (without permission check)
  Widget _drawerItem(
      {required String title, required VoidCallback onTap, Color? textColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Text(
              title,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 18,
                color: textColor ?? Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Permission-based drawer item widget
class DrawerPermissionItem extends StatelessWidget {
  final String permissionCode;
  final String title;
  final VoidCallback onTap;
  final Color? textColor;
  final List<String>? requiredActions;
  
  const DrawerPermissionItem({
    super.key,
    required this.permissionCode,
    required this.title,
    required this.onTap,
    this.textColor,
    this.requiredActions,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BottomNavBarController>();
    
    // Check if user has the required permission
    bool hasPermission = controller.hasSpecificPermission(permissionCode);
    
    // If specific actions are required, check for those
    if (hasPermission && requiredActions != null && requiredActions!.isNotEmpty) {
      hasPermission = requiredActions!.every(
        (action) => controller.hasPermissionAction(permissionCode, action)
      );
    }
    
    if (!hasPermission) {
      return const SizedBox.shrink();
    }
    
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

// Usage example for conditional drawer sections
class ConditionalDrawerSection extends StatelessWidget {
  final String sectionTitle;
  final List<Widget> children;
  final String? requiredPermission;
  
  const ConditionalDrawerSection({
    super.key,
    required this.sectionTitle,
    required this.children,
    this.requiredPermission,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BottomNavBarController>();
    
    // Check permission requirement
    if (requiredPermission != null && 
        !controller.hasSpecificPermission(requiredPermission!)) {
      return const SizedBox.shrink();
    }
    
    // Filter children based on their individual permissions
    List<Widget> visibleChildren = children.where((child) {
      if (child is DrawerPermissionItem) {
        return controller.hasSpecificPermission(child.permissionCode);
      }
      return true;
    }).toList();
    
    // Only show section if there are visible children
    if (visibleChildren.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Text(
            sectionTitle,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white70,
            ),
          ),
        ),
        ...visibleChildren,
      ],
    );
  }
}