
import 'package:dio/dio.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/get_approve_certificate_response_model.dart';
import '../model/get_request_certificate_response_model.dart';
import '../model/payment_provider_model.dart';
abstract class ICertificateRepo {
  Future<GetApproveCertificateResponse?> getApproveCertificate({required String clientId,  int? page,
    int? pageSize,});
  Future<PaymentProviderGatewayResponse?> getPaymentProviderGateway();
  Future<GetRequestCertificateResponse?> getRequestCertificate({required Map<String, dynamic> data});
  Future<Map<String, dynamic>> requestCertificate({required Map<String, dynamic> data, required String clientId});
  Future<String?> requestCertificatePayment({required Map<String, dynamic> data});
}


class CertificateRepo implements ICertificateRepo {
  static final CertificateRepo _instance = CertificateRepo._internal();
  CertificateRepo._internal();
  factory CertificateRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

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
  Future<Map<String, dynamic>> requestCertificate({required Map<String, dynamic> data, required String clientId}) async {
    try {
      final response = await _service.postRequest("${EndPoint.createrequestCertificateUrl}/$clientId", body: data);
      // Normalize response
      String message = 'Certificate request submitted successfully';
      if (response is Map) {
        if ((response['message'] ?? '').toString().isNotEmpty) {
          message = response['message'].toString();
        } else if ((response['error'] ?? '').toString().isNotEmpty) {
          message = response['error'].toString();
        } else if ((response['detail'] ?? '').toString().isNotEmpty) {
          message = response['detail'].toString();
        }
      } else if (response is String && response.isNotEmpty) {
        message = response;
      }
      return {"success": true, "message": message};
    } on DioError catch (dioError) {
      String apiMessage = 'Failed to submit certificate request';
      if (dioError.response != null) {
        final data = dioError.response?.data;
        if (data is Map) {
          if ((data['message'] ?? '').toString().isNotEmpty) {
            apiMessage = data['message'].toString();
          } else if ((data['error'] ?? '').toString().isNotEmpty) {
            apiMessage = data['error'].toString();
          } else if ((data['detail'] ?? '').toString().isNotEmpty) {
            apiMessage = data['detail'].toString();
          }
        } else if (data is String && data.isNotEmpty) {
          apiMessage = data;
        } else if ((dioError.message ?? '').isNotEmpty) {
          apiMessage = dioError.message!;
        }
      } else if ((dioError.message ?? '').isNotEmpty) {
        apiMessage = dioError.message!;
      }
      return {"success": false, "message": apiMessage};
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
}
