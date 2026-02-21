import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../model/hostel_user_attendance_model.dart';
import '../repo/hostel_attendance_repo.dart';

class HostelUserAttendanceController extends GetxController {
  final HostelAttendanceRepo _repo = HostelAttendanceRepo();

  static const String attendanceKey = "attendanceKey";

  bool isLoading = false;
  String? errorMessage;
  UserHostelAttendanceModel? userAttendanceData;

  String userId = '';

  DateTime currentMonth = DateTime.now();

  bool isBuildingExpanded = false;
  bool isFloorExpanded = false;
  bool isRoomExpanded = false;

  void toggleBuildingExpansion() {
    isBuildingExpanded = !isBuildingExpanded;
    if (isBuildingExpanded) {
      isFloorExpanded = false;
      isRoomExpanded = false;
    }
    update([attendanceKey]);
  }

  void toggleFloorExpansion() {
    isFloorExpanded = !isFloorExpanded;
    if (isFloorExpanded) {
      isBuildingExpanded = false;
      isRoomExpanded = false;
    }
    update([attendanceKey]);
  }

  void toggleRoomExpansion() {
    isRoomExpanded = !isRoomExpanded;
    if (isRoomExpanded) {
      isBuildingExpanded = false;
      isFloorExpanded = false;
    }
    update([attendanceKey]);
  }

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is Map) {
      if (Get.arguments.containsKey('userId')) {
         userId = Get.arguments['userId'];
         fetchUserAttendance();
      }
    }
  }

  void loadUserAttendance(String uId) {
    userId = uId;
    currentMonth = DateTime.now();
    isBuildingExpanded = false;
    isFloorExpanded = false;
    isRoomExpanded = false;
    fetchUserAttendance();
  }

  Future<void> fetchUserAttendance() async {
    isLoading = true;
    errorMessage = null;
    update([attendanceKey]);

    try {
      final clientId = GetStorage()
              .read(LocalStorageKeyStrings.clientId)
              ?.toString() ??
          '';

      if (clientId.isEmpty) {
        errorMessage = "Client ID not found.";
        isLoading = false;
        update([attendanceKey]);
        return;
      }
      
      if (userId.isEmpty) {
         errorMessage = "User ID not found.";
         isLoading = false;
         update([attendanceKey]);
         return;
      }

      final monthYear = DateFormat('MM-yyyy').format(currentMonth);
      
      final result = await _repo.getUserAttendance(
        clientId: clientId,
        userId: userId,
        monthYear: monthYear,
      );

      if (result != null && result.success == true) {
        userAttendanceData = result;
      } else {
        errorMessage = result?.message ?? 'Failed to load attendance details';
      }
    } catch (e) {
      errorMessage = 'An error occurred: $e';
    } finally {
      isLoading = false;
      update([attendanceKey]);
    }
  }

  void changeMonth(DateTime newDate) {
    if (newDate.year == currentMonth.year && newDate.month == currentMonth.month) return;
    currentMonth = newDate;
    fetchUserAttendance();
  }
  
  void nextMonth() {
    changeMonth(DateTime(currentMonth.year, currentMonth.month + 1));
  }

  void previousMonth() {
    changeMonth(DateTime(currentMonth.year, currentMonth.month - 1));
  }
  
  void updateYear(int year) {
    changeMonth(DateTime(year, currentMonth.month));
  }
}
