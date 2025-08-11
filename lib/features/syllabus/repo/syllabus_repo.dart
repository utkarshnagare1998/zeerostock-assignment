import 'package:office_book_app/features/syllabus/model/syllabus_planner_model.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';

abstract class ISyllabusRepo {
  Future<SyllabusPlannerResponse?> getSyllabus({
    required String clientId,
    int? page,
    int? pageSize,
  });

  /// see here page size
}

class SyllabusRepo implements ISyllabusRepo {
  static final SyllabusRepo _instance = SyllabusRepo._internal();
  SyllabusRepo._internal();
  factory SyllabusRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<SyllabusPlannerResponse?> getSyllabus(
      {required String clientId, int? page, int? pageSize}) async {
    try {
      final queryParams = <String, dynamic>{};

      // Add pagination parameters
      if (page != null) queryParams["page"] = page.toString();
      if (pageSize != null) queryParams["limit"] = pageSize.toString();

      final response = await _service.getRequest(
        "${EndPoint.syllabusPlannerUrl}$clientId/myown",
        queryParameters: queryParams,
      );
      return SyllabusPlannerResponse.fromJson(response);
    } catch (e) {
      return null;
    }
  }
}
