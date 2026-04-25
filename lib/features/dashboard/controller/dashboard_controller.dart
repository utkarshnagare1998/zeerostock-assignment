import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:get_storage/get_storage.dart';
import '../../profile/model/profile_user_model.dart' hide Shift;
import '../../configuration/model/hrms_configuration_response_model.dart';
import './shift_controller.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/mic/location_utility_helper.dart';
import '../../../utils/themes/app_text_style.dart';
import 'package:permission_handler/permission_handler.dart';
import '../model/attendance_response_model.dart';
import 'dart:async';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../leave/controller/leave_controller.dart';
import '../repo/dashboard_repo.dart';
import '../model/shift_response_model.dart';
import 'calendar_controller.dart';
import '../../profile/controller/profile_controller.dart';
import '../../employeepip/repo/employee_pip_repo.dart';
import '../../configuration/controller/configuration_controller.dart';
import '../../../utils/logger_service.dart';

class DashboardController extends GetxController {
  final IDashboardRepo dashboardRepo = DashboardRepo();
  final CalendarController calendarController = Get.find<CalendarController>();
    final ShiftController shiftController = Get.find<ShiftController>();

  bool isPunchInLoading = false;

  final TextEditingController userSearchController = TextEditingController();
  final FocusNode userFocusNode = FocusNode();
  bool isUserListVisible = false;
  Timer? _searchDebounce;
  bool isBulkApply = false;

  // Widget rebuild keys
  final String dashboardUiChangeKey = "leaveUi";
  final String calendarShimmerKey = 'calendarShimmerKey';
  final GetStorage storage = GetStorage();
  DateTime selectedDate = DateTime.now();
  List<WorkPeriod>? workPeriods;
  bool isActive = false;
  bool isLoading = true;
  
  Map<String, String> attendanceStatus = {
    "2023-03-02": "present",
    "2023-03-05": "absent",
    "2023-03-10": "leave",
    "2023-03-15": "pending",
  };

  bool hasProductiveHours(Attendance? attendance) {
    final req = attendance?.productiveTrackerHoursRequired;
    return req != null && req > 0;
  }

  int productiveHoursRequired(Attendance? attendance) =>
      attendance?.productiveTrackerHoursRequired ?? 0;

  double productiveHoursFilled(Attendance? attendance) {
    final filled = attendance?.productiveTrackerHoursFilled;
    if (filled != null && filled.isNotEmpty) {
      try {
        final parts = filled.split(':');
      if (parts.length >= 2) {
          final h = int.tryParse(parts[0]) ?? 0;
          final m = int.tryParse(parts[1]) ?? 0;
        return h + m / 60.0;
        }
      } catch (_) {}
    }
    return 0.0;
  }

  double productiveHoursProgress(Attendance? attendance) {
    final req = productiveHoursRequired(attendance);
    if (req <= 0) return 0.0;
    return (productiveHoursFilled(attendance) / req).clamp(0.0, 1.0);
  }

  double productiveHoursPercentage(Attendance? attendance) =>
      productiveHoursProgress(attendance) * 100;

  double productiveHoursRemaining(Attendance? attendance) {
    final req = productiveHoursRequired(attendance);
    if (req <= 0) return 0.0;
    return (req - productiveHoursFilled(attendance)).clamp(0.0, req.toDouble());
  }

  String _formatDuration(double totalHours) {
    int h = totalHours.toInt();
    int m = ((totalHours - h) * 60).round();
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  String productiveHoursFilledDisplay(Attendance? attendance) =>
      _formatDuration(productiveHoursFilled(attendance));

  String productiveHoursRemainingDisplay(Attendance? attendance) =>
      _formatDuration(productiveHoursRemaining(attendance));

  String productiveHoursPercentDisplay(Attendance? attendance) =>
      '${productiveHoursPercentage(attendance).toStringAsFixed(0)}%';

  Future<void> handlePunchIn(BuildContext context) async {
    if (isPunchInLoading) return;
    
    isPunchInLoading = true;
    update([punchInKey]);

    try {
      final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId)?.toString();
      final String? userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId)?.toString();

      if (clientId == null || userId == null) {
        ToastServices.error("Error", "Missing client or user.");
        return;
      }

      final ShiftResponseModel? resp = await dashboardRepo.getShiftData(
        clientId: clientId,
        userId: userId,
      );

      final List<Shift> allShifts = resp?.shifts ?? [];

      if (allShifts.length == 1) {
        final Shift onlyShift = allShifts.first;

        if (onlyShift.id != null) {
          GetStorage().write(LocalStorageKeyStrings.shiftId.toString(), onlyShift.id);
        }
        if ((onlyShift.shiftType ?? '').isNotEmpty) {
          GetStorage().write(LocalStorageKeyStrings.shiftName.toString(), onlyShift.shiftType);
        }

        final bool success = await puntchInOut("in_time", "punch_in");

        if (success) {
          await shiftController.fetchShifts();
          update([ShiftController.shiftDropdownKey]);
        }
        return;
      }

      final Shift? current = allShifts.firstWhereOrNull((s) => s.isCurrent == true);
      final String? preSelectId = current?.id;

      final Shift? selected = await shiftController.showShiftSelectionSheet(
        context,
        allShifts,
        preSelectedShiftId: preSelectId,
      );

      if (selected == null) return;

      if (selected.id != null) {
        GetStorage().write(LocalStorageKeyStrings.shiftId.toString(), selected.id);
      }
      if ((selected.shiftType ?? '').isNotEmpty) {
        GetStorage().write(LocalStorageKeyStrings.shiftName.toString(), selected.shiftType);
      }

      final bool success = await puntchInOut("in_time", "punch_in");

      if (success) {
        await shiftController.fetchShifts();
        update([ShiftController.shiftDropdownKey]);
      }
    } finally {
      isPunchInLoading = false;
      update([punchInKey]);
      if (Get.isDialogOpen ?? false) hideLoadingDialog();
    }
  }

  void applyLeaveForUser() {
    final leaveController = Get.find<LeaveController>();
    final profileController = Get.find<ProfileController>();
    
    isBulkApply = true;
    isUserListVisible = false;
    leaveController.isBulkApply = true;
    
    profileController.searchController.clear();
    profileController.searchQuery = "";
    profileController.refreshUsers();

    final leaveStatistics = leaveController.leaveDataResponseCount?.leaveStatistics;
    if (leaveStatistics == null || leaveStatistics.isEmpty) {
      leaveController.getAllLeaveCount();
    }
    
    if (profileController.allUsers.isEmpty) {
      profileController.getAllUsers(1, 10);
    }

    Get.find<ShiftController>().fetchShifts().then((_) {
       leaveController.autoSelectShift();
    });

    userFocusNode.addListener(_userFocusListener);
    setLocaleIdentifier("en_IN");
    update([dashboardUiChangeKey]);
  }

  Map<String, String> resolvedAddresses = {};

  String getAddress(dynamic lat, dynamic lng) {
    if (lat == null || lng == null) return "";
    
    final double? latitude = double.tryParse(lat.toString());
    final double? longitude = double.tryParse(lng.toString());
    
    if (latitude == null || longitude == null || (latitude == 0 && longitude == 0)) {
      return "";
    }

    final String key = "${latitude.toStringAsFixed(5)},${longitude.toStringAsFixed(5)}";
    if (resolvedAddresses.containsKey(key)) {
      return resolvedAddresses[key]!;
    }

    resolvedAddresses[key] = "Fetching...";
    _resolveAddress(latitude, longitude);
    return "Fetching...";
  }

  Future<void> _resolveAddress(double lat, double lng) async {
    final String key = "${lat.toStringAsFixed(5)},${lng.toStringAsFixed(5)}";
    int retryCount = 0;
    bool success = false;

    while (retryCount < 3 && !success) {
      try {
        if (retryCount > 0) {
          await Future.delayed(Duration(milliseconds: 500 * retryCount));
        }

        final List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
        if (placemarks.isNotEmpty) {
          final Placemark place = placemarks.first;
          final List<String> parts = [
            place.subLocality ?? "",
            place.locality ?? "",
            place.administrativeArea ?? "",
            place.country ?? "",
          ].where((e) => e.isNotEmpty).toList();

          final String locationStr = parts.join(', ');
          resolvedAddresses[key] = locationStr.isEmpty ? "$lat, $lng" : locationStr;
          success = true;
        } else {
          resolvedAddresses[key] = "$lat, $lng";
          success = true;
        }
      } catch (e) {
        retryCount++;
        LoggerService.log("Geocoding attempt $retryCount failed for $lat, $lng: $e");
        if (retryCount >= 3) {
          resolvedAddresses[key] = "${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}";
        }
      }
    }
    update();
    update([dashboardUiChangeKey]);
  }

  void _userFocusListener() {
    if (userFocusNode.hasFocus) {
      isUserListVisible = true;
      update([dashboardUiChangeKey]);
    } else {
      Future.delayed(const Duration(milliseconds: 200), () {
        isUserListVisible = false;
        update([dashboardUiChangeKey]);
      });
    }
  }

  void disposeApplyLeaveForUser() {
    final leaveController = Get.find<LeaveController>();
    isBulkApply = false;
    isUserListVisible = false;
    leaveController.isBulkApply = false;
    leaveController.selectedTargetUser = null;
    leaveController.selectedTargetUserId = null;
    leaveController.targetUserError = '';
    leaveController.clearFormData();
    userSearchController.clear();
    _searchDebounce?.cancel();
    userFocusNode.removeListener(_userFocusListener);
  }

  void onUserSearchChanged(String val) {
    isUserListVisible = true;
    update([dashboardUiChangeKey]);

    if (val.isEmpty) {
      final leaveController = Get.find<LeaveController>();
      leaveController.selectedTargetUser = null;
      leaveController.selectedTargetUserId = null;
      leaveController.selectedShiftId = null;
      leaveController.update(['shiftSelection']);
    }

    if (_searchDebounce?.isActive ?? false) _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      Get.find<ProfileController>().searchUsers(val);
    });
  }

  void onUserSelected(String? userName, {String? userId}) {
    if (userName == null) return;
    
    final profileController = Get.find<ProfileController>();
    final leaveController = Get.find<LeaveController>();

    if (profileController.allUsers.isEmpty) return;

    String finalUserId = userId ?? '';
    
    if (finalUserId.isEmpty) {
      final selectedUser = profileController.allUsers.firstWhere(
        (user) => '${user.user.firstName } ${user.user.middleName } ${user.user.lastName }'.trim() == userName,
        orElse: () => profileController.allUsers.first,
      );
      finalUserId = selectedUser.user.id ;
    }

    userSearchController.text = userName;
    isUserListVisible = false;
    
    leaveController.selectTargetUser(userName, finalUserId);
    
    Get.find<ShiftController>().fetchShifts(targetUserId: finalUserId).then((_) {
       leaveController.autoSelectShift();
    });

    update([dashboardUiChangeKey]);
  }

  Future<void> submitLeaveApplication() async {
    final leaveController = Get.find<LeaveController>();
    final profileController = Get.find<ProfileController>();

    if (leaveController.selectedTargetUserId == null) {
      ToastServices.error("Error", "Please select a user");
      return;
    }
    if (leaveController.startDate == null || leaveController.endDate == null) {
      ToastServices.error("Error", "Please select dates");
      return;
    }
    if (leaveController.selectedLeaveTypeId == null) {
      ToastServices.error("Error", "Please select leave type");
      return;
    }
    if (leaveController.reasonController.text.trim().isEmpty) {
      ToastServices.error("Error", "Please enter a reason");
      return;
    }
    if (leaveController.selectedShiftId == null) {
      ToastServices.error("Error", "Please select a shift");
      return;
    }

    try {
      showLoadingDialog();
      final String clientId = storage.read(LocalStorageKeyStrings.clientId).toString();

      final List<String> allFileKeys = leaveController.uploadedFiles
          .where((file) => file.key.isNotEmpty)
          .map((file) => file.key)
          .toList();

      final Map<String, dynamic> payload = {
        "leave_type": leaveController.selectedLeaveTypeKey,
        "leave_type_id": leaveController.selectedLeaveTypeId,
        "leave_from": DateFormat('yyyy-MM-dd').format(leaveController.startDate!),
        "leave_till": DateFormat('yyyy-MM-dd').format(leaveController.endDate!),
        "leave_reason": leaveController.reasonController.text,
        "client_id": clientId,
        "user_id": leaveController.selectedTargetUserId,
        "no_of_days": leaveController.getCalculatedDays(),
        "shift_id": leaveController.selectedShiftId,
        "leave_attachment": allFileKeys.isNotEmpty ? allFileKeys : null,
      };

      if (leaveController.halfSelectionMode == 1) {
        payload['start_half_day_type'] = leaveController.startHalfDayType;
        final bool sameDay = leaveController.startDate != null &&
            leaveController.endDate != null &&
            DateUtils.isSameDay(leaveController.startDate, leaveController.endDate);
        if (!sameDay) {
          payload['end_half_day_type'] = leaveController.endHalfDayType;
        }
      }

      final response = await dashboardRepo.applyMarkAttendaceLeave(clientId, payload);

      if (response['success'] == true) {
        hideLoadingDialog();
        
          ToastServices.success("Success", response['message'] ?? "Leave applied successfully");
        
        try {
          if (Get.isRegistered<CalendarController>()) {
            await Get.find<CalendarController>().getAttendanceData();
          }
        } catch (_) {}

        LocalStorageKeyStrings.appNavKey.currentContext!.pop();
        
        profileController.selectedAttendanceDate = DateTime.now();
        profileController.searchController.clear();
        profileController.searchQuery = "";
        
        profileController.refreshUsers(); 
      } else {
        hideLoadingDialog();
        ToastServices.error("Error", response['message'] ?? "Failed to apply leaveee");
      }
    } catch (e) {
      hideLoadingDialog();
      ToastServices.error("Error", e.toString());
    }
  }

  Future<Map<String, dynamic>> uploadAdjustmentFile({
    required String adjustmentId,
    required String filePath,
  }) async {
    try {
      showLoadingDialog();
      
      final String clientId = storage.read(LocalStorageKeyStrings.clientId).toString();

      final response = await dashboardRepo.uploadAdjustmentFile(
        clientId: clientId,
        adjustmentId: adjustmentId,
        filePath: filePath,
      );

      hideLoadingDialog();

      if (response['success'] == true) {
        ToastServices.success("Success", response['message'] ?? "File uploaded successfully");
      } else {
        ToastServices.error("Error", response['message'] ?? "Failed to upload file");
      }

      return response;
    } catch (e) {
      hideLoadingDialog();
      ToastServices.error("Error", "Failed to upload file: ${e.toString()}");
      return {
        "success": false,
        "message": "Failed to upload file: ${e.toString()}"
      };
    }
  }

 @override
void onInit() {
  super.onInit();
  
  userFocusNode.addListener(() {
    if (!userFocusNode.hasFocus && isUserListVisible) {
      Future.delayed(const Duration(milliseconds: 250), () {
        if (isUserListVisible) {
          isUserListVisible = false;
          update([dashboardUiChangeKey]);
        }
      });
    }
  });
  
  isPunchIn = storage.read(isPunchInKey) ?? false;
  isOnBreak = storage.read(isOnBreakKey) ?? false;
    update([BottomNavBarController().bottomBarWidgetKey]);
  Timer(const Duration(seconds: 2), () {
    isLoading = false;
    update([dashboardUiChangeKey]);
  });
  
  fetchPipAndHostelPermission();
}

Future<void> fetchPipAndHostelPermission() async {
  try {
    String? clientId = storage.read(LocalStorageKeyStrings.clientId)?.toString();
    if (clientId != null) {
      final pipRepo = EmployeePipRepo();
    final pipPermission = await pipRepo.checkPipPermission(clientId: clientId);
    }
  } catch (e) {
    LoggerService.log("Dashboard Error fetching permissions: $e");
  }
}

  Future<void> enforceLocationPermission() async {
    while (true) {
      if (!await Geolocator.isLocationServiceEnabled()) {
        await Future.delayed(const Duration(seconds: 1));
        continue;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.always) {
        return;
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.whileInUse) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.always) {
          return;
        }
      }

      final context = LocalStorageKeyStrings.appNavKey.currentContext;
      if (context != null) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            backgroundColor: AppColors.backgroundColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                const Icon(Icons.location_on, color: AppColors.parentBgColor),
                8.width,
                Text(
                  'Location Required',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: Text(
              'This app requires "Always Allow" location permission.\n'
              'Please enable it in Settings to continue.',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            actionsPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            actions: [
              TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.parentBgColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                ),
                onPressed: () async {
                  Navigator.of(context).pop();
                  await openAppSettings();
                },
                child: Text(
                  'Open Settings',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      }

      await Future.delayed(const Duration(seconds: 1));
    }
  }

  void updateDate(DateTime newDate) {
    selectedDate = DateTime(newDate.year, newDate.month, 1);
    update([calendarShimmerKey]);
  }

  void toggleAttendanceView() {
    isActive = !isActive;
    calendarController.resetToCurrentDate();
    update([dashboardUiChangeKey]);
  }

  void showLoading() {
    isLoading = true;
    update([dashboardUiChangeKey]);
    Timer(const Duration(seconds: 2), () {
      isLoading = false;
      update([dashboardUiChangeKey]);
    });
  }

  /// -------------------------------
  /// Punch In, Break, and Punch Out
  /// -------------------------------
  static const String punchInKey = "punchInKey";
  static const String isPunchInKey = "isPunchIn";
  static const String isOnBreakKey = "isOnBreak";

  bool isPunchIn = false;
  bool isOnBreak = false;

  void punchIn() {
    storage.write(isPunchInKey, true);
    isPunchIn = true;
    storage.write(isOnBreakKey, false);
    isOnBreak = false;
    update([punchInKey]);
  }

  void toggleBreak() {
    isOnBreak = !isOnBreak;
    storage.write(isOnBreakKey, isOnBreak);
    update([punchInKey]);
  }

  void punchOut() {
    storage.write(isOnBreakKey, false);
    storage.write(isPunchInKey, false);
    isPunchIn = false;
    isOnBreak = false;
    update([punchInKey]);
  }


  /// -------------------------------
  /// Punch In/Out API Call
  /// -------------------------------
  Future<bool> puntchInOut(String mode, String action) async {
    try {   
      showLoadingDialog();
    String? shiftId = GetStorage().read(LocalStorageKeyStrings.shiftId);
      if (shiftId == null || (shiftId is String && shiftId.trim().isEmpty)) {
        final List<Shift> shifts = shiftController.availableShifts;
        String? derivedId = shifts.firstWhereOrNull((s) => s.isCurrent == true)?.id?.toString();
        derivedId ??= (shifts.length == 1 ? shifts.first.id?.toString() : null);
        if (derivedId != null && derivedId.isNotEmpty) {
          shiftId = derivedId;
          GetStorage().write(LocalStorageKeyStrings.shiftId.toString(), derivedId);
        }
      }
      final DateTime now = DateTime.now();
      final String hhmmss = now.toUtc().toIso8601String();
      final String isoDate = DateFormat('yyyy-MM-dd').format(now);

      Map<String, dynamic> data = {
        "client_id": GetStorage().read(LocalStorageKeyStrings.clientId),
        "action": action,
        "date_in_iso_format": isoDate,
        "shift_id": null,
        "latitude": null,
        "longitude": null,
      };  
      final String normalizedAction = action.toLowerCase().trim();
      if (normalizedAction == 'break' || normalizedAction == 'resumed' || normalizedAction == 'resume') {
        try {
          final attendance = calendarController.selectedDateAttendance;
          if (attendance != null) {
            final firstPeriod = (attendance.workPeriods != null && attendance.workPeriods!.isNotEmpty) ? attendance.workPeriods!.first : null;
            final prevLat = attendance.remoteLatitude ?? firstPeriod?.punchInLatitude;
            final prevLng = attendance.remoteLongitude ?? firstPeriod?.punchInLongitude;
            if (prevLat != null && prevLng != null) {
              data["latitude"] = prevLat.toString();
              data["longitude"] = prevLng.toString();
            }
          }
        } catch (e) {
          LoggerService.log('Error pre-populating location: $e');
        }
      }

    if (shiftId != null && shiftId.isNotEmpty) {
        data["shift_id"] = shiftId;
      }
              String clientID = GetStorage().read(LocalStorageKeyStrings.clientId);

      ProfileController? profileController = Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : null;
      final user = profileController?.profileUserDataResponse?.user;
      final mappings = user?.userMappings;
      final userHrmsConfiguration = user?.userHrmsConfiguration;
      final userMapping = (mappings != null && mappings.isNotEmpty) ? mappings.first : null;
      final bool attachedLocation = await _attachAttendanceLocation(
        data: data,
        action: action,
        userHrmsConfiguration: userHrmsConfiguration,
        userMapping: userMapping,
        useMappedLocationForOfficeGeofencing: true,
      );
      if (!attachedLocation) {
        return false;
      }

      switch (action.toLowerCase().trim()) {
        case 'punch_in':
          data["in_time"] = hhmmss;
          break;
        case 'break':
          data["break_time"] = hhmmss;
          break;
        case 'resumed':
          data["resume_time"] = hhmmss;
          break;
        case 'punch_out':
          data["out_time"] = hhmmss;
          break;
        default:
          if (mode == "in_time") {
            data["in_time"] = hhmmss;
          }
          break;
      }

      final res = await dashboardRepo.puntchInOut(data: data, clientID: clientID);
      res['success'] 
          ? ToastServices.success("Success", res['message'])
          : ToastServices.error("Error", res['message']);
      if (res['success']) await calendarController.getAttendanceData();
      return res['success'];
    } catch (e) {
      ToastServices.error("Error", e.toString());
      return false;
    } finally {
      hideLoadingDialog();
      update([punchInKey]);
    }
  }

  Future<bool> punchOutPreviousShift() async {
    try {  
      showLoadingDialog();

      String? shiftId = GetStorage().read(LocalStorageKeyStrings.shiftId);
    final DateTime yesterday = DateTime.now().subtract(const Duration(days: 1));
      final String isoPunchInDate = DateFormat('yyyy-MM-dd').format(yesterday);
    final String outTime = DateTime.now().toUtc().toIso8601String();

      Map<String, dynamic> data = {
        "client_id": GetStorage().read(LocalStorageKeyStrings.clientId),
        "action": "punch_out",
        "date_in_iso_format": isoPunchInDate,
        "out_time": outTime,
        "status": "O"
      };

// if (shiftId != null && shiftId.isNotEmpty) {
//       data["shift_id"] = shiftId;
// =======
//       Map<String, dynamic> data = {
//         "client_id": GetStorage().read(LocalStorageKeyStrings.clientId),
//         "action": "punch_out",
//         "date_in_iso_format": isoPunchInDate,
//         "out_time": outTime,
//         "status": "O"
//       };

//       if (shiftId != null && shiftId.isNotEmpty) {
//         data["shift_id"] = shiftId;
//       }

//       if (locationData != null) {
//         data["latitude"] = locationData.latitude?.toString();
//         data["longitude"] = locationData.longitude?.toString();
//       }

//       final response = await dashboardRepo.puntchInOut(data: data);

//       if (response['success'] == true) {
//         ToastServices.success("Success", response['message'].toString());

//         final String yesterdayMonth =
//             yesterday.month.toString().padLeft(2, '0');
//         final String yesterdayYear = yesterday.year.toString();
//         await calendarController.fetchAttendanceForMonth(
//             yesterdayMonth, yesterdayYear);

//         calendarController.refreshAttendanceForDate(yesterday);

//         final yesterdayAttendance =
//             calendarController.getAttendanceForDate(yesterday);
//         if (yesterdayAttendance != null) {
//           bool hasServerPunchOutData = false;

//           if (yesterdayAttendance.outTime != null) {
//             hasServerPunchOutData = true;
//           } else if (yesterdayAttendance.workPeriods != null) {
//             for (var period in yesterdayAttendance.workPeriods!) {
//               if (period.punchOutTime != null) {
//                 hasServerPunchOutData = true;
//                 break;
//               }
//             }
//           }

//           if (hasServerPunchOutData) {
//             fixWorkPeriodOutTime(yesterdayAttendance, outTime);
//           }
//         }

//         return true;
//       } else {
//         ToastServices.error("Error", response['message'].toString());
//         return false;
//       }
//     } catch (e) {
//     ToastServices.error("Error", "Oops! Something went wrong. Please try again.");
//       return false;
//     } finally {
//       hideLoadingDialog();
//       update([punchInKey]);
// >>>>>>> 10a75ab46bc6ae3e5683b9dbcace2d09b9a85872
//     }
      if (shiftId != null && shiftId.isNotEmpty) {
        data["shift_id"] = shiftId;
      }
              String clientID = GetStorage().read(LocalStorageKeyStrings.clientId);

      ProfileController? profileController = Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : null;
      final user = profileController?.profileUserDataResponse?.user;
      final mappings = user?.userMappings;
      final userHrmsConfiguration = user?.userHrmsConfiguration;
      final userMapping = (mappings != null && mappings.isNotEmpty) ? mappings.first : null;
      final bool attachedLocation = await _attachAttendanceLocation(
        data: data,
        action: "punch_out",
        userHrmsConfiguration: userHrmsConfiguration,
        userMapping: userMapping,
      );
      if (!attachedLocation) {
        return false;
      }

      final res = await dashboardRepo.puntchInOut(data: data, clientID: clientID);
      if (res['success']) {
        ToastServices.success("Success", res['message']);
        await calendarController.fetchAttendanceForMonth(yesterday.month.toString().padLeft(2, '0'), yesterday.year.toString());
        calendarController.refreshAttendanceForDate(yesterday);
        final attend = calendarController.getAttendanceForDate(yesterday);
        if (attend != null && (attend.outTime != null || (attend.workPeriods?.any((p) => p.punchOutTime != null) ?? false))) {
          fixWorkPeriodOutTime(attend, outTime);
        }
      } else {
        ToastServices.error("Error", res['message']);
      }
      return res['success'];
    } catch (e) {
      ToastServices.error("Error", e.toString());
      return false;
    } finally {
      hideLoadingDialog();
      update([punchInKey]);
    }
  }

  void fixWorkPeriodOutTime(Attendance attendance, String outTimeString) {
    if (attendance.workPeriods == null || attendance.workPeriods!.isEmpty) {
      return;
    }

    final lastPeriod = attendance.workPeriods!.last;

    DateTime parsedTime;
    try {
      parsedTime = DateTime.parse(outTimeString).toUtc();
    } catch (e) {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final outTimeParts = outTimeString.split(':');
      parsedTime = DateTime.utc(
        yesterday.year,
        yesterday.month,
        yesterday.day,
        int.parse(outTimeParts[0]),
        int.parse(outTimeParts.length > 1 ? outTimeParts[1] : "0"),
        int.parse(outTimeParts.length > 2 ? outTimeParts[2].split('.')[0] : "0"),
      );
    }

    lastPeriod.punchOutTime = parsedTime;
    lastPeriod.isOpen = false;

    DateTime? latestPunchOutTime;
    for (var period in attendance.workPeriods!) {
      if (period.punchOutTime != null) {
        if (latestPunchOutTime == null || period.punchOutTime!.isAfter(latestPunchOutTime)) {
          latestPunchOutTime = period.punchOutTime;
        }
      }
    }
    attendance.outTime = latestPunchOutTime;
    attendance.status = "O";
  }

  void setPunchInState(bool isPunchedIn) {
    isPunchIn = isPunchedIn;
    update([punchInKey]);
  }

  void setBreakState(bool onBreak) {
    isOnBreak = onBreak;
    update([punchInKey]);
  }

  DateTime? getEffectiveInTime(Attendance? attendance) {
    if (attendance == null) return null;
    if (attendance.inTime != null) return attendance.inTime;
    if (attendance.workPeriods != null && attendance.workPeriods!.isNotEmpty) {
      return attendance.workPeriods!.first.punchInTime;
    }
    return null;
  }

  DateTime? getEffectiveOutTime(Attendance? attendance) {
    if (attendance == null) return null;

    final bool hasPeriodOut = attendance.workPeriods != null &&
        attendance.workPeriods!.any((p) => p.punchOutTime != null);
    if (attendance.outTime != null && !hasPeriodOut) {
      return attendance.outTime;
    }

    DateTime? latestPeriodOut;
    if (hasPeriodOut) {
      for (final period in attendance.workPeriods!) {
        final po = period.punchOutTime;
        if (po != null) {
          if (latestPeriodOut == null || po.isAfter(latestPeriodOut)) {
            latestPeriodOut = po;
          }
        }
      }
    }
    if (attendance.outTime == null && latestPeriodOut != null) {
      return latestPeriodOut;
    }
    if (attendance.outTime != null && latestPeriodOut != null) {
      return attendance.outTime!.isAfter(latestPeriodOut)
          ? attendance.outTime
          : latestPeriodOut;
    }

    return attendance.outTime ?? latestPeriodOut;
  }

  Future<bool> _attachAttendanceLocation({
    required Map<String, dynamic> data,
    required String action,
    required UserHrmsConfiguration? userHrmsConfiguration,
    required UserMapping? userMapping,
    bool useMappedLocationForOfficeGeofencing = false,
  }) async {
    final String normalizedAction = action.toLowerCase().trim();
    
    final bool isLocationAction =
        normalizedAction == 'punch_in' || 
        normalizedAction == 'punch_out' || 
        normalizedAction == 'break' || 
        normalizedAction == 'resumed' ||
        normalizedAction == 'resume';

    if (!isLocationAction) {
      return true;
    }

    final hrmsConfig = _getHrmsConfiguration();
    
    final bool isUserRemote = (userHrmsConfiguration?.isRemote == true) || 
                              (userMapping?.isRemote == true) ||
                              (userMapping?.workType?.toLowerCase().contains('remote') ?? false);
    final List<String> configAttendanceTypes = (hrmsConfig?.attendanceType ?? []);

    final bool isRemoteType =
        isUserRemote ||
        configAttendanceTypes.any((e) {
          final type = e.toLowerCase().trim();
          return type == 'remote' || type == 'remotewithgeofencing' || type.contains('remote');
        });

    final bool isGeofenceConfigured = (hrmsConfig?.allowRemoteWithGeofencing == true) || 
                                     (userHrmsConfiguration?.isGeofencing == true) ||
                                     (userMapping?.isGeofencing == true);
                                     
    final bool isRemoteConfigured = isRemoteType || (userHrmsConfiguration?.isRemote == true);

    if (isGeofenceConfigured || isRemoteConfigured) {
      final Position? position = await LocationUtilityHelper().getCurrentLocation();
      if (position != null) {
        data["latitude"] = position.latitude.toString();
        data["longitude"] = position.longitude.toString();
        LoggerService.log('SET SUCCESS: ${data["latitude"]}, ${data["longitude"]}');
        return true;
      } else {
        if (normalizedAction != 'punch_in' && normalizedAction != 'punch_out') {
           return true; 
        }
        return false; 
      }
    }

    final bool isOfficeGeofencing = (userHrmsConfiguration?.isGeofencing == true || userMapping?.isGeofencing == true);
    if (isOfficeGeofencing && !isRemoteType) {
       final mappingLocation = userMapping?.location;
       if (useMappedLocationForOfficeGeofencing &&
           mappingLocation?.latitude != null &&
           mappingLocation?.longitude != null) {
         data["latitude"] = mappingLocation!.latitude!.toString();
         data["longitude"] = mappingLocation.longitude!.toString();
         return true;
       }

       final Position? position = await LocationUtilityHelper().getCurrentLocation();
       if (position == null) {
         return false;
       }
       data["latitude"] = position.latitude.toString();
       data["longitude"] = position.longitude.toString();
       return true;
    }

    return true;
  }

  Config? _getHrmsConfiguration() {
    if (!Get.isRegistered<ConfigurationController>()) {
      return null;
    }
    return Get.find<ConfigurationController>().hrmsConfigurationData?.config;
  }
}

