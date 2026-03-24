import 'package:get_storage/get_storage.dart';
import '../../../certificates/model/payment_provider_model.dart';
import '../model/hostel_fee_admission.dart';
import '../model/hostel_fee_details_model.dart';
import '../model/hostel_fee_payment_history.dart';
import '../model/hostel_fee_response.dart';
import '../../../../utils/dependency_locator.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/networks/end_point.dart';
import '../../../../utils/networks/network_service.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../model/hostel_fees_total_calculetion_model.dart';

class HostelFeesRepo {
  static final _instance = HostelFeesRepo._internal();
  HostelFeesRepo._internal();
  factory HostelFeesRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  /// get leave master data
  Future<FeesDetailsModelResponse?> getFeesDetails(
      {required Map<String, dynamic> data}) async {
    try {
     String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      FeesDetailsModelResponse? feesDetailsModelResponse;
      final response = await _service.getRequest(
      "${ EndPoint.getFeesDetailsUrl}$clientId/getalldetails",
        queryParameters: data,
      );
      feesDetailsModelResponse = FeesDetailsModelResponse.fromJson(response);
      return feesDetailsModelResponse;
    } catch (e) {
      return null;
    }
  }
 Future<HostelFeesTotalResponceModel?> getFeesTotalDetails({required  String ?clientId,String? addmitionId}) async {
  try {
    final response = await _service.getRequest("${EndPoint.getFeesTotalDetailsUrl}$clientId/admission/$addmitionId/fees/summary",);
    if (response != null && response["success"] == true) {
      return HostelFeesTotalResponceModel.fromJson(response);
    } else {
      return null;
    }
  } catch (e) {
    rethrow;
  }
}

  Future<FeesDetailsModelResponseComponents?> getFeesDetailsComponnents(
      {required String templeteId, required Map<String, dynamic> data}) async {
    try {
      FeesDetailsModelResponseComponents? feesDetailsModelResponseComponents;
      final response = await _service.getRequest(
        "${EndPoint.getFeesDetailsUrlComponents}client/$templeteId",
        queryParameters: data,
      );
      feesDetailsModelResponseComponents =
          FeesDetailsModelResponseComponents.fromJson(response);
      return feesDetailsModelResponseComponents;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>> initialPayment(
      {required Map<String, dynamic> data}) async {
    try {
      final response =
          await _service.postRequest(EndPoint.initicalPaymentUrl, body: data);
      LoggerService.log("Initial Payment Response: $response");
      return response;
    } catch (e) {
      LoggerService.log("Error in initialPayment: $e");
      rethrow;
    }
  }

// Update in fees_repo.dart
  Future<FeesPaymentHistoryResponse?> getFeesPaymentHistory(
      {required Map<String, dynamic> data}) async {
    try {
      final response = await _service.getRequest(
        EndPoint.getFeesPaymentHistoryUrl,
        queryParameters: data,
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

  Future<PaymentProviderGatewayResponse?> getPaymentProviderGateway() async {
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
  Future<dynamic> deleteInstallment({required String installmentId}) async {
    try {
      final response = await _service.deleteRequest(
        "${EndPoint.deleteFeesDetails}$installmentId",
      );
      return response;
    } catch (e) {
      LoggerService.log("Error in deleteInstallment: $e");
      return null;
    }
  }
}
