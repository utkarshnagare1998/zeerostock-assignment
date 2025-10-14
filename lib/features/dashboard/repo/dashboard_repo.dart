    import 'dart:developer';

    import 'package:dio/dio.dart';

    import '../../../utils/dependency_locator.dart';
    import '../../../utils/networks/end_point.dart';
    import '../../../utils/networks/network_service.dart';
    import '../model/attendance_response_model.dart';
import '../model/shift_response_model.dart';


    abstract class IDashboardRepo {
  Future<Map<String, dynamic>> puntchInOut({required Map<String, dynamic> data});
  Future<AttendenaceResponseModel?> getAttendanceData({required Map<String, dynamic> data});
  Future<bool> regulationalRequest({required Map<String, dynamic> data});
  Future<bool> applyCompOff({required Map<String, dynamic> data});
    Future<ShiftResponseModel?> getShiftData({required String clientId ,required String userId  });

}


class DashboardRepo implements IDashboardRepo {
  static final _instance = DashboardRepo._internal();
  DashboardRepo._internal();
  factory DashboardRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<Map<String, dynamic>> puntchInOut({required Map<String, dynamic> data}) async {
    try {
      final response =
          await _service.postRequest(EndPoint.attendanceInOut, body: data);
      log("Punch In/Out Response: $response");
      return response;
    } catch (e) {
      log("Error in punchInOut: $e");

      // ignore: deprecated_member_use
      if (e is DioError && e.response != null) {
        final responseData = e.response!.data;
        log("Error response: $responseData");
        if (responseData is Map && responseData.containsKey('message')) {
          return {"success": false, "message": responseData['message']};
        }
      }
      return {
        "success": false,
        "message": "An unexpected error occurred. Please try again."
      };
    }
  }

  @override
  Future<AttendenaceResponseModel?> getAttendanceData({required Map<String, dynamic> data}) async {
    try {
      final response = await _service.getRequest(
        EndPoint.attendanceGetUrl,
        queryParameters: data,
        baseUrl: EndPoint.appBaseUrl,
      );
      return AttendenaceResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> regulationalRequest({required Map<String, dynamic> data}) async {
    try {
      await _service.postRequest(EndPoint.regulizationRequestUrl, body: data);
      return true;
    } on DioException catch (dioError) {
      throw dioError;
    } catch (e) {
      throw Exception("Unknown error: $e");
    }
  }

  @override
  Future<bool> applyCompOff({required Map<String, dynamic> data}) async {
    try {
      await _service.postRequest(EndPoint.compOffUrl, body: data);
      return true;
    } on DioException catch (dioError) {
      throw dioError;
    } catch (e) {
      throw Exception("Unknown error: $e");
    }
  }

  @override
  Future<ShiftResponseModel?> getShiftData({required String clientId ,required String userId  }) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.shiftGetUrl}$clientId/users/$userId",
      );
      return ShiftResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }
}
