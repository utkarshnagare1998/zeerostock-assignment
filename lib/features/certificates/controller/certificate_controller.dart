
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/mic/download_utility.dart';
import 'package:office_book_app/features/certificates/model/get_request_certificate_response_model.dart';
import 'package:office_book_app/features/certificates/repo/certificate_repo.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/end_point.dart';
import '../model/get_approve_certificate_response_model.dart';

class CertificatesController extends GetxController {
  // Widget rebuild keys
  final String certificatesListKey = 'certificatesListKey';
  final String requestButtonKey = 'requestButtonKey';
  final String requestCertificatesListKey = 'requestCertificateWidgetKey';
  final String getCertificateRequestWidgetKey =
      'getCertificateRequestWidgetKey';

  // Loading states
  bool isLoading = true;
  bool requestCertificateLoading = true;
  final RxBool _isDownloading = false.obs;
  bool get isDownloading => _isDownloading.value;

  // API response
  GetApproveCertificateResponse? _certificateResponse;
  GetApproveCertificateResponse? get certificateResponse =>
      _certificateResponse;

  // Repository instance
  final CertificateRepo certificateRepo = CertificateRepo();

  // Initialize controller
  @override
  void onInit() {
    super.onInit();
    getAllCertificates();
  }


Future<void> refreshData() async{
 getAllCertificates();
}
  // Get all approved certificates from API
  Future<void> getAllCertificates() async {
    try {
      isLoading = true;
      update([certificatesListKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {"client_id": clientId};
      _certificateResponse =
          await certificateRepo.GetApproveCertificate(data: data);

      isLoading = false;
      update([certificatesListKey]);
    } catch (e) {
      isLoading = false;
      update([certificatesListKey]);
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
    }
  }

  // Available certificates to request (this will be replaced by API data)
  List<CertificateToRequest> availableCertificates = [];

  // Selected certificates for request
  final List<CertificateToRequest> selectedCertificates =
      <CertificateToRequest>[];

  // Check if a certificate is selected
  bool isCertificateSelected(String id) {
    return selectedCertificates.any((cert) => cert.id == id);
  }

  // Toggle certificate selection
  void toggleCertificateSelection(CertificateToRequest certificate) {
    if (isCertificateSelected(certificate.id)) {
      selectedCertificates.removeWhere((cert) => cert.id == certificate.id);
      print(
          'Unselected Certificate - ID: ${certificate.id}, Name: ${certificate.name}');
    } else {
      selectedCertificates.add(certificate);
      print(
          'Selected Certificate - ID: ${certificate.id}, Name: ${certificate.name}');
    }

    update([requestButtonKey]);
  }

  // Request certificates
  Future<void> requestCertificate(BuildContext context) async {
    if (selectedCertificates.isEmpty) return;

    final certificateNames =
        selectedCertificates.map((cert) => cert.name).join(', ');

    // Print all selected certificates before submission
    print('Submitting certificates:');
    for (var cert in selectedCertificates) {
      print('ID: ${cert.id}, Name: ${cert.name}');
    }

    // For now, simulate with a delay
    await Future.delayed(const Duration(milliseconds: 300));

    Navigator.pop(context);
    ToastServices.success(
      'Certificates Requested',
      'Your request for $certificateNames has been submitted.',
    );

    selectedCertificates.clear();
    update([requestButtonKey]);

    // Refresh the list after submitting a request
    await getAllCertificates();
  }

  GetRequestCertificateResponse? _getRequestCertificateResponse;
  GetRequestCertificateResponse? get getRequestCertificateResponse =>
      _getRequestCertificateResponse;

  // Get all request certificates from API
  Future<void> getAllRequestCertificates() async {
    try {
      requestCertificateLoading = true;
      update([requestCertificatesListKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {"client_id": clientId};
      _getRequestCertificateResponse =
          await certificateRepo.GetRequestCertificate(data: data);

      // Update the available certificates list based on API response
      if (_getRequestCertificateResponse != null &&
          _getRequestCertificateResponse!.certificates != null) {
        availableCertificates = _getRequestCertificateResponse!.certificates!
            .map((cert) => CertificateToRequest(
                  id: cert.id ?? '',
                  name: cert.certificateName ?? 'Unknown',
                ))
            .toList();
      }

      requestCertificateLoading = false;
      update([requestCertificatesListKey]);
      update([requestButtonKey]); 
    } catch (e) {
      print('Error fetching request certificates: $e');
      requestCertificateLoading = false;
      update([requestCertificatesListKey]);
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
    }
  }

  Future<void> downloadCertificate(String id) async {
    final formatter = DateFormat('dd-MM-yyyy_HHmmss');
    final formattedDate = formatter.format(DateTime.now());
    final filename = 'certificate_$formattedDate.pdf';
    final url =
        'https://${EndPoint.appBaseUrl}/auth/api/certificate-master/$id/download';

    ToastServices.success('Download Started', 'Downloading certificate...');
    await downloadFileWithFallback(
      url: url,
      filename: filename,
    );
  }
} 

class CertificateToRequest {
  final String id;
  final String name;

  CertificateToRequest({
    required this.id,
    required this.name,
  });
}
