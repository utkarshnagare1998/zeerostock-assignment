
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../certificates/model/payment_provider_model.dart';
import '../model/admission_seation_model.dart';
import '../model/fees_details_model.dart';
import '../model/fees_details_reponse_components_model.dart';
import '../model/fees_payment_history_model.dart';

class FeesRepo {
  static final _instance = FeesRepo._internal();
  FeesRepo._internal();
  factory FeesRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  /// get leave master data
  Future<FeesDetailsModelResponse?> getFeesDetails(
      {required Map<String, dynamic> data}) async {
    try {
      FeesDetailsModelResponse? feesDetailsModelResponse;
      final response = await _service.getRequest(
        EndPoint.getFeesDetailsUrl,
        queryParameters: data,
      );
      feesDetailsModelResponse = FeesDetailsModelResponse.fromJson(response);
      return feesDetailsModelResponse;
    } catch (e) {
      return null;
    }
  }
   Future<FeesDetailsModelResponseComponents?> getFeesDetailsComponnents(
      {required String templeteId, required Map<String, dynamic> data}) async {
    try {
      FeesDetailsModelResponseComponents? feesDetailsModelResponseComponents;
      final response = await _service.getRequest(
        "${EndPoint.getFeesDetailsUrlComponents}$templeteId",
        queryParameters: data,
      );
      feesDetailsModelResponseComponents = FeesDetailsModelResponseComponents.fromJson(response);
      return feesDetailsModelResponseComponents;
    } catch (e) {
      return null;
    }
  }


Future<Map<String, dynamic>> initialPayment({required Map<String, dynamic> data}) async {
  try {
    final response = await _service.postRequest(EndPoint.initicalPaymentUrl, body: data);
    LoggerService.log("Initial Payment Response: $response");
    return response;
  } catch (e) {
    LoggerService.log("Error in initialPayment: $e");
    throw e;  
  }
}
// Update in fees_repo.dart
Future<FeesPaymentHistoryResponse?> getFeesPaymentHistory({
    required Map<String, dynamic> data,
  required String clientId,
}) async {
  try {
    final response = await _service.getRequest(
      "${EndPoint.getFeesPaymentHistoryUrl}/$clientId/payment/history",
      queryParameters: data
    );
    
    return FeesPaymentHistoryResponse.fromJson(response);
  } catch (e) {
    LoggerService.log("Error in getFeesPaymentHistory: $e");
    return null;
  }
}
// Fixed Repository Method
Future<AcademicSessionData?> getAcademicSessions({
  required String clientId,
  int page = 1,
  int limit = 10,
}) async {
  try {
    LoggerService.log("appi calling");
    final response = await _service.getRequest(
      EndPoint.academicSectionUrl,
      queryParameters: {
        'client_id': clientId,
        'page': page.toString(),
        'limit': limit.toString(),
      },
    );
    
    LoggerService.log("Academic Sessions Response: $response");
    return AcademicSessionData.fromJson(response);
  } catch (e) {
    LoggerService.log("Error fetching academic sessions: $e");
    return null;
  }
}

  Future<PaymentProviderGatewayResponse?> getPaymentProviderGateway(
      ) async {
    try {
      PaymentProviderGatewayResponse? providerGatewayResponse;
      final response = await _service.getRequest(
        EndPoint.paymentProviderGatewayUrl,
      );
      providerGatewayResponse =
          PaymentProviderGatewayResponse.fromJson(response);
      return providerGatewayResponse;
    } catch (e) {
      return null;
    }
  }


}
