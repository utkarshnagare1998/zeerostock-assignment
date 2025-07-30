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
    required String regulizationId,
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
      final response = await _service.getRequest(
        EndPoint.regulizationPendingRequestUrl,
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
    required String regulizationId,
  }) async {
    try {
      await _service.putRequest(
        "${EndPoint.regulizationApproveRejectUrl}$regulizationId",
        body: data,
      );
      return true;
    } catch (e) {
      return false;
    }
  }
}
