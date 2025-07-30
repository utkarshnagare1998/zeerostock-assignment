
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/get_approve_certificate_response_model.dart';
import '../model/get_request_certificate_response_model.dart';
import '../model/payment_provider_model.dart';
abstract class ICertificateRepo {
  Future<GetApproveCertificateResponse?> getApproveCertificate({required String clientId});
  Future<PaymentProviderGatewayResponse?> getPaymentProviderGateway();
  Future<GetRequestCertificateResponse?> getRequestCertificate({required Map<String, dynamic> data});
  Future<bool> requestCertificate({required Map<String, dynamic> data, required String clientId});
  Future<String?> requestCertificatePayment({required Map<String, dynamic> data});
}


class CertificateRepo implements ICertificateRepo {
  static final CertificateRepo _instance = CertificateRepo._internal();
  CertificateRepo._internal();
  factory CertificateRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<GetApproveCertificateResponse?> getApproveCertificate({required String clientId}) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.createrequestCertificateUrl}$clientId/myown",
      );
      return GetApproveCertificateResponse.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<PaymentProviderGatewayResponse?> getPaymentProviderGateway() async {
    try {
      final response = await _service.getRequest(EndPoint.paymentProviderGatewayUrl);
      return PaymentProviderGatewayResponse.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<GetRequestCertificateResponse?> getRequestCertificate({required Map<String, dynamic> data}) async {
    try {
      final response = await _service.getRequest(
        EndPoint.getAllCertificatesUrl,
        queryParameters: data,
      );
      return GetRequestCertificateResponse.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> requestCertificate({required Map<String, dynamic> data, required String clientId}) async {
    try {
      await _service.postRequest("${EndPoint.createrequestCertificateUrl}/$clientId", body: data);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<String?> requestCertificatePayment({required Map<String, dynamic> data}) async {
    try {
      final response = await _service.postRequest(EndPoint.paymentInitialCertificateUrl, body: data);
      if (response['success'] == true && response['payment_url'] != null) {
        return response['payment_url'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
