import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/regulation_request_response_model.dart';

abstract class IRegulationRepo {
  Future<RegulationRequestResponseModel?> getAllRegulizationRequests({
    required Map<String, dynamic> data,
  });

  Future<bool> updateRegulizationRequest({
    required Map<String, dynamic> data,
    required String clientId,
    required List<String> ids,
  });
}


class RegulationRepo implements IRegulationRepo {
  static final RegulationRepo _instance = RegulationRepo._internal();
  RegulationRepo._internal();
  factory RegulationRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<RegulationRequestResponseModel?> getAllRegulizationRequests({
    required Map<String, dynamic> data,
  }) async {
    try {
      // Build new URL: /auth/api/regularizations/client/{clientId}/pending
      final String clientId = data.remove('client_id')?.toString() ?? '';
      final String path = '${EndPoint.regulizationPendingRequestBase}$clientId/pending';
      final response = await _service.getRequest(
        path,
        queryParameters: data,
      );
      return RegulationRequestResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> updateRegulizationRequest({
    required Map<String, dynamic> data,
    required String clientId,
    required List<String> ids,
  }) async {
    await _service.putRequest(
      "${EndPoint.regulizationApproveRejectUrl}$clientId/approve",
      body: {
        "ids": ids,
        "status": data["status"],
        "cancel_reason":data["reason"]
      },
    );
    return true;
  }
}
