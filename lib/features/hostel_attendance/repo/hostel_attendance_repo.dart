import 'package:office_book_app/features/hostel_attendance/model/get_classes_model.dart';
import 'package:office_book_app/features/hostel_attendance/model/get_division_model.dart';
import 'package:office_book_app/features/hostel_attendance/model/hostel_attendance_status_model.dart';
import 'package:office_book_app/features/hostel_attendance/model/hostel_user_attendance_model.dart';
import 'package:office_book_app/features/hostel_attendance/model/student_count_model.dart';
import 'package:office_book_app/features/hostel_attendance/model/student_attendence_model.dart'
    as bottomsheet_model;
import 'package:office_book_app/utils/logger_service.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/get_hostel_cources_model.dart';
import '../model/hostel_attendance_data_model.dart';
import '../model/student_attendence_model.dart';

abstract class IHostelAttendanceRepo {
  Future<HostelAttedanceDataModel?> getHostelStudents({
    required String clientId,
    required Map<String, dynamic> queryParams,
  });

  Future<bool> submitHostelAttendance({
    required String clientId,
    required Map<String, dynamic> attendanceData,
  });

  Future<Map<String, String>> getHostelAttendanceStatuses({
    required String clientId,
    required String attendanceDate,
    required int page,
    required int limit,
  });

  Future<UserHostelAttendanceModel?> getUserAttendance({
    required String clientId,
    required String userId,
    required String monthYear,
  });

  Future<StudentAttendenceModel?> getHostelAttendanceForBottomSheet({
    required String clientId,
    required String status,
    int page = 1,
    int limit = 10,
    String? search,
  });

  Future<StudentCountModel?> getHostelAttendanceCount({
    required String clientId,
  });
  Future<GetHostelCourcesModel?> getAllHostelCources({
    required String clientId,
    Map<String, dynamic>? data,
  });
  Future<GetClassesModel?> getclasses({
    required String clientId,
    Map<String, dynamic>? data,
  });
  Future<GetDivisionModel?> getdevision({
    required String clientId,
    Map<String, dynamic>? data,
  });
}

class HostelAttendanceRepo implements IHostelAttendanceRepo {
  static final HostelAttendanceRepo _instance =
      HostelAttendanceRepo._internal();
  HostelAttendanceRepo._internal();
  factory HostelAttendanceRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<HostelAttedanceDataModel?> getHostelStudents({
    required String clientId,
    required Map<String, dynamic> queryParams,
  }) async {
    try {
      final String path = '${EndPoint.hostelAdmissionsUrl}$clientId';
      final response = await _service.getRequest(
        path,
        queryParameters: queryParams,
      );

      LoggerService.log('Hostel students API response: $response');

      if (response == null) {
        LoggerService.error('Hostel students API returned null response');
        return null;
      }

      if (response is! Map<String, dynamic>) {
        LoggerService.error('Hostel students API response is not a Map: ${response.runtimeType}');
        return null;
      }

      final model = HostelAttedanceDataModel.fromJson(response);
      LoggerService.log('Parsed model - data count: ${model.data?.length ?? 0}, total: ${model.total}');

      return model;
    } catch (e, stackTrace) {
      LoggerService.error('Error fetching hostel students: $e');
      LoggerService.error('Stack trace: $stackTrace');
      return null;
    }
  }

  @override
  Future<bool> submitHostelAttendance({
    required String clientId,
    required Map<String, dynamic> attendanceData,
  }) async {
    try {
      // POST /auth/api/hostel/admissions/client/{client_id}/attendance
      final String path = '${EndPoint.hostelAdmissionsUrl}$clientId/attendance';
      await _service.postRequest(
        path,
        body: attendanceData,
      );
      return true;
    } catch (e) {
      LoggerService.error('Error submitting hostel attendance: $e');
      return false;
    }
  }

  @override
  Future<Map<String, String>> getHostelAttendanceStatuses({
    required String clientId,
    required String attendanceDate,
    required int page,
    required int limit,
  }) async {
    try {
      // GET /auth/api/hostel/admissions/client/{client_id}/hostel-attendance
      final String path =
          '${EndPoint.hostelAdmissionsUrl}$clientId/hostel-attendance';
      final response = await _service.getRequest(
        path,
        queryParameters: {
          'attendance_date': attendanceDate,
          'page': page.toString(),
          'limit': limit.toString(),
        },
      );

      final Map<String, String> statusMap = {};

      if (response is Map<String, dynamic>) {
        final model = HostelAttedanceStatusDataModel.fromJson(response);
        final dateKey = attendanceDate;

        for (final datum in model.data ?? <HostelAttendanceStatusDatum>[]) {
          final userId = datum.userId;
          if (userId == null || userId.isEmpty) {
            continue;
          }

          Log? matchingLog;
          for (final log in datum.logs ?? <Log>[]) {
            final d = log.date;
            if (d == null) continue;
            final logDateStr =
                '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
            if (logDateStr == dateKey) {
              matchingLog = log;
            }
          }

          final rawStatus = matchingLog?.status;
          if (rawStatus == null) continue;

          final upper = rawStatus.toUpperCase();
          String? normalized;
          if (upper == 'P' || upper == 'PRESENT') {
            normalized = 'P';
          } else if (upper == 'A' || upper == 'ABSENT') {
            normalized = 'A';
          } else if (upper == 'FH' || upper == 'FIRST HALF') {
            normalized = 'FH';
          } else if (upper == 'SH' || upper == 'SECOND HALF') {
            normalized = 'SH';
          }

          if (normalized != null) {
            statusMap[userId] = normalized;
          }
        }
      }

      return statusMap;
    } catch (e) {
      LoggerService.error('Error fetching hostel attendance statuses: $e');
      return {};
    }
  }

  @override
  Future<UserHostelAttendanceModel?> getUserAttendance({
    required String clientId,
    required String userId,
    required String monthYear,
  }) async {
    try {
      // GET /auth/api/hostel/admissions/client/{client_id}/user-attendance/{user_id}
      final String path = '${EndPoint.hostelAdmissionsUrl}$clientId/user-attendance/$userId';
      final response = await _service.getRequest(
        path,
        queryParameters: {
          'month': monthYear,
        },
      );

      if (response == null || response is! Map<String, dynamic>) {
        return null;
      }

      return UserHostelAttendanceModel.fromJson(response);
    } catch (e) {
      LoggerService.error('Error fetching user attendance: $e');
      return null;
    }
  }

  @override
  Future<StudentAttendenceModel?> getHostelAttendanceForBottomSheet({
    required String clientId,
    required String status,
    int page = 1,
    int limit = 10,
    String? search,
  }) async {
    try {
      final String path =
          '${EndPoint.hostelAdmissionsUrl}$clientId/hostel/student-attendance';

      final queryParams = <String, dynamic>{
        'status_filter': status,
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (search != null && search.trim().isNotEmpty) {
        queryParams['k'] = search.trim();
      }

      final response = await _service.getRequest(
        path,
        queryParameters: queryParams,
      );

      return StudentAttendenceModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<StudentCountModel?> getHostelAttendanceCount({
    required String clientId,
  }) async {
    String countUrl =
        '${EndPoint.hostelAdmissionsUrl}$clientId/hostel-attendance/count';

    try {
      final response = await _service.getRequest(countUrl);
      final data = response['data'];
      final isCountShape = data is Map<String, dynamic> &&
          data.containsKey('present') &&
          data.containsKey('absent') &&
          data.containsKey('total');
      return StudentCountModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<GetHostelCourcesModel?> getAllHostelCources({
    required String clientId,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.getAllHostelCourcesUrl}$clientId",
        queryParameters: data,
      );
      return GetHostelCourcesModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<GetDivisionModel?> getdevision({
    required String clientId,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.getdivisionUrl}$clientId/division",
        queryParameters: data,
      );
      return GetDivisionModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<GetClassesModel?> getclasses({
    required String clientId,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.getClassesUrl}$clientId",
        queryParameters: data,
      );
      return GetClassesModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }
}
