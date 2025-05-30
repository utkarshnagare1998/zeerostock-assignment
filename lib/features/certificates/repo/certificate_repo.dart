import 'package:get/get_connect/http/src/request/request.dart';
import 'package:office_book_app/features/certificates/model/get_request_certificate_response_model.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/get_approve_certificate_response_model.dart';
import '../model/payment_provider_model.dart';

class CertificateRepo {
  static final _instance = CertificateRepo._internal();
  CertificateRepo._internal();
  factory CertificateRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  /// get leave master data
  Future<GetApproveCertificateResponse?> GetApproveCertificate(
      {required Map<String, dynamic> data}) async {
    try {
      GetApproveCertificateResponse? getApproveCertificateResponse;
      final response = await _service.getRequest(
        EndPoint.getApprovedCertificateUrl,
        queryParameters: data,
      );
      getApproveCertificateResponse =
          GetApproveCertificateResponse.fromJson(response);
      return getApproveCertificateResponse;
    } catch (e) {
      return null;
    }
  }

  /// get leave master data
  Future<PaymentProviderGatewayResponse?> GetPaymentProviderGateway(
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

  Future<GetRequestCertificateResponse?> GetRequestCertificate(
      {required Map<String, dynamic> data}) async {
    try {
      GetRequestCertificateResponse? getRequestCertificateResponse;
      final response = await _service.getRequest(
        EndPoint.getAllCertificatesUrl,
        queryParameters: data,
      );
      getRequestCertificateResponse =
          GetRequestCertificateResponse.fromJson(response);
      return getRequestCertificateResponse;
    } catch (e) {
      return null;
    }
  }

    // Verify OTP API
  Future<bool> requestCertificate({required Map<String, dynamic> data}) async {
    try {
    await _service
          .postRequest(EndPoint.createrequestCertificateUrl, body: data);
      return true;
    } catch (e) {
      return false;
    }
  }
Future<String?> requestCertificatePayment({required Map<String, dynamic> data}) async {
  try {
    final response = await _service.postRequest(EndPoint.paymentInitialCertificateUrl, body: data);

    // Check if response has payment_url
    if (response['success'] == true && response['payment_url'] != null) {
      return response['payment_url'];
    }
    return null;
  } catch (e) {
    return null;
  }
}
  }
