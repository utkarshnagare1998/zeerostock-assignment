import 'package:dio/dio.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/get_approve_certificate_response_model.dart';
import '../model/get_request_certificate_response_model.dart';
import '../model/payment_provider_model.dart';
abstract class ICertificateRepo {
  Future<GetApproveCertificateResponse?> getApproveCertificate({required String clientId,  int? page,
    int? pageSize,});
  Future<PaymentProviderGatewayResponse?> getPaymentProviderGateway();
  Future<GetRequestCertificateResponse?> getRequestCertificate({required String clientId});
  Future<Map<String, dynamic>> requestCertificate({required Map<String, dynamic> data, required String clientId});
  Future<String?> requestCertificatePayment({required Map<String, dynamic> data});
   Future<bool> deleteCertificate(
      {required String clientId, required String requestId});
  }


class CertificateRepo implements ICertificateRepo {
  static final CertificateRepo _instance = CertificateRepo._internal();
  CertificateRepo._internal();
  factory CertificateRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  String _extractMessage(dynamic data, String fallback) {
    if (data is Map) {
      for (final key in const ['message', 'error', 'detail']) {
        final value = data[key];
        if (value != null) {
          final text = value.toString();
          if (text.isNotEmpty) return text;
        }
      }
    } else if (data is String && data.isNotEmpty) {
      return data;
    }
    return fallback;
  }

  @override
  Future<GetApproveCertificateResponse?> getApproveCertificate({required String clientId,  int? page,
    int? pageSize,}) async {
    try {
      final queryParams = <String, dynamic>{};

      // Add pagination parameters
      if (page != null) queryParams["page"] = page.toString();
      if (pageSize != null) queryParams["limit"] = pageSize.toString();
      final response = await _service.getRequest(
        "${EndPoint.createrequestCertificateUrl}$clientId/myown",queryParameters: queryParams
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
  Future<GetRequestCertificateResponse?> getRequestCertificate({required String clientId}) async {
   final queryParams = {
        "page": "1",
        "limit": "100"
      }; 
    try {
      final response = await _service.getRequest(
       "${ EndPoint.getAllCertificatesUrl}/client/$clientId/", queryParameters: queryParams);
      return GetRequestCertificateResponse.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Map<String, dynamic>> requestCertificate({required Map<String, dynamic> data, required String clientId}) async {
    try {
      final response = await _service.postRequest("${EndPoint.createrequestCertificateUrl}$clientId", body: data);
      final message = _extractMessage(response, 'Certificate request submitted successfully');
      return {"success": true, "message": message};
    } on DioException catch (e) {
      final message = _extractMessage(e.response?.data, 'Failed to submit certificate request');
      return {"success": false, "message": message};
    } catch (e) {
      return {"success": false, "message": 'Failed to submit certificate request'};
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

  @override
  Future<bool> deleteCertificate(
      {required String clientId, required String requestId}) async {
    try {
       await _service.deleteRequest(
          "${EndPoint.deleteCertificate}$clientId/request/$requestId");
      return true;
    } on DioException catch (e) {
      final errorMessage = e.response?.data['error'] ?? 'Something went wrong';
      LoggerService.error("API Error: $errorMessage");
      throw errorMessage;
    } catch (e) {
      LoggerService.error("Unexpected Error: $e");
      throw 'Failed to delete gatepass';
    }
  }
}
