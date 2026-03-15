import '../../../../utils/dependency_locator.dart';
import '../../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/employee_pip_model.dart' hide Pip;
import '../model/get_pip_permission_model.dart';

abstract class IPipRepo {
  Future<EmployeePip?> getAllPip({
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

  Future<Map<String, dynamic>?> submitTaskFeedback({
    required String clientId,
    required String taskId,
    required String feedback,
    required String date,
    List<String>? attachments,
  });

  Future<Map<String, dynamic>?> uploadPipAttachment({
    required String clientId,
    required String pipId,
    required String? filePath,
  });

  Future<EmployeePip?> getAllPipForTaskOpen({required String clientId});
}

class EmployeePipRepo implements IPipRepo {
  static final EmployeePipRepo _instance = EmployeePipRepo._internal();
  factory EmployeePipRepo() => _instance;
  EmployeePipRepo._internal();

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<EmployeePip?> getAllPip({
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
      final payload = response is Map && response['data'] is Map
          ? response['data']
          : response;
      if (payload is! Map<String, dynamic>) return null;

      final parsed = EmployeePip.fromJson(payload);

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
      if (response == null) return null;
      final payload = response is Map && response['data'] is Map
          ? response['data']
          : response;
      if (payload is! Map<String, dynamic>) return null;
      return Pip.fromJson(payload);
    } catch (e) {
      return null;
    }
  }
  @override
  Future<Map<String, dynamic>?> submitTaskFeedback({
    required String clientId,
    required String taskId,
    required String feedback,
    required String date,
    List<String>? attachments,
  }) async {
    try {
      final response = await _service.putRequest(
        "${EndPoint.getAllEmployeePIP}$clientId/task/$taskId",
        body: {
          "feedback": feedback,
          "date": date,
          if (attachments != null && attachments.isNotEmpty) ...{
            "attachments": attachments,
            "attachment": attachments,
            "proof": attachments,
            "proofs": attachments,
          },
        },
      );

      if (response is Map<String, dynamic>) {
        return response;
      }
      return {"success": true};
    } catch (e) {
      return {
        "success": false,
        "error": e.toString(),
      };
    }
  }

  @override
  Future<Map<String, dynamic>?> uploadPipAttachment({
    required String clientId,
    required String pipId,
    required String? filePath,
  }) async {
    if (filePath == null || filePath.isEmpty) return null;
    try {
      final response = await _service.postFileRequest(
        "${EndPoint.getAllEmployeePIP}$clientId/pip/$pipId/attachments",
        filePath: filePath,
      );

      if (response is Map<String, dynamic>) return response;
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<EmployeePip?> getAllPipForTaskOpen({required String clientId}) async {
    return getAllPip(clientId: clientId, page: 1, limit: 1000);
  }
}

  

