import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/certificates/repo/certificate_repo.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../model/get_approve_certificate_response_model.dart';

class CertificatesController extends GetxController {
  // Widget rebuild keys
  final String certificatesListKey = 'certificatesListKey';
  final String requestButtonKey = 'requestButtonKey';
  final String getCertificateRequestWidgetKey = 'getCertificateRequestWidgetKey';

  // Loading state
  bool isLoading = true;

  // API response
  GetApproveCertificateResponse? _certificateResponse;
  GetApproveCertificateResponse? get certificateResponse => _certificateResponse;

  // Repository instance
  final CertificateRepo certificateRepo = CertificateRepo();

  // Initialize controller
  @override
  void onInit() {
    super.onInit();
    getAllCertificates();
  }

  // Get all approved certificates from API
  Future<void> getAllCertificates() async {
    try {
      isLoading = true;
      update([certificatesListKey]);
      
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString()) ;      
      Map<String, dynamic> data = {"client_id": clientId};
      _certificateResponse = await certificateRepo.GetApproveCertificate(data: data);
      
      isLoading = false;
      update([certificatesListKey]);
    } catch (e) {
      isLoading = false;
      update([certificatesListKey]);
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
    }
  }


  // Available certificates to request (this remains hardcoded as in your example)
  List<CertificateToRequest> availableCertificates = [
    CertificateToRequest(
      id: '001',
      name: 'Experience Certificate',
    ),
    CertificateToRequest(
      id: '002',
      name: 'Salary Certificate',
    ),
    CertificateToRequest(
      id: '003',
      name: 'Employment Certificate',
    ),
  ];

  // Selected certificates for request
  final List<CertificateToRequest> selectedCertificates = <CertificateToRequest>[];

  // Check if a certificate is selected
  bool isCertificateSelected(String id) {
    return selectedCertificates.any((cert) => cert.id == id);
  }

  // Toggle certificate selection
  void toggleCertificateSelection(CertificateToRequest certificate) {
    if (isCertificateSelected(certificate.id)) {
      selectedCertificates.removeWhere((cert) => cert.id == certificate.id);
    } else {
      selectedCertificates.add(certificate);
    }
    update([requestButtonKey]);
  }

  // Request certificates
  Future<void> requestCertificate(BuildContext context) async {
    if (selectedCertificates.isEmpty) return;

    final certificateNames =
        selectedCertificates.map((cert) => cert.name).join(', ');
    
    // Here you would typically make an API call to submit the request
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

  // Download certificate
  void downloadCertificate(String id) {
    // Here you would implement the actual download functionality
    ToastServices.success(
      'Download Started',
      'Your certificate is being downloaded.',
    );
  }
}

// Simple model for certificate request
class CertificateToRequest {
  final String id;
  final String name;

  CertificateToRequest({
    required this.id,
    required this.name,
  });
}