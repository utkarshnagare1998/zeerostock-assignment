import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/asset_managment/widget/my_asset_request_list.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import 'package:go_router/go_router.dart';

import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../group/controller/group_controller.dart';
import '../controller/profile_controller.dart';
import '../controller/resignation_controller.dart';
import 'create_resignation_request_screen.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import 'resignation_requests_list.dart';
import '../view/mark_attendance_screen.dart';
import 'mark_attendance_sheet.dart';

class InformationContainerWidget extends StatelessWidget {
  final String statusLabel;
  final String phonenumbervalue;
  final String datebirthvalue;
  final String emailvalue;
  final String locationvalue;
  final String deptvalue;
  final String empIdvalue;
  final String managervalue;
  final String joiningDatevalue;
  final String attendanceType;

  final String name;
  final String relationship;
  final String phoneNo;

  const InformationContainerWidget(
      {super.key,
      required this.phonenumbervalue,
      required this.datebirthvalue,
      required this.emailvalue,
      required this.locationvalue,
      required this.deptvalue,
      required this.managervalue,
      required this.joiningDatevalue,
      required this.empIdvalue,
      required this.statusLabel,
      required this.name,
      required this.relationship,
      required this.phoneNo,
      r, required this.attendanceType});

  /// Helper function: hides fields with empty or "--" value
  bool _isValidValue(String value) =>
      value.isNotEmpty && value != "--" && value != "null";

  /// Builds a text row for info
  Widget _buildInfoRow(String label, String value, {double? maxWidth}) {
    if (!_isValidValue(value)) return const SizedBox.shrink();

    final controller = Get.find<ProfileController>();
    final key = GlobalKey();
    final LayerLink localLink = LayerLink();
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();

           final ResignationController resignationController =
        Get.find<ResignationController>();


    WidgetsBinding.instance.addPostFrameCallback((_) {
      resignationController.resetForm();
    });
    return GetBuilder<ProfileController>(
      id: controller.topTooltip,
      builder: (_) {
        return Container(
          width: maxWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyle.veryLargeHeader
                    .copyWith(color: AppColors.textGreyColor, fontSize: 13),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final textPainter = TextPainter(
                    text: TextSpan(
                      text: value,
                      style: AppTextStyle.veryLargeHeader.copyWith(
                        color: AppColors.white,
                        fontSize: 14,
                      ),
                    ),
                    maxLines: 1,
                    textDirection: TextDirection.ltr,
                  );
                  textPainter.layout(maxWidth: constraints.maxWidth);
                  final isOverflowing = textPainter.didExceedMaxLines;

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CompositedTransformTarget(
                        link: localLink,
                        child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onTap: () {
                            if (isOverflowing) {
                              final RenderBox box = key.currentContext!
                                  .findRenderObject() as RenderBox;
                              final Offset position =
                                  box.localToGlobal(Offset.zero);

                              controller.toggleTooltip(
                                context: context,
                                value: value,
                                maxWidth: constraints.maxWidth,
                                layerLink: localLink,
                              );
                            }
                          },
                          child: Container(
                            key: key,
                            width: maxWidth,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              value,
                              style: AppTextStyle.veryLargeHeader.copyWith(
                                color: AppColors.white,
                                fontSize: 14,
                              ),
                              overflow: isOverflowing
                                  ? TextOverflow.ellipsis
                                  : TextOverflow.visible,
                              maxLines: 1,
                              softWrap: false,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildResignButton(BuildContext context) {
    final bottomNavController = Get.find<BottomNavBarController>();

    final bool canResign =
        bottomNavController.hasPermissionAction('RGR', 'create');

    if (!canResign) {
      return const SizedBox.shrink();
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        ElevatedButton(
          onPressed: () {
            final controller = Get.find<ResignationController>();
            controller.getResignationConfiguration();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const Scaffold(
                  backgroundColor: AppColors.backgroundColor,
                  body: SafeArea(
                    child: CreateResignationRequestScreen(),
                  ),
                ),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.redColorDark,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: Colors.white.withOpacity(0.2)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Row(
            children: [
              const Icon(Icons.exit_to_app, color: Colors.white, size: 16),
              8.width,
              Text(
                "Resign",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContainer(
      {required String title, required Widget child, Widget? trailing}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyle.veryLargeHeader
                        .copyWith(color: AppColors.white, fontSize: 15),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
          ),
          10.height,
          child,
        ],
      ),
    );
  }

  bool _hasOrganizationInfo() {
    final clientName =
        GetStorage().read(LocalStorageKeyStrings.clientName)?.toString() ?? '';
    final roleName =
        GetStorage().read(LocalStorageKeyStrings.roleName)?.toString() ?? '';
    return _isValidValue(clientName) || _isValidValue(roleName);
  }

  bool _hasEmergencyInfo() {
    return _isValidValue(name) ||
        _isValidValue(relationship) ||
        _isValidValue(phoneNo);
  }

  bool _hasOfficialInfo() {
    return _isValidValue(managervalue) ||
        _isValidValue(deptvalue) ||
        _isValidValue(locationvalue);
  }

  bool _hasPersonalInfo() {
    return _isValidValue(phonenumbervalue) ||
        _isValidValue(emailvalue) ||
        _isValidValue(datebirthvalue) ||
        _isValidValue(attendanceType);
  }

  @override
  Widget build(BuildContext context) {
    final bottomNavController = Get.find<BottomNavBarController>();

    final bool canReadResignationRequests =
        bottomNavController.hasPermissionAction('MA', 'read');

        
  final bool markAttendancePermission =
    bottomNavController.hasPermissionAction('HMA', 'all') ||
    bottomNavController.hasPermissionAction('HMA', 'my_hierarchy') ||
    bottomNavController.hasPermissionAction('HMA', 'my_team');


    return SafeArea(
      bottom: true,
      top: false,
      child: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                10.height,
                _buildResignButton(context),
                10.height,
                _buildAvailabilityDropdown(),
                10.height,
                // Personal Details
                if (_hasPersonalInfo())
                  _buildContainer(
                    title: "Personal Details",
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) {
                            double availableWidth = constraints.maxWidth;
                            double itemWidth = (availableWidth - 20) / 2;

                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildInfoRow("Phone No", phonenumbervalue,
                                    maxWidth: itemWidth),
                                _buildInfoRow("Email", emailvalue,
                                    maxWidth: itemWidth),
                              ],
                            );
                          },
                        ),
                        10.height,
                        LayoutBuilder(
                          builder: (context, constraints) {
                            double availableWidth = constraints.maxWidth;
                            double itemWidth = (availableWidth - 20) / 2;

                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildInfoRow("Date of Birth", datebirthvalue,
                                    maxWidth: itemWidth),
                                _buildInfoRow("Attendance Type", attendanceType,
                                    maxWidth: itemWidth),
                              ],
                            );
                          },
                        ),
                     
                      ],
                    ),
                  ),

                5.height,

                // Official Information
                if (_hasOfficialInfo())
                  _buildContainer(
                    title: "Official Information",
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        double availableWidth = constraints.maxWidth;
                        double itemWidth = (availableWidth - 40) / 3;
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildInfoRow("Manager", managervalue,
                                maxWidth: itemWidth),
                            _buildInfoRow("Department", deptvalue,
                                maxWidth: itemWidth),
                            _buildInfoRow("Location", locationvalue,
                                maxWidth: itemWidth),
                          ],
                        );
                      },
                    ),
                  ),

                5.height,

                // Organization Information
                if (_hasOrganizationInfo())
                  _buildContainer(
                    title: "Organization Information",
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        double availableWidth = constraints.maxWidth;
                        double itemWidth = (availableWidth - 20) / 2;
                        final clientName =
                            GetStorage().read(LocalStorageKeyStrings.clientName)
                                ?.toString() ??
                            '';
                        final roleName =
                            GetStorage().read(LocalStorageKeyStrings.roleName)
                                ?.toString() ??
                            '';

                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildInfoRow("Organization Name", clientName,
                                maxWidth: itemWidth),
                            _buildInfoRow("Role Name", roleName,
                                maxWidth: itemWidth),
                          ],
                        );
                      },
                    ),
                  ),

                5.height,

                // Emergency Contact
                _buildEmergencyContactSection(),
                5.height,

                // Resign from job
                if (canReadResignationRequests)
                  _buildMenuItem("Resignation Requests", () {
                    CommonBottomSheet.show(
                      body: const ResignationRequestsList(),
                    );
                  }),
                5.height,

                // My Asset Requests
                _buildMenuItem("My Asset", () {
                  CommonBottomSheet.show(
                    body:const MyAssetRequestList(),
                  );
                }),
                 5.height,

                // Mark Attendance
                
               if (markAttendancePermission)
  _buildMenuItem(
    "Mark Attendance",
    () {
      CommonBottomSheet.show(
        body: const MarkAttendanceSheet(),
      );
    },
  ),


                5.height,

                // Delete Account Permanently
                _buildMenuItem("Delete Account Permanently", () {
                  LocalStorageKeyStrings.appNavKey.currentContext
                      ?.push(AppRoutes.accountDeleteScreen);
                }),

                5.height,

                // Log Out
                _buildMenuItem("Log Out", () async {
                  if (GetStorage().read(LocalStorageKeyStrings.tripsId) == null) {
                    _exitAppDialog(context);
                  } else {
                    _showTripDialog(context);
                  }
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
 Widget _buildAvailabilityDropdown() {
  final controller = Get.find<ProfileController>();
  
  return GetBuilder<ProfileController>(
    id: ProfileController.profileUserDataWidgetKey,
    builder: (_) {
      if (!controller.isUserAvailabilityEnabled) {
        return const SizedBox.shrink(); 
      }
      
      final int currentAvailability = 
          controller.profileUserDataResponse?.user?.userMappings!.first.userAvailability ?? 1;

      final Map<int, Map<String, dynamic>> availabilityOptions = {
        1: {'label': 'Available', 'color': Colors.green},
        3: {'label': 'Busy', 'color': Colors.red},
        2: {'label': 'Be right back', 'color': Colors.orange},
        0: {'label': 'Appear offline', 'color': Colors.grey},
      };
      
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Availability',
            style: AppTextStyle.veryLargeHeader
                .copyWith(color: AppColors.textGreyColor, fontSize: 13),
          ),
          4.height,
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.backgroundColor.withOpacity(0.5),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.textGreyColor.withOpacity(0.3),
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: currentAvailability,
                isExpanded: true,
                dropdownColor: AppColors.bottomBarBackColor,
                icon: const Icon(Icons.arrow_drop_down, color: AppColors.white),
                style: AppTextStyle.veryLargeHeader.copyWith(
                  color: AppColors.white,
                  fontSize: 14,
                ),
                items: availabilityOptions.entries.map((entry) {
                  return DropdownMenuItem<int>(
                    value: entry.key,
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: entry.value['color'],
                            shape: BoxShape.circle,
                          ),
                        ),
                        8.width,
                        Text(
                          entry.value['label'],
                          style: AppTextStyle.veryLargeHeader.copyWith(
                            color: AppColors.white,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (int? newValue) {
                  if (newValue != null && newValue != currentAvailability) {
                    controller.updateUserAvailability(newValue);
                  }
                },
              ),
            ),
          ),
        ],
      );
    },
  );
}

  Widget _buildEmergencyContactSection() {
    bool isInvalid(String? s) =>
      s == null || s.trim().isEmpty || s.trim() == '-' || s.trim().toLowerCase() == 'null';

    if (isInvalid(name) && isInvalid(relationship) && isInvalid(phoneNo)) {
      return const SizedBox.shrink();
    }

    List<Widget> validFields = [];

    if (!isInvalid(name)) {
      validFields.add(_buildInfoRow("Name", name));
    }
    if (!isInvalid(relationship)) {
      validFields.add(_buildInfoRow("Relationship", relationship));
    }
    if (!isInvalid(phoneNo)) {
      validFields.add(_buildInfoRow("Phone No.", phoneNo));
    }

    return _buildContainer(
      title: "Emergency Contact",
      child: LayoutBuilder(
        builder: (context, constraints) {
          double availableWidth = constraints.maxWidth;
        double itemWidth = (availableWidth - 20 * (validFields.length - 1)) / validFields.length;

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: validFields
                .map((field) => SizedBox(width: itemWidth, child: field))
                .toList(),
          );
        },
      ),
    );
  }




  Widget _buildMenuItem(String title, Function() onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.bottomBarBackColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyle.veryLargeHeader.copyWith(
                  color: AppColors.white,
                  fontSize: 16,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            const Icon(Icons.arrow_forward, color: AppColors.white, size: 15),
          ],
        ),
      ),
    );
  }

  void _showTripDialog(BuildContext context) {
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

  Future<bool> _exitAppDialog(BuildContext context) async {
    return await showDialog(
          barrierDismissible: false,
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppColors.backgroundColor,
            title: Row(
              children: [
                const Icon(Icons.exit_to_app, color: AppColors.parentBgColor),
                5.width,
                Expanded(
                  child: Text(
                    "Exit",
                    style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            content: Text(
              "Are you sure you want to log out?",
              style: AppTextStyle.mediumNormalText
                  .copyWith(fontSize: 18, color: Colors.white),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text("No",
                    style: AppTextStyle.mediumNormalText
                        .copyWith(color: Colors.white, fontSize: 14)),
              ),
              TextButton(
                onPressed: () async {
                  await GetStorage().erase();
                  await Get.deleteAll(force: true);
                  // ignore: use_build_context_synchronously
                  Navigator.pop(context);
                  LocalStorageKeyStrings.appNavKey.currentContext
                      ?.go(AppRoutes.splash);
                },
                child: Text("Yes",
                    style: AppTextStyle.mediumNormalText
                        .copyWith(color: AppColors.redColorDark, fontSize: 16)),
              ),
            ],
          ),
        ) ??
        false;
  }
}
