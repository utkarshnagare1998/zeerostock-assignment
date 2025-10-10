// holiday_repo.dart
import 'package:dio/dio.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/network_service.dart';
import '../model/holiday_response_model.dart';

class HolidayRepo {
  static final _instance = HolidayRepo._internal();
  HolidayRepo._internal();
  factory HolidayRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  Future<HolidayResponse?> getAllHolidays({
    required String clientId,
    required String page,
    required String limit,
    String? year,
  }) async {
    try {
      final queryParams = {
        'page': page,
        'limit': limit,
        if (year != null) 'year': year,
      };

      final response = await _service.getRequest(
        '/auth/api/holidays/client/$clientId',
        queryParameters: queryParams,
      );
        return HolidayResponse.fromJson(response);
    } on DioException catch (e) {
      if (e.response != null) {
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Holiday?> createHoliday({
    required String name,
    required String date,
    required String clientId,
    String? type,
    String? locationId,
    String? departmentId,
    String? description,
  }) async {
    try {
      final data = {
        'name': name,
        'date': date,
        'client_id': clientId,
        if (type != null) 'type': type,
        if (locationId != null) 'location_id': locationId,
        if (departmentId != null) 'department_id': departmentId,
        if (description != null) 'description': description,
      };

      final response = await _service.postRequest('/holidays', body: data);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Holiday.fromJson(response.data['holiday']);
      } else {
        LoggerService.error('❌ Failed to create holiday: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      LoggerService.error('❌ Error in createHoliday: $e');
      return null;
    }
  }

  Future<bool> deleteHoliday(String holidayId) async {
    try {
      final response = await _service.deleteRequest('/holidays/$holidayId');

      if (response.statusCode == 200 || response.statusCode == 204) {
        LoggerService.log('✅ Holiday deleted successfully');
        return true;
      } else {
        LoggerService.error('❌ Failed to delete holiday: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      LoggerService.error('❌ Error in deleteHoliday: $e');
      return false;
    }
  }
}