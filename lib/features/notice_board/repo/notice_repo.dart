import 'package:office_book_app/features/notice_board/model/notice_model.dart';

import '../../../../utils/dependency_locator.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/networks/end_point.dart';
import '../../../../utils/networks/network_service.dart';

abstract class INoticeRep {
  Future<NoticeResponse?> getAllGatepasses({
    required String clientId,
    int page,
    int limit,
    String? status,
    String? searchQuery,
  });
  Future<String?> getPresignedUrl(
      {required String noticeKey});
}

class NoticeRepo implements INoticeRep {
  static final _instance = NoticeRepo._internal();
  NoticeRepo._internal();
  factory NoticeRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<NoticeResponse?> getAllGatepasses({
    required String clientId,
    int page = 1,
    int limit = 10,
    String? status,
    String? searchQuery,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
        LoggerService.log("📋 Adding status filter: $status");
      }

      if (searchQuery != null && searchQuery.isNotEmpty) {
        queryParams['k'] = searchQuery;
        LoggerService.log("🔍 Adding search query: '$searchQuery' (param: k)-----------------------------");
      }

      final baseUrl = "${EndPoint.getAllNoticesUrl}$clientId/notices";
      LoggerService.log("🌐 API Call Details:");
      LoggerService.log("   URL: $baseUrl");
      LoggerService.log("   Params: $queryParams");

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');
      LoggerService.log("   Full URL: $baseUrl?$queryString");

      final response = await _service.getRequest(
        baseUrl,
        queryParameters: queryParams,
      );

      if (response != null) {
        LoggerService.log("✅ API Response received");

        try {
          final noticeResponse = NoticeResponse.fromJson(response);
          LoggerService.log("📊 Response parsed successfully");
          LoggerService.log("   Success: ${noticeResponse.success}");
          LoggerService.log("   Message: ${noticeResponse.message}");
          LoggerService.log("   Total notices: ${noticeResponse.data.notices.length}");
          LoggerService.log("   Total items: ${noticeResponse.data.pagination.totalItems}");

          if (noticeResponse.data.notices.isNotEmpty) {
            LoggerService.log("📝 First few notices:");
            for (int i = 0; i < (noticeResponse.data.notices.length > 3 ? 3 : noticeResponse.data.notices.length); i++) {
              final notice = noticeResponse.data.notices[i];
              LoggerService.log("   ${i + 1}. ${notice.title} (${notice.status})");
            }
          }

          return noticeResponse;
        } catch (parseError) {
          LoggerService.error("❌ Error parsing response: $parseError");
          LoggerService.log("🔍 Raw response type: ${response.runtimeType}");
          LoggerService.log("🔍 Raw response keys: ${response is Map ? response.keys : 'Not a map'}");
          return null;
        }
      } else {
        LoggerService.log("❌ API returned null response");
        return null;
      }
    } catch (e) {
      LoggerService.error("💥 Network error in getAllGatepasses: $e");
      LoggerService.error("Stack trace: ${StackTrace.current}");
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
