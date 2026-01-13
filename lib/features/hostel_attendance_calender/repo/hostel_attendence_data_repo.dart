import 'package:office_book_app/features/hostel_attendance_calender/model/hostel_attendance_response_model.dart';
import 'package:office_book_app/features/hostel_attendance_calender/model/hostel_permission_response_model.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/logger_service.dart';

class HostelAttendenceDataRepo {
  static final _instance = HostelAttendenceDataRepo._internal();
  HostelAttendenceDataRepo._internal();
  factory HostelAttendenceDataRepo() {
    return _instance;
  }
  
  final NetworkService _service = getIt<NetworkService>();
  
  Future<HostelAttendanceResponseModel?> getHostelAttendenceDetailsData({
    required String clientId,
    Map<String, dynamic>? data
  }) async {
    try {
      final url = "${EndPoint.hostelAttendanceDetailsUrl}/$clientId/hostel-attendance/myown";      
      final response = await _service.getRequest(
        url,
        queryParameters: data,
      );
      
      if (response == null) {
        LoggerService.error("Response is null");
        return null;
      }
      
     
      if (response['data'] != null) {
        if (response['data'] is List) {
        } else if (response['data'] is Map) {
        }
      } else {
      }
      
      HostelAttendanceResponseModel feesDetailsModelResponse;
      feesDetailsModelResponse = HostelAttendanceResponseModel.fromJson(response);
            
      return feesDetailsModelResponse;
    } catch (e, stackTrace) {
      LoggerService.error("Error in getHostelAttendenceDetailsData: $e");
      LoggerService.error("Stack trace: $stackTrace");
      return null;
    }
  }

  Future<HostelPermissionResponseModel?> checkHostelPermission({
    required String clientId,
  }) async {
    try {
      final url = "${EndPoint.hostelAttendanceDetailsUrl}/$clientId/check-hostel-permission";      
      final response = await _service.getRequest(url);
      
      if (response == null) {
        return null;
      }
      
      return HostelPermissionResponseModel.fromJson(response);
    } catch (e, stackTrace) {
      LoggerService.error("Error in checkHostelPermission: $e");
      LoggerService.error("Stack trace: $stackTrace");
      return null;
    }
  }
}