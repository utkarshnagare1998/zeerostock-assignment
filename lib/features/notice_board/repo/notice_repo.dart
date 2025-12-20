import 'package:office_book_app/features/notice_board/model/get_active_notices.dart'
    as active_model;
import 'package:office_book_app/features/notice_board/model/get_all_notices.dart'
    as all_model;
import 'package:office_book_app/features/notice_board/model/get_all_notices.dart';

import '../../../../utils/dependency_locator.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/networks/end_point.dart';
import '../../../../utils/networks/network_service.dart';
import '../model/get_active_notices.dart';

abstract class INoticeRep {
  Future<GetAllNotices?> getAllNotices({
    required String clientId,
    int page,
    int limit,
    String? searchQuery,
  });
  Future<GetActiveNotices?> getActiveNotices({
    required String clientId,
    int page,
    int limit,
    String? searchQuery,
  });
  Future<String?> getPresignedUrl({required String noticeKey});
}

class NoticeRepo implements INoticeRep {
  static final _instance = NoticeRepo._internal();
  NoticeRepo._internal();
  factory NoticeRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<GetAllNotices?> getAllNotices({
    required String clientId,
    int page = 1,
    int limit = 10,
    String? searchQuery,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (searchQuery != null && searchQuery.isNotEmpty) {
        queryParams['k'] = searchQuery;
      }

      final response = await _service.getRequest(
        "${EndPoint.getAllNoticesUrl}$clientId",
        queryParameters: queryParams,
      );

      if (response == null) return null;

      return GetAllNotices.fromJson(response);
    } catch (e, stackTrace) {
      LoggerService.error("Error in getAllNotices: $e");
      LoggerService.error("Stack trace: $stackTrace");
      return null;
    }
  }

  @override
  Future<GetActiveNotices?> getActiveNotices({
    required String clientId,
    int page = 1,
    int limit = 10,
    String? searchQuery,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
        'status': 'active',
      };

      if (searchQuery != null && searchQuery.isNotEmpty) {
        queryParams['k'] = searchQuery;
      }

      final response = await _service.getRequest(
        "${EndPoint.getAllNoticesUrl}$clientId",
        queryParameters: queryParams,
      );

      if (response == null) return null;

      return GetActiveNotices.fromJson(
          response );
    } catch (e, stackTrace) {
      LoggerService.error("Error in getActiveNotices: $e");
      LoggerService.error("Stack trace: $stackTrace");
      return null;
    }
  }

  Future<String?> getPresignedUrl({
    required String noticeKey,
  }) async {
    try {
      LoggerService.log("Requesting presigned URL for document: $noticeKey");

      final response = await _service.postRequest(
        "/auth/api/notices/presigned-url",
        body: {"key": noticeKey},
      );

      if (response != null && response['data'] != null) {
        LoggerService.log("Presigned URL received: ${response['data']}");
        return response['data'];
      }

      LoggerService.error("Failed to get presigned URL - no data in response");
      return null;
    } catch (e) {
      LoggerService.error("Failed to get presigned URL: $e");
      return null;
    }
  }
}
