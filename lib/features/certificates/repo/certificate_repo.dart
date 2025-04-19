import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/get_approve_certificate_response_model.dart';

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
      getApproveCertificateResponse = GetApproveCertificateResponse.fromJson(response);
      return getApproveCertificateResponse;
    } catch (e) {
      return null;
    }
  }
}
