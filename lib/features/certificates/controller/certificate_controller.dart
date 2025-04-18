import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import '../model/certificate_model.dart';

class CertificatesController extends GetxController {
  // Widget rebuild keys
  final String certificatesListKey = 'certificatesListKey';
  final String requestButtonKey = 'requestButtonKey';

  // List of issued certificates
  List<Certificate> issuedCertificates = [
    Certificate(
      id: '1938',
      name: 'Covid Vaccination',
      dateIssued: '10/12/2024',
      approvedBy: 'Santosh Sanap',
    ),
    Certificate(
      id: '3947',
      name: 'Bonafide Certificate',
      dateIssued: '10/01/2024',
      approvedBy: 'Aditi Pansare',
    ),
  ];

  // List of available certificates to request
  List<Certificate> availableCertificates = [
    Certificate(
      id: '001',
      name: 'Experience Certificate',
      dateIssued: '',
      approvedBy: '',
    ),
    Certificate(
      id: '002',
      name: 'Salary Certificate',
      dateIssued: '',
      approvedBy: '',
    ),
    Certificate(
      id: '003',
      name: 'Employment Certificate',
      dateIssued: '',
      approvedBy: '',
    ),
  ];

  // Selected certificates for request (multiple selection)
  final List<Certificate> selectedCertificates = <Certificate>[];

  // Check if a certificate is selected
  bool isCertificateSelected(String id) {
    return selectedCertificates.any((cert) => cert.id == id);
  }

  // Toggle certificate selection
  void toggleCertificateSelection(Certificate certificate) {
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
    await Future.delayed(const Duration(milliseconds: 300));
    Navigator.pop(context);
    ToastServices.success(
      'Certificates Requested',
      'Your request for $certificateNames has been submitted.',
    );

    selectedCertificates.clear();
    update([requestButtonKey]);
  }

  // Download certificate
  void downloadCertificate(String id) {
    Get.snackbar(
      'Download Started',
      'Your certificate is being downloaded.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
