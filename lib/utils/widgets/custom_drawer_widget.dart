// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:go_router/go_router.dart';
// import 'package:office_book_app/features/bottom_nav_bar/bottom_nav_bar_controller.dart';

// import '../constants/app_colors.dart';
// import '../constants/local_storage_key_strings.dart';
// import '../navigation/app_routes.dart';
// import '../themes/app_text_style.dart';

// class CustomDrawer extends StatelessWidget {
//   const CustomDrawer({
//     super.key,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final BottomNavBarController controller =
//         Get.find<BottomNavBarController>();

//     return Drawer(
//       width: MediaQuery.of(context).size.width * 0.7,
//       shape: const RoundedRectangleBorder(),
//       child: Container(
//         color: AppColors.backgroundColor,
//         padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Drawer header
//             _buildDrawerHeader(context),

//             const Divider(color: AppColors.white, thickness: 1),

//             // Conditional menu items based on module permissions
//             GetBuilder<BottomNavBarController>(
//               id: controller.bottomBarWidgetKey,
//               builder: (logic) {
//                 if (logic.isLoading) {
//                   return const Center(
//                       child: CircularProgressIndicator(color: AppColors.parentBgColor));
//                 }

//                 return Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Scanner - Show only for users with My HRMS module and AT permission
//                     if (_hasModule(logic, 'My HRMS'))
//                       DrawerPermissionItem(
//                         permissionCode: 'AT',
//                         title: "Scanner",
//                         onTap: () {
//                           _navigateAndPop(context, AppRoutes.scannerScreen);
//                         },
//                       ),

//                     // Profile - Always show (no permission required)
//                     _drawerItem(
//                       title: "Profile",
//                       onTap: () {
//                         _navigateAndPop(context, AppRoutes.profileScreen);
//                       },
//                     ),

//                     // Leave Application - Show if My HRMS module exists and user has LM permission with Apply Leave action
//                     if (_hasModule(logic, 'My HRMS'))
//                       DrawerPermissionItem(
//                         permissionCode: 'LM',
//                         requiredActions: const ['Apply Leave'],
//                         title: "Leave Application",
//                         onTap: () {
//                           _navigateAndPop(context, AppRoutes.leaveRequest);
//                         },
//                       ),

//                     // Regularization - Show if My HRMS module exists and user has RR permission
//                     if (_hasModule(logic, 'My HRMS'))
//                       DrawerPermissionItem(
//                         permissionCode: 'RR',
//                         title: "Regularization",
//                         onTap: () {
//                           _navigateAndPop(
//                               context, AppRoutes.regularizationRequestScreen);
//                         },
//                       ),

//                     // Visitor - Show if VISITOR module exists (no specific permission required)
//                     // Note: VISITOR module not found in your permissions, keeping as is
//                     if (_hasModule(logic, 'VISITOR'))
//                       _drawerItem(
//                         title: "Visitor",
//                         onTap: () {
//                           _navigateAndPop(context, AppRoutes.visitorAddScreen);
//                         },
//                       ),
//                        if (_hasModule(logic, 'Hostel'))
//                       DrawerPermissionItem(
//                         permissionCode: 'GRA',
//                         requiredActions: const ['read'],
//                         title: "Gatepass Request",
//                         onTap: () {
//                           _navigateAndPop(context, AppRoutes.gatepassRequestScreen);
//                         },
//                       ),

//                     // // Certificate Request - Show if Certificates module exists and user has C permission with Request Certificate action
//                     // if (_hasModule(logic, 'Certificates'))
//                     //   DrawerPermissionItem(
//                     //     permissionCode: 'C',
//                     //     requiredActions: ['Request Certificate'],
//                     //     title: "Certificate Request",
//                     //     onTap: () {
//                     //       _navigateAndPop(context, AppRoutes.certificateRequestScreen);
//                     //     },
//                     //   ),

//                     // // Fee Payment - Show if Admission & Fees module exists and user has FDS permission with Add Payment action
//                     // if (_hasModule(logic, 'Admission & Fees'))
//                     //   DrawerPermissionItem(
//                     //     permissionCode: 'FDS',
//                     //     requiredActions: ['Add Payment'],
//                     //     title: "Fee Payment",
//                     //     onTap: () {
//                     //       _navigateAndPop(context, AppRoutes.feePaymentScreen);
//                     //     },
//                     //   ),

//                     // // Task Management - Show if Task Management module exists and user has MT permission
//                     // if (_hasModule(logic, 'Task Management'))
//                     //   DrawerPermissionItem(
//                     //     permissionCode: 'MT',
//                     //     requiredActions: ['Create', 'Read'],
//                     //     title: "Task Management",
//                     //     onTap: () {
//                     //       _navigateAndPop(context, AppRoutes.taskManagementScreen);
//                     //     },
//                     //   ),

//                     // // Reports - Show if Dashboard module exists and user has DS permission with Read action
//                     // if (_hasModule(logic, 'Dashboard'))
//                     //   DrawerPermissionItem(
//                     //     permissionCode: 'DS',
//                     //     requiredActions: ['Read'],
//                     //     title: "Reports",
//                     //     onTap: () {
//                     //       _navigateAndPop(context, AppRoutes.reportsScreen);
//                     //     },
//                     //   ),

//                     // // ID Card Generator - Show if Tools module exists and user has ICG permission
//                     // if (_hasModule(logic, 'Tools'))
//                     //   DrawerPermissionItem(
//                     //     permissionCode: 'ICG',
//                     //     requiredActions: ['Read'],
//                     //     title: "ID Card Generator",
//                     //     onTap: () {
//                     //       _navigateAndPop(context, AppRoutes.idCardGeneratorScreen);
//                     //     },
//                     //   ),

//                     // // CRM Leads - Show if CRM module exists and user has CL permission
//                     // if (_hasModule(logic, 'CRM'))
//                     //   DrawerPermissionItem(
//                     //     permissionCode: 'CL',
//                     //     requiredActions: ['Read'],
//                     //     title: "Leads Management",
//                     //     onTap: () {
//                     //       _navigateAndPop(context, AppRoutes.leadsScreen);
//                     //     },
//                     //   ),

//                     // // Organization Settings Section - Show only for users with organization permissions
//                     // ConditionalDrawerSection(
//                     //   sectionTitle: "Organization",
//                     //   requiredPermission: 'MO', // Manage Organization permission
//                     //   children: [
//                     //     // Organization Profile
//                     //     DrawerPermissionItem(
//                     //       permissionCode: 'OP',
//                     //       requiredActions: ['Read'],
//                     //       title: "Organization Profile",
//                     //       onTap: () {
//                     //         _navigateAndPop(context, AppRoutes.organizationProfileScreen);
//                     //       },
//                     //     ),

//                     //     // Department Management
//                     //     DrawerPermissionItem(
//                     //       permissionCode: 'ODL',
//                     //       requiredActions: ['Read'],
//                     //       title: "Department Management",
//                     //       onTap: () {
//                     //         _navigateAndPop(context, AppRoutes.departmentScreen);
//                     //       },
//                     //     ),

//                     //     // Holiday Management
//                     //     DrawerPermissionItem(
//                     //       permissionCode: 'OHL',
//                     //       requiredActions: ['Read'],
//                     //       title: "Holiday Management",
//                     //       onTap: () {
//                     //         _navigateAndPop(context, AppRoutes.holidayScreen);
//                     //       },
//                     //     ),
//                     //   ],
//                     // ),

//                     // // Academic Settings Section - Show only for users with academic permissions
//                     // ConditionalDrawerSection(
//                     //   sectionTitle: "Academic",
//                     //   requiredPermission: 'AS', // Academic Session permission
//                     //   children: [
//                     //     // Academic Session
//                     //     DrawerPermissionItem(
//                     //       permissionCode: 'AS',
//                     //       requiredActions: ['Read'],
//                     //       title: "Academic Session",
//                     //       onTap: () {
//                     //         _navigateAndPop(context, AppRoutes.academicSessionScreen);
//                     //       },
//                     //     ),

//                     //     // Class Management
//                     //     DrawerPermissionItem(
//                     //       permissionCode: 'ACS',
//                     //       requiredActions: ['Read'],
//                     //       title: "Class Management",
//                     //       onTap: () {
//                     //         _navigateAndPop(context, AppRoutes.classScreen);
//                     //       },
//                     //     ),

//                     //     // Course Management
//                     //     DrawerPermissionItem(
//                     //       permissionCode: 'AC',
//                     //       requiredActions: ['Read'],
//                     //       title: "Course Management",
//                     //       onTap: () {
//                     //         _navigateAndPop(context, AppRoutes.courseScreen);
//                     //       },
//                     //     ),

//                     //     // Subject Management
//                     //     DrawerPermissionItem(
//                     //       permissionCode: 'AST',
//                     //       requiredActions: ['Read'],
//                     //       title: "Subject Management",
//                     //       onTap: () {
//                     //         _navigateAndPop(context, AppRoutes.subjectScreen);
//                     //       },
//                     //     ),
//                     //   ],
//                     // ),

//                     // // User Management Section - Show only for users with user management permissions
//                     // ConditionalDrawerSection(
//                     //   sectionTitle: "User Management",
//                     //   requiredPermission: 'U', // Users permission
//                     //   children: [
//                     //     // User Management
//                     //     DrawerPermissionItem(
//                     //       permissionCode: 'U',
//                     //       requiredActions: ['Read'],
//                     //       title: "Users",
//                     //       onTap: () {
//                     //         _navigateAndPop(context, AppRoutes.userManagementScreen);
//                     //       },
//                     //     ),

//                     //     // Role Management
//                     //     DrawerPermissionItem(
//                     //       permissionCode: 'UR',
//                     //       requiredActions: ['Read'],
//                     //       title: "Roles & Permissions",
//                     //       onTap: () {
//                     //         _navigateAndPop(context, AppRoutes.roleManagementScreen);
//                     //       },
//                     //     ),
//                     //   ],
//                     // ),

//                     // // Settings - Show only for users with configuration permissions
//                     // if (_hasConfigurationPermission(logic))
//                     //   _drawerItem(
//                     //     title: "Settings",
//                     //     onTap: () {
//                     //       _navigateAndPop(context, AppRoutes.settingsScreen);
//                     //     },
//                     //   ),
//                   ],
//                 );
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildDrawerHeader(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           "Menu",
//           style: AppTextStyle.largeHeader.copyWith(
//             fontSize: 22,
//             fontWeight: FontWeight.bold,
//             color: Colors.white,
//           ),
//         ),
//         IconButton(
//           icon: const Icon(Icons.close, color: Colors.white),
//           onPressed: () {
//             context.pop();
//           },
//         ),
//       ],
//     );
//   }

//   // Helper method to check if a module exists
//   bool _hasModule(BottomNavBarController controller, String moduleName) {
//     return controller.getUserModelResponse?.modules?.any((module) =>
//             module.name?.toLowerCase() == moduleName.toLowerCase()) ??
//         false;
//   }

//   // Helper method to check if user has configuration permissions
//   // bool _hasConfigurationPermission(BottomNavBarController controller) {
//   //   return controller.hasSpecificPermission('OCS') || // Configuration Settings
//   //          controller.hasSpecificPermission('MO');   // Manage Organization
//   // }

//   // Helper method to navigate and pop the drawer
//   void _navigateAndPop(BuildContext context, String route) {
//     LocalStorageKeyStrings.appNavKey.currentContext?.push(route);
//     context.pop();
//   }

//   // Helper Widget for Drawer Items (without permission check)
//   Widget _drawerItem(
//       {required String title, required VoidCallback onTap, Color? textColor}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 10),
//       child: InkWell(
//         onTap: onTap,
//         child: Row(
//           children: [
//             Text(
//               title,
//               style: AppTextStyle.mediumNormalText.copyWith(
//                 fontSize: 18,
//                 color: textColor ?? Colors.white,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // Permission-based drawer item widget
// class DrawerPermissionItem extends StatelessWidget {
//   final String permissionCode;
//   final String title;
//   final VoidCallback onTap;
//   final Color? textColor;
//   final List<String>? requiredActions;

//   const DrawerPermissionItem({
//     super.key,
//     required this.permissionCode,
//     required this.title,
//     required this.onTap,
//     this.textColor,
//     this.requiredActions,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final controller = Get.find<BottomNavBarController>();

//     // Check if user has the required permission
//     bool hasPermission = controller.hasSpecificPermission(permissionCode);

//     // If specific actions are required, check for those
//     if (hasPermission && requiredActions != null && requiredActions!.isNotEmpty) {
//       hasPermission = requiredActions!.every(
//         (action) => controller.hasPermissionAction(permissionCode, action)
//       );
//     }

//     if (!hasPermission) {
//       return const SizedBox.shrink();
//     }

//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 10),
//       child: InkWell(
//         onTap: onTap,
//         child: Text(
//           title,
//           style: AppTextStyle.mediumNormalText.copyWith(
//             fontSize: 18,
//             color: textColor ?? Colors.white,
//           ),
//         ),
//       ),
//     );
//   }
// }

// // Usage example for conditional drawer sections
// class ConditionalDrawerSection extends StatelessWidget {
//   final String sectionTitle;
//   final List<Widget> children;
//   final String? requiredPermission;

//   const ConditionalDrawerSection({
//     super.key,
//     required this.sectionTitle,
//     required this.children,
//     this.requiredPermission,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final controller = Get.find<BottomNavBarController>();

//     // Check permission requirement
//     if (requiredPermission != null &&
//         !controller.hasSpecificPermission(requiredPermission!)) {
//       return const SizedBox.shrink();
//     }

//     // Filter children based on their individual permissions
//     List<Widget> visibleChildren = children.where((child) {
//       if (child is DrawerPermissionItem) {
//         return controller.hasSpecificPermission(child.permissionCode);
//       }
//       return true;
//     }).toList();

//     // Only show section if there are visible children
//     if (visibleChildren.isEmpty) {
//       return const SizedBox.shrink();
//     }

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: const EdgeInsets.symmetric(vertical: 15),
//           child: Text(
//             sectionTitle,
//             style: AppTextStyle.mediumNormalText.copyWith(
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//               color: Colors.white70,
//             ),
//           ),
//         ),
//         ...visibleChildren,
//       ],
//     );
//   }
// }

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import 'package:office_book_app/features/login/controller/group_helper.dart';
import 'package:office_book_app/features/login/controller/login_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../features/profile/controller/profile_controller.dart';
import '../../features/visitor/controller/image_upload_controller.dart';
import '../constants/app_colors.dart';
import '../constants/local_storage_key_strings.dart';
import '../logger_service.dart';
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
    
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
                       final profileController = Get.find<ProfileController>();
final bool isManager =
    profileController.profileUserDataResponse?.user?.isManager ?? false;

    return Drawer(
      // width: MediaQuery.of(context).size.width * 0.75,
      shape: const RoundedRectangleBorder(),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.bottomBarBackColor,
              AppColors.bottomBarBackColor,
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Enhanced Header with user profile
            _buildEnhancedHeader(context),

            // Main Content
            Expanded(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: GetBuilder<BottomNavBarController>(
                  id: controller.bottomBarWidgetKey,
                  builder: (logic) {
                    if (logic.isLoading) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(40),
                          child: CircularProgressIndicator(
                            color: AppColors.parentBgColor,
                            strokeWidth: 2,
                          ),
                        ),
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Main Navigation Section
                        _buildSectionHeader("Main menu"),

                        // Scanner
                        // if (_hasModule(logic, 'My HRMS'))
                        //   EnhancedDrawerItem(
                        //     permissionCode: 'AT',
                        //     requiredActions: const ['Face Detection'],
                        //     title: "Scanner",
                        //     icon: Icons.qr_code_scanner,
                        //     onTap: () {
                        //       _navigateAndPop(context, AppRoutes.scannerScreen);
                        //     },
                        //   ),

                        // Profile - Always show
                        // _buildDrawerItem(
                        //   title: "Profile",
                        //   icon: Icons.person_outline,
                        //   onTap: () {
                        //     _navigateAndPop(context, AppRoutes.profileScreen);
                        //   },
                        // ),

                        // Leave Application
                        // if (_hasModule(logic, 'My HRMS'))
                        //   EnhancedDrawerItem(
                        //     permissionCode: 'LM',
                        //     requiredActions: const ['Apply Leave'],
                        //     title: "Leave Application",
                        //     icon: Icons.calendar_month_outlined,
                        //     onTap: () {
                        //       _navigateAndPop(context, AppRoutes.leaveRequest);
                        //     },
                        //   ),
                        if (_hasModule(logic, 'My HRMS'))
                          EnhancedDrawerItem(
                            permissionCode: "AT",
                            title: "Profile",
                            icon: Icons.calendar_month_outlined,
                            onTap: () {
                              _navigateAndPop(context, AppRoutes.profileScreen);
                            },
                          ),
                        // if (_hasModule(logic, 'My HRMS'))
                        //   EnhancedDrawerItem(
                        //     permissionCode: 'LRT',
                        //     requiredActions: const ['read'],
                        //     title: "Leave Application",
                        //     icon: Icons.calendar_month_outlined,
                        //     onTap: () {
                        //       _navigateAndPop(context, AppRoutes.leaveRequest);
                        //     },
                        //   ),
                        
                        //if (isManager && _hasModule(logic, 'My HRMS'))
                        if (_hasModule(logic,'My HRMS'))
                          EnhancedDrawerItem(
                            permissionCode: 'RR',
                            title: "Team Requests",
                            icon: Icons.schedule_outlined,
                            onTap: () {
                              _navigateAndPop(
                                context,
                                AppRoutes.regularizationRequestScreen,
                              );
                            },
                          ),
                        // Gatepass Request
                        if (_hasModule(logic, 'Hostel'))
                          Builder(builder: (context) {
                            final hasHGA =
                                logic.hasPermissionAction('HGA', 'read');
                            final hasVAGA =
                                logic.hasPermissionAction('VAGA', 'read');
                            if (hasHGA || hasVAGA) {
                              return _buildDrawerItem(
                                title: (hasHGA && hasVAGA)
                                    ? "Gatepass Requests"
                                    : hasVAGA
                                        ? "In / out Gatepass Request"
                                        : "Gatepass Request",
                                icon: Icons.door_front_door_outlined,
                                onTap: () {
                                  _navigateAndPop(
                                      context, AppRoutes.gatepassRequestScreen);
                                },
                              );
                            }
                            return const SizedBox.shrink();
                          }),
                        if ((logic.hasPermissionAction('ASRT', 'my_team') ||
                                logic.hasPermissionAction('ASRT', 'all')) ||
                            (logic.hasPermissionAction('ASCH', 'my_team') ||
                                logic.hasPermissionAction('ASCH', 'all')))
                          _buildDrawerItem(
                            title: "Assets Request",
                            icon: Icons.laptop_mac_outlined,
                            onTap: () {
                              _navigateAndPop(
                                  context, AppRoutes.addAssetRequiestScreen);
                            },
                          ),
                           EnhancedDrawerItem(
                            permissionCode: 'MA',
                            requiredActions: const ['read'],
                            title: "Resign Request",
                            icon: Icons.laptop_mac_outlined,
                            onTap: () {
                              _navigateAndPop(
                                  context, AppRoutes.myApprovalResignationRequestScreen);
                            },
                          ),
                            if (_hasModule(logic, 'Exam'))
                          EnhancedDrawerItem(
                            permissionCode: "EXR",
                            title: "Result",
                            icon: Icons.calendar_month_outlined,
                            onTap: () {
                              _navigateAndPop(context, AppRoutes.resultScreen);
                            },
                          ),

                          // Daily Check IN/OUT
                          if (_hasModule(logic, 'Asset Management'))
                            Builder(builder: (context) {
                              if (logic.hasPermissionAction('ASCH', 'check_in_out') ||
                                  logic.hasPermissionAction('ASCH', 'daily_checkout') ||
                                  logic.hasPermissionAction('ASCH', 'activity_logs')) {
                                return _buildDrawerItem(
                                  title: "Daily Check In/Out",
                                  icon: Icons.schedule_outlined,
                                  onTap: () {
                                    _navigateAndPop(
                                      context,
                                      AppRoutes.assetCheckoutInOutScreen,
                                    );
                                  },
                                );
                              }
                              return const SizedBox.shrink();
                            }),







                        // _buildDrawerItem(
                        //   title: "Holiday Calendar",
                        //   icon: Icons.calendar_month,
                        //   onTap: () {
                        //     LocalStorageKeyStrings.appNavKey.currentContext
                        //         ?.push(AppRoutes.holidayCalendarScreen);
                        //   },
                        //   // badge: "0", // Exa ple badge
                        // ),


                        // Add spacing between sections
                        // 24.height,

                        // // Quick Actions Section
                        // _buildSectionHeader("Quick Actions"),

                        // _buildDrawerItem(
                        //   title: "Notifications",
                        //   icon: Icons.notifications_outlined,
                        //   onTap: () {
                        //     LocalStorageKeyStrings.appNavKey.currentContext
                        //         ?.push(AppRoutes.notificationScreen);
                        //   },
                        //   // badge: "0", // Exa ple badge
                        // ),

                        // _buildDrawerItem(
                        //   title: "Help & Support",
                        //   icon: Icons.help_outline,
                        //   onTap: () {
                        //     // Add help navigation
                        //     context.pop();
                        //   },
                        // ),

                        // 24.height,
                        // Settings & Logout

                        20.height,
                      ],
                    );
                  },
                ),
              ),
            ),
                      Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: _buildSectionHeader("(${GetStorage().read(LocalStorageKeyStrings.clientName)})"),
                      ),

            if (GroupHelper.hasMultipleGroups())
              Padding(
                padding: const EdgeInsets.only(left: 16,right: 16),
                child: _buildDrawerItem(
                  title: "Switch Group",
                  icon: Icons.group,
                  onTap: () {
                    if (GetStorage().read(LocalStorageKeyStrings.tripsId) ==
                        null) {
                      LocalStorageKeyStrings.appNavKey.currentContext
                          ?.go(AppRoutes.group);
                    } else {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            backgroundColor: AppColors.backgroundColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            title: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 8, horizontal: 12),
                              decoration: BoxDecoration(
                                color: AppColors.parentBgColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.directions_car,
                                      color: Colors.white, size: 20),
                                  8.width,
                                  Text(
                                    "Trip in Progress",
                                    style: AppTextStyle.largeHeader.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            content: Text(
                              "Your trip is not ended. Please end the trip then switch group.",
                              style: AppTextStyle.mediumNormalText.copyWith(
                                fontSize: 16,
                                color: AppColors.white,
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                style: TextButton.styleFrom(
                                  backgroundColor: AppColors.parentBgColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Text(
                                  "OK",
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    fontSize: 16,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    }
                  },
                ),
              ),

            Padding(
              padding: const EdgeInsets.only(left: 16,right: 16),
              child: _buildDrawerItem(
                title: "Logout",
                icon: Icons.logout_outlined,
                onTap: () {
                  if (GetStorage().read(LocalStorageKeyStrings.tripsId) == null) {
                    _showLogoutDialog(context);
                  } else {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          backgroundColor: AppColors.backgroundColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          title: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 12),
                            decoration: BoxDecoration(
                              color: AppColors.parentBgColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.directions_car,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                8.width,
                                Text(
                                  "Trip in Progress",
                                  style: AppTextStyle.largeHeader.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          content: Text(
                            "Your trip is not ended. Please end the trip then logout.",
                            style: AppTextStyle.mediumNormalText.copyWith(
                              fontSize: 16,
                              color: AppColors.white,
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              style: TextButton.styleFrom(
                                backgroundColor: AppColors.parentBgColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Text(
                                "OK",
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 16,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  }
                },
                isDestructive: true,
              ),
            ),
            SizedBox(height: bottomPadding > 0 ? bottomPadding + 20 : 20),
            // Footer
            // _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedHeader(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.only(
          left: 20,
          right: 20,
          bottom: 20,
        ),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              AppColors.bottomBarBackColor,
              Colors.transparent,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          border: Border(
            bottom: BorderSide(
              color: Colors.white.withOpacity(0.1),
              width: 1,
            ),
          ),
        ),
        child: Column(
          children: [
            // Header with close button
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //   children: [
            //     Text(
            //       "Menu",
            //       style: AppTextStyle.largeHeader.copyWith(
            //         fontSize: 24,
            //         fontWeight: FontWeight.bold,
            //         color: Colors.white,
            //       ),
            //     ),
            //     Container(
            //       decoration: BoxDecoration(
            //         color: Colors.white.withOpacity(0.1),
            //         borderRadius: BorderRadius.circular(20),
            //       ),
            //       child: IconButton(
            //         icon:
            //             const Icon(Icons.close, color: Colors.white, size: 20),
            //         onPressed: () {
            //           context.pop();
            //         },
            //       ),
            //     ),
            //   ],
            // ),

            20.height,

            // User Profile Section
            Row(
              children: [
                _buildSafeProfileImage(),
                16.width,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getSafeUserName(),
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      4.height,
                      Wrap(
                        spacing: 3,
                        runSpacing: 2,
                        children: [
                          Text(
                            _getdesignationName(),
                            style: AppTextStyle.smallNormalText.copyWith(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 12,
                            ),
                          ),
                        
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSafeProfileImage() {
    ImageUploadController? controller;
    try {
      // Try to find existing controller
      controller = Get.find<ImageUploadController>();
    } catch (e) {
      LoggerService.log("ImageUploadController not found: $e");
      // Try to create and put controller
      try {
        controller = Get.put(ImageUploadController());
      } catch (e2) {
        LoggerService.log("Failed to create ImageUploadController: $e2");
        // Return fallback image
        return _buildDefaultProfileLogo();
      }
    }

    // If we have a controller, use GetBuilder
    if (controller != null) {
      return GetBuilder<ImageUploadController>(
        init: controller,
        id: "profileImage",
        builder: (ctrl) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ctrl.uploadedImageUrl =
                GetStorage().read(LocalStorageKeyStrings.profileImage) ?? "";
          });
          try {
            return _buildProfileImageContent(ctrl.uploadedImageUrl);
          } catch (e) {
            LoggerService.log("Error building profile image content: $e");
            return _buildDefaultProfileLogo();
          }
        },
      );
    } else {
      return _buildDefaultProfileLogo();
    }
  }

  Widget _buildDefaultProfileLogo() {
    return InkWell(
      onTap: () {
        try {
          LocalStorageKeyStrings.appNavKey.currentContext
              ?.push(AppRoutes.profileScreen);
        } catch (e) {
          LoggerService.log("Error navigating to profile: $e");
        }
      },
      child: Container(
        height: 56,
        width: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [
              AppColors.parentBgColor.withOpacity(0.8),
              AppColors.parentBgColor.withOpacity(0.6),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            _getUserInitials(),
            style: AppTextStyle.mediumNormalText.copyWith(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  String _getUserInitials() {
    try {
      final userName = _getSafeUserName();
      if (userName == "Welcome User") {
        return "OB"; // Office Book initials as fallback
      }

      final words = userName.trim().split(' ');
      if (words.length >= 2) {
        return (words[1][0] + words[2][0]).toUpperCase();
      } else if (words.isNotEmpty && words[0].isNotEmpty) {
        return words[0].substring(0, 1).toUpperCase();
      }
    } catch (e) {
      LoggerService.log("Error getting user initials: $e");
    }
    return "OB"; // Office Book initials as fallback
  }

  /// Builds the actual profile image content
  Widget _buildProfileImageContent(String? profileImageUrl) {
    return InkWell(
      onTap: () {
        try {
          LocalStorageKeyStrings.appNavKey.currentContext
              ?.push(AppRoutes.profileScreen);
        } catch (e) {
          LoggerService.log("Error navigating to profile: $e");
        }
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 56,
        width: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: _buildImageWidget(profileImageUrl),
      ),
    );
  }

  /// Builds the image widget with proper error handling
  Widget _buildImageWidget(String? profileImageUrl) {
    try {
      ImageUploadController? controller;
      try {
        controller = Get.find<ImageUploadController>();
      } catch (e) {
        LoggerService.log("Controller not found in _buildImageWidget: $e");
      }

      // Priority 1: Show file image if available (for instant preview)
      if (controller?.currentImageFile != null) {
        return ClipOval(
          child: Image.file(
            controller!.currentImageFile!,
            width: 50,
            height: 50,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              LoggerService.log("File image error: $error");
              return _buildDefaultProfileContent();
            },
          ),
        );
      }

      // Priority 2: Show network image if available
      if (profileImageUrl != null && profileImageUrl.isNotEmpty) {
        if (profileImageUrl.startsWith('http')) {
          return ClipOval(
            child: Image.network(
              profileImageUrl,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                LoggerService.log("Network image error: $error");
                return _buildDefaultProfileContent();
              },
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.parentBgColor,
                    ),
                  ),
                );
              },
            ),
          );
        } else {
          final file = File(profileImageUrl);
          if (file.existsSync()) {
            return ClipOval(
              child: Image.file(
                file,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  LoggerService.log("File image error: $error");
                  return _buildDefaultProfileContent();
                },
              ),
            );
          }
        }
      }
    } catch (e) {
      LoggerService.log("Error building image widget: $e");
    }

    return _buildDefaultProfileContent();
  }

  Widget _buildDefaultProfileContent() {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            AppColors.parentBgColor.withOpacity(0.8),
            AppColors.parentBgColor.withOpacity(0.6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          _getUserInitials(),
          style: AppTextStyle.mediumNormalText.copyWith(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  String _getdesignationName() {
    try {
      final storage = GetStorage();
      final designationName =
          storage.read(LocalStorageKeyStrings.designationName.toString());
      if (designationName != null && designationName.toString().isNotEmpty) {
        return designationName.toString() ?? designationName.toString();
      }
    } catch (e) {
      LoggerService.log("Error reading designationName name: $e");
    }
    return "";
  }

  /// Safe method to get user name with fallback
  String _getSafeUserName() {
    try {
      final storage = GetStorage();
      final userName = storage.read(LocalStorageKeyStrings.userName.toString());
      if (userName != null && userName.toString().isNotEmpty) {
        String name = userName.toString();
        // Capitalize each word
        return name
            .split(' ')
            .map((word) => word.isNotEmpty
                ? word[0].toUpperCase() + word.substring(1).toLowerCase()
                : word)
            .join(' ');
      }
    } catch (e) {
      LoggerService.log("Error reading user name: $e");
    }
    return "Welcome User";
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 8),
      child: Text(
        title,
        style: AppTextStyle.mediumNormalText.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white.withOpacity(0.6),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    String? badge,
    bool isDestructive = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isDestructive
                        ? Colors.red.withOpacity(0.1)
                        : Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: isDestructive ? Colors.red[300] : Colors.white,
                    size: 20,
                  ),
                ),
                16.width,
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 16,
                      color: isDestructive ? Colors.red[300] : Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.parentBgColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badge,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                8.width,
                Icon(
                  Icons.chevron_right,
                  color: Colors.white.withOpacity(0.3),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget _buildFooter() {
  //   return Container(
  //     padding: const EdgeInsets.all(20),
  //     decoration: BoxDecoration(
  //       border: Border(
  //         top: BorderSide(
  //           color: Colors.white.withOpacity(0.1),
  //           width: 1,
  //         ),
  //       ),
  //     ),
  //     child: Column(
  //       children: [
  //         Text(
  //           "Version 1.0.0",
  //           style: AppTextStyle.smallNormalText.copyWith(
  //             color: Colors.white.withOpacity(0.5),
  //             fontSize: 12,
  //           ),
  //         ),
  //         8.height,
  //         Text(
  //           "© 2024 Office Book App",
  //           style: AppTextStyle.smallNormalText.copyWith(
  //             color: Colors.white.withOpacity(0.3),
  //             fontSize: 10,
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            "Logout",
            style: AppTextStyle.mediumNormalText.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            "Are you sure you want to logout?",
            style: AppTextStyle.smallNormalText.copyWith(
              color: Colors.white.withOpacity(0.8),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                "Cancel",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                await GetStorage().erase();
                await Get.deleteAll(force: true);
                // ignore: use_build_context_synchronously
                Navigator.pop(context);
                LocalStorageKeyStrings.appNavKey.currentContext
                    ?.go(AppRoutes.splash);
                // Add logout logic here
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                "Logout",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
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
}

// Enhanced Permission-based drawer item widget
class EnhancedDrawerItem extends StatelessWidget {
  final String permissionCode;
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final List<String>? requiredActions;
  final bool matchAnyAction;
  final String? badge;

  const EnhancedDrawerItem({
    super.key,
    required this.permissionCode,
    required this.title,
    required this.icon,
    required this.onTap,
    this.requiredActions,
    this.matchAnyAction = false,
    this.badge,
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
      if (matchAnyAction) {
        hasPermission = requiredActions!.any(
          (action) => controller.hasPermissionAction(permissionCode, action));
      } else {
        hasPermission = requiredActions!.every(
          (action) => controller.hasPermissionAction(permissionCode, action));
      }
    }

    if (!hasPermission) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                16.width,
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.parentBgColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badge!,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                8.width,
                Icon(
                  Icons.chevron_right,
                  color: Colors.white.withOpacity(0.3),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
