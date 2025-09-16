import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/timetable/model/get_all_time_tebal_model.dart';
import 'package:office_book_app/features/timetable/model/time_table_lecture_data.dart';
import 'package:office_book_app/features/timetable/service/time_tebal_chapter_model.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';

/// Abstract Class (Interface)
abstract class ITimeTableRepo {
  Future<TimeTableResponseModel?> getTimeTable({required String? clientId});
  Future<ChapterDetailsResponseModel?> getChapterData(
      { String? chapterName});
  Future<bool> timeTableStatusUpdate(
      {String? clientId,
      String? lectureId,
      required Map<String, dynamic> data});

  Future<TimeTableLectureData?> getLectureData(
      {String? clientId, String? lectureId});
}

/// Repository Implementation
class TimeTableRepo implements ITimeTableRepo {
  static final _instance = TimeTableRepo._internal();
  TimeTableRepo._internal();
  factory TimeTableRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  /// Get TimeTable Data
  @override
  Future<TimeTableResponseModel?> getTimeTable(
      {required String? clientId}) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.timeTableUrl}$clientId/myown",
      );
      return TimeTableResponseModel.fromJson(response);
    } catch (e) {
      LoggerService.log("Error in getTimeTable: $e");
      return null;
    }
  }

  @override
  Future<ChapterDetailsResponseModel?> getChapterData(
      { String? chapterName}) async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {
        'subject':chapterName
      };
      final response = await _service.getRequest(
        "${EndPoint.timeTebalChapterUrl}$clientId",queryParameters: data
      );
      return ChapterDetailsResponseModel.fromJson(response);
    } catch (e) {
      LoggerService.log("Error in getTimeTable: $e");
      return null;
    }
  }

  @override
  Future<bool> timeTableStatusUpdate(
      {String? clientId, String? lectureId,required Map<String, dynamic> data}) async {
    try {
      await _service.putRequest(
          "${EndPoint.timeTableUrl}$clientId/lectures/$lectureId/status",body: data);

      return true;
    } on DioException catch (e) {
      String errorMessage = 'Something went wrong';

      if (e.response?.data != null) {
        final responseData = e.response!.data;
        if (responseData is Map<String, dynamic>) {
          errorMessage = responseData['message'] ?? responseData['error'] ?? 'Something went wrong';
        }
      }

      LoggerService.error("API Error: $errorMessage");
      throw errorMessage;
    } catch (e) {
      LoggerService.error("Unexpected Error: $e");
      throw 'Failed to update lecture status. Please try again.';
    }
  }

  @override
  Future<TimeTableLectureData?> getLectureData(
      {String? clientId, String? lectureId}) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.timeTableUrl}$clientId/lectures/$lectureId",
      );

      return TimeTableLectureData.fromJson(response);
    } catch (e) {
      LoggerService.log("Error in getLectureData: $e");
      return null;
    }
  }
}
