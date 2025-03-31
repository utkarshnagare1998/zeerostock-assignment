import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/regulation_request_response_model.dart';

class RegulationRepo {
  static final _instance = RegulationRepo._internal();
  RegulationRepo._internal();
  factory RegulationRepo() {
    return _instance;
  }
  NetworkService _service = getIt<NetworkService>();

  /// get leave master data
  Future<RegulationRequestResponseModel?> getAllRegulizationRequests(
      {required Map<String, dynamic> data}) async {
    try {
      RegulationRequestResponseModel? regulationRequestResponseModelData;
      final response = await _service.getRequest(
        EndPoint.regulizationPendingRequestUrl,
        queryParameters: data,
      );
      regulationRequestResponseModelData = RegulationRequestResponseModel.fromJson(response);
      return regulationRequestResponseModelData;
    } catch (e) {
      return null;
    }
  }

  // Add this method to your LeaveRequestRepo class
Future<bool> updateRegulizationRequest({required Map<String, dynamic> data,required String regulizationId}) async {
  try {
    final response = await _service.putRequest("${EndPoint.regulizationApproveRejectUrl}$regulizationId",body: data);
    return true;
  } catch (e) {
    return false;
  }
}
}
