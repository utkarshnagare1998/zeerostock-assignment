
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../model/hostel_attendance_response_model.dart';
import '../model/hostel_permission_response_model.dart';
import '../repo/hostel_attendence_data_repo.dart';  
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';

class HostelAttendanceDataController extends GetxController {

  static const String attendanceKey = 'attendance_key';
  static const String calendarKey = 'calendar_key';
  
  final HostelAttendenceDataRepo _repo = HostelAttendenceDataRepo(); 
  
  bool isLoading = false;
  HostelAttendanceResponseModel? attendanceData;
  String? errorMessage;
  DateTime currentMonthYear = DateTime.now();

  int currentMonth = DateTime.now().month;
  int currentYear = DateTime.now().year;
  DateTime focusedDate = DateTime.now();
  
  DateTime? firstAttendanceDate;
  bool hasHostelPermission = false;
  String permissionMessage = '';

  Future<void> initializeAttendance() async {    
    String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    String? userAttendanceId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
    
    if (clientId != null && userAttendanceId != null) {
      isLoading = true;
      update([attendanceKey, calendarKey]);

      final permissionResponse = await _repo.checkHostelPermission(clientId: clientId);
      
      if (permissionResponse != null) {
        hasHostelPermission = permissionResponse.hostel.hasPermission;
        permissionMessage = permissionResponse.hostel.message;

        if (hasHostelPermission) {
          await fetchAttendanceData(clientId, userAttendanceId);
        } else {
          isLoading = false;
          errorMessage = permissionMessage.isNotEmpty ? permissionMessage : "User does not have hostel permission";
          update([attendanceKey, calendarKey]);
        }
      } else {
        hasHostelPermission = false;
        isLoading = false;
        errorMessage = "Failed to verify hostel permission";
        update([attendanceKey, calendarKey]);
      }
    } else {
      errorMessage = "Missing authentication data";
      update([attendanceKey, calendarKey]);
    }
  }

  Future<void> fetchAttendanceData(String clientId, String userAttendanceId) async {
    try {
      isLoading = true;
      errorMessage = null;
      attendanceData = null;
      firstAttendanceDate = null; 
      update([attendanceKey, calendarKey]);

      String monthParam = '${currentMonth.toString().padLeft(2, '0')}-$currentYear';

      Map<String, dynamic> data = {
        'month': monthParam,
      };


      final response = await _repo.getHostelAttendenceDetailsData(
        clientId: clientId,
        data: data
      );


      if (response != null && response.success) {
        attendanceData = response;
        if (attendanceData!.data.isNotEmpty) {
          for (var i = 0; i < attendanceData!.data.length && i < 5; i++) {
            var record = attendanceData!.data[i];
          }
        }
        
        if (attendanceData?.data != null && attendanceData!.data.isNotEmpty) {
          try {
            final sortedAttendance = List<Datum>.from(attendanceData!.data)
              ..sort((a, b) => a.attendanceDate.compareTo(b.attendanceDate));
            firstAttendanceDate = sortedAttendance.first.attendanceDate;
            
          } catch (e, stackTrace) {
            LoggerService.error("Stack trace: $stackTrace");
            errorMessage = "Error processing attendance data";
          }
        } else {
          firstAttendanceDate = null;
          LoggerService.info("No attendance records found");
        }
        
      } else if (response != null && !response.success) {
        errorMessage = response.message;
      } else {
        errorMessage = "Failed to load hostel attendance data";
      }
    } catch (e, stackTrace) {
      errorMessage = "Error loading attendance: ${e.toString()}";
      LoggerService.error("Stack trace: $stackTrace");
    } finally {
      isLoading = false;
      update([attendanceKey, calendarKey]);
    }
  }

  Status? getAttendanceStatus(DateTime date) {
    if (attendanceData?.data == null) return null;

    try {
      final attendance = attendanceData!.data.firstWhere(
        (a) => a.attendanceDate.year == date.year &&
            a.attendanceDate.month == date.month &&
            a.attendanceDate.day == date.day,
      );
      return attendance.status;
    } catch (e) {
      return null; 
    }
  }

  int getTotalFullHolidays() {
    if (attendanceData?.data == null) return 0;
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    return attendanceData!.data
        .where((a) {
          final attendanceDate = DateTime(a.attendanceDate.year, a.attendanceDate.month, a.attendanceDate.day);
          return a.status == Status.FH && !attendanceDate.isAfter(today);
        })
        .length;
  }

  int getTotalShortHolidays() {
    if (attendanceData?.data == null) return 0;
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    return attendanceData!.data
        .where((a) {
          final attendanceDate = DateTime(a.attendanceDate.year, a.attendanceDate.month, a.attendanceDate.day);
          return a.status == Status.SH && !attendanceDate.isAfter(today);
        })
        .length;
  }

  bool isAbsent(DateTime date) {
    final status = getAttendanceStatus(date);
    return status == Status.A;
  }

  bool hasNoRecord(DateTime date) {
    final status = getAttendanceStatus(date);
    return status == null;
  }
  void updateYear(int year) {
    currentYear = year;  
    currentMonthYear = DateTime(year, currentMonth, 1);  
    focusedDate = DateTime(year, currentMonth, 1);
    
    String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    String? userAttendanceId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
    
    if (clientId != null && userAttendanceId != null) {
      fetchAttendanceData(clientId, userAttendanceId);
    } else {
      update([calendarKey]); 
    }
  }
  bool isDateEnabled(DateTime date) {
    if (firstAttendanceDate == null) return true;
   
    bool isFirstDateInCurrentMonth = firstAttendanceDate!.year == currentYear &&
                                      firstAttendanceDate!.month == currentMonth;
   
    if (!isFirstDateInCurrentMonth) {
      DateTime currentMonthDate = DateTime(currentYear, currentMonth, 1);
      DateTime firstAttendanceMonth = DateTime(firstAttendanceDate!.year, firstAttendanceDate!.month, 1);
     
      if (currentMonthDate.isAfter(firstAttendanceMonth)) {
        return true ;
      } else {
        return false;
      }
    }
   
    return date.isAfter(firstAttendanceDate!) ||
           isSameDay(date, firstAttendanceDate!);
  }
 
  bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }
 
  int getTotalPresentDays() {
    if (attendanceData?.data == null) return 0;
   
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
   
    return attendanceData!.data
        .where((a) {
          final attendanceDate = DateTime(a.attendanceDate.year, a.attendanceDate.month, a.attendanceDate.day);
          return (a.status == Status.P || a.status == Status.FH || a.status == Status.SH) 
            && !attendanceDate.isAfter(today);
        })
        .length;
  }
 
  int getTotalAbsentDays() {
    if (attendanceData?.data == null) return 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
   
    return attendanceData!.data
        .where((a) {
          final attendanceDate = DateTime(a.attendanceDate.year, a.attendanceDate.month, a.attendanceDate.day);
          return a.status == Status.A && !attendanceDate.isAfter(today);
        })
        .length;
  }

  double getAttendancePercentage() {
    if (attendanceData?.data == null || attendanceData!.data.isEmpty) {
      return 0.0;
    }
    final total = attendanceData!.data.length;
    final present = getTotalPresentDays();
    return (present / total) * 100;
  }

  Future<void> previousMonth() async {
    focusedDate = DateTime(currentYear, currentMonth - 1, 1);
    currentMonth = focusedDate.month;
    currentYear = focusedDate.year;
    
    String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    String? userAttendanceId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
    
    if (clientId != null && userAttendanceId != null) {
      await fetchAttendanceData(clientId, userAttendanceId);
    } else {
      update([calendarKey]);
    }
  }

  Future<void> nextMonth() async {
    focusedDate = DateTime(currentYear, currentMonth + 1, 1);
    currentMonth = focusedDate.month;
    currentYear = focusedDate.year;
    
    String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    String? userAttendanceId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
    
    if (clientId != null && userAttendanceId != null) {
      await fetchAttendanceData(clientId, userAttendanceId);
    } else {
      update([calendarKey]);
    }
  }

  Future<void> refreshAttendance() async {
    String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    String? userAttendanceId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
    
    if (clientId != null && userAttendanceId != null) {
      await fetchAttendanceData(clientId, userAttendanceId);
    }
  }

  void resetToCurrentMonth() {
    focusedDate = DateTime.now();
    currentMonth = focusedDate.month;
    currentYear = focusedDate.year;
    update([calendarKey]);
  }
}