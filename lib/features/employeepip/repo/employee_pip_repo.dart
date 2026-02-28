import '../../../../utils/dependency_locator.dart';
import '../../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/employee_pip_model.dart' hide Pip;
import '../model/get_pip_permission_model.dart';

abstract class IPipRepo {
  Future<Welcome?> getAllPip({
    required String clientId,
    int page,
    int limit,
    String? searchQuery,
  });
  Future<GetPipPermissionModel?> checkPipPermission({required String clientId});

  Future<Pip?> getPipById({
    required String clientId,
    required String pipId,
  });

  Future<bool> submitTaskFeedback({
    required String clientId,
    required String taskId,
    required String feedback,
    required String date,
  });
}

class EmployeePipRepo implements IPipRepo {
  static final EmployeePipRepo _instance = EmployeePipRepo._internal();
  factory EmployeePipRepo() => _instance;
  EmployeePipRepo._internal();

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<Welcome?> getAllPip({
    required String clientId,
    int page = 1,
    int limit = 10,
    String? searchQuery,
  }) async {
    try {
      final queryParams = {
        "page": page.toString(),
        "limit": limit.toString(),
        if (searchQuery != null && searchQuery.isNotEmpty) "k": searchQuery,
      };

      final endpoint = "${EndPoint.getAllEmployeePIP}$clientId/myown";
      final response = await _service.getRequest(
        endpoint,
        queryParameters: queryParams,
      );

      if (response == null) return null;

      final parsed = Welcome.fromJson(response);

      return parsed;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<GetPipPermissionModel?> checkPipPermission(
      {required String clientId}) async {
    try {
      final response = await _service.getRequest(
          '${EndPoint.getPipPermissonUrl}$clientId/check-hostel-permission');

      if (response == null) return null;

      return GetPipPermissionModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Pip?> getPipById({
    required String clientId,
    required String pipId,
  }) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.getAllEmployeePIP}$clientId/pip/$pipId",
      );
      return Pip.fromJson(response);
    } catch (e) {
      return null;
    }
  }
  @override
  Future<bool> submitTaskFeedback({
    required String clientId,
    required String taskId,
    required String feedback,
    required String date,
  }) async {
      final response = await _service.putRequest(
        "${EndPoint.getAllEmployeePIP}$clientId/task/$taskId",
        body: {
          "feedback": feedback,
          "date": date,
        },
      );

      if (response is Map<String, dynamic>) {
        if (response["success"] == false) return false;
        return true;
      }
      // Some APIs return empty body (204/200 with null) on successful PUT.
      return true;
    } 
}

  

