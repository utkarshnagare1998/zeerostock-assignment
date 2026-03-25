import 'package:get_storage/get_storage.dart';
import '../model/get_academic_session_model.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../certificates/model/payment_provider_model.dart';
import '../model/admission_pending_fees_model.dart';
import '../model/admission_seation_model.dart';
import '../model/fees_details_model.dart';
import '../model/fees_details_reponse_components_model.dart';
import '../model/fees_payment_history_model.dart';

abstract class IFeesRepo {
  Future<FeesDetailsModelResponse?> getFeesDetails(
      {required Map<String, dynamic> data});
  Future<FeesDetailsModelResponseComponents?> getFeesDetailsComponnents(
      {required String templeteId, required Map<String, dynamic> data});
  Future<Map<String, dynamic>> initialPayment(
      {required Map<String, dynamic> data});
  Future<FeesPaymentHistoryResponse?> getFeesPaymentHistory(
      {required Map<String, dynamic> data, required String clientId, String? academicSessionId});
  Future<AcademicSessionData?> getAcademicSessions(
      {required String clientId, int page, int limit});
  Future<PaymentProviderGatewayResponse?> getPaymentProviderGateway();
  Future<AdmissionPendingFeesModel?> getPendingFees(
      {required Map<String, dynamic> data, String? admissionId});
  Future<GetAcademicSessionModel?> getAcademicSessionss({String? clientId});
  Future<dynamic> deleteInstallment({required String installmentId});
}

class FeesRepo implements IFeesRepo {
  static final _instance = FeesRepo._internal();
  FeesRepo._internal();
  factory FeesRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();
  String? clientId =GetStorage().read(LocalStorageKeyStrings.clientId.toString());
  @override
  Future<FeesDetailsModelResponse?> getFeesDetails(
      {required Map<String, dynamic> data}) async {
    try {
      FeesDetailsModelResponse? feesDetailsModelResponse;
      final response = await _service.getRequest(
        "${EndPoint.getFeesDetailsUrl}$clientId/getalldetails",
        queryParameters: data,
      );
      feesDetailsModelResponse = FeesDetailsModelResponse.fromJson(response);
      return feesDetailsModelResponse;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<FeesDetailsModelResponseComponents?> getFeesDetailsComponnents(
      {required String templeteId, required Map<String, dynamic> data}) async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      FeesDetailsModelResponseComponents? feesDetailsModelResponseComponents;
      final response = await _service.getRequest(
        "${EndPoint.getFeesDetailsUrlComponents}client/$clientId/template/$templeteId",
      );
      feesDetailsModelResponseComponents =
          FeesDetailsModelResponseComponents.fromJson(response);
      return feesDetailsModelResponseComponents;
    } catch (e) {
      return null;
    }
  }

  @override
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

  @override
  Future<FeesPaymentHistoryResponse?> getFeesPaymentHistory(
      {required Map<String, dynamic> data, required String clientId, String? academicSessionId}) async {
    try {
      final queryParams = Map<String, dynamic>.from(data);
      if (academicSessionId != null && academicSessionId.isNotEmpty) {
        queryParams['academic_session'] = academicSessionId;
      }

      final response = await _service.getRequest(
          "${EndPoint.getFeesPaymentHistoryUrl}$clientId/payment/history",
          queryParameters: queryParams);

      return FeesPaymentHistoryResponse.fromJson(response);
    } catch (e) {
      LoggerService.log("Error in getFeesPaymentHistory: $e");
      return null;
    }
  }

  @override
  Future<AcademicSessionData?> getAcademicSessions(
      {required String clientId, int page = 1, int limit = 10}) async {
    try {
      LoggerService.log("appi calling");
      final response = await _service.getRequest(
       "${ EndPoint.academicSectionUrl}/client/$clientId",
        queryParameters: {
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

  @override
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

  @override
  Future<AdmissionPendingFeesModel?> getPendingFees(
      {required Map<String, dynamic> data, String? admissionId}) async {
    try {
      AdmissionPendingFeesModel? admissionPendingFeesModel;
      final response = await _service.getRequest(
        "${EndPoint.getFeesDetailsUrl}$clientId/admission/$admissionId/pending-fees",
        queryParameters: data,
      );
      admissionPendingFeesModel = AdmissionPendingFeesModel.fromJson(response);
      return admissionPendingFeesModel;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<GetAcademicSessionModel?> getAcademicSessionss(
      {String? clientId}) async {
    try {
      GetAcademicSessionModel? getAcademicSessionModel;
      final response = await _service.getRequest(
        "${EndPoint.academicSessionUrl}$clientId/academic-sessions",
      );
      getAcademicSessionModel = GetAcademicSessionModel.fromJson(response);
      return getAcademicSessionModel;
    } catch (e) {
      return null;
    }
  }
  @override
  Future<dynamic> deleteInstallment({required String installmentId}) async {
    try {
      final response = await _service.deleteRequest(
        "${EndPoint.deleteFeesDetails}$installmentId",
      );
      return response;
    } catch (e) {
      LoggerService.log("Error in delete Installment: $e");
      return null;
    }
  }
}
