import 'package:office_book_app/features/hostel_attendance_calender/model/hostel_attendance_response_model.dart';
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
      final response = await _service.getRequest(
        "${EndPoint.hostelAttendanceDetailsUrl}/$clientId/hostel-attendance/myown",
        queryParameters: data,
      );
      
      if (response == null) {
        LoggerService.error("Response is null");
        return null;
      }
      
      Map<String, dynamic> processedResponse = Map<String, dynamic>.from(response);
      
      if (processedResponse['data'] != null && 
          processedResponse['data']['hostel_details'] != null) {
        
        Map<String, dynamic> hostelDetails = processedResponse['data']['hostel_details'];
        
        if (hostelDetails['hostel_building'] == null) {
          hostelDetails['hostel_building'] = {
            'hostel_building_id': '',
            'name': ''
          };
        }
        
        if (hostelDetails['hostel_floor'] == null) {
          hostelDetails['hostel_floor'] = {
            'hostel_floor_id': '',
            'name': ''
          };
        }
        
        if (hostelDetails['hostel_room'] == null) {
          hostelDetails['hostel_room'] = {
            'hostel_room_id': 0,
            'room_name': ''
          };
        }
      }
      
      HostelAttendanceResponseModel? feesDetailsModelResponse;
      feesDetailsModelResponse = HostelAttendanceResponseModel.fromJson(processedResponse);
            
      return feesDetailsModelResponse;
    } catch (e, stackTrace) {
      LoggerService.error("Error in getHostelAttendenceDetailsData: $e");
      LoggerService.error("Stack trace: $stackTrace");
      return null;
    }
  }
}