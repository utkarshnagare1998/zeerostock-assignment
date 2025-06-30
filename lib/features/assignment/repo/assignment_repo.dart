import 'dart:developer';
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../leave/model/get_manager_response_model.dart';
import '../model/assignment_model.dart';

class AssignmentRepo {
  // Singleton pattern
  static final _instance = AssignmentRepo._internal();
  factory AssignmentRepo() => _instance;
  AssignmentRepo._internal();
  
  final NetworkService _service = getIt<NetworkService>();

  // Get visitors with pagination and filter support
  Future<AssignmentResponseModel?> getAssignmentData({
    required String clientId,
    int? page,
    int? pageSize,
  }) async {
    try {
      // Build the endpoint URL with client_id in path
      // Using the exact endpoint structure from the curl command
      final String endpoint = "/auth/api/assignments/client/$clientId/myown";
      
      // Build query parameters
      final Map<String, dynamic> queryParams = {};
      if (page != null) queryParams["page"] = page.toString();
      if (pageSize != null) queryParams["pageSize"] = pageSize.toString();

      final response = await _service.getRequest(
        endpoint,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );
      
      return AssignmentResponseModel.fromJson(response);
    } catch (e) {
      log("Error fetching assignments: $e");
      return null;
    }
  }

}