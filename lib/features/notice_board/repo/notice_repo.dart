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
  });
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
  }) async {
    try {
      final Map<String, dynamic> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };

      final response = await _service.getRequest(
        "${EndPoint.getAllNoticesUrl}$clientId/notices",
        queryParameters: queryParams,
      );

      return NoticeResponse.fromJson(response);
    } catch (e) {
      LoggerService.error("Error fetching gatepasses: $e");
      return null;
     } }
  }