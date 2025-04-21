import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_file_downloader/flutter_file_downloader.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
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
  final String getCertificateRequestWidgetKey = 'getCertificateRequestWidgetKey';

  // Loading states
  bool isLoading = true;
  bool requestCertificateLoading = true;
  final RxBool _isDownloading = false.obs;
  bool get isDownloading => _isDownloading.value;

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

      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {"client_id": clientId};
      _certificateResponse = await certificateRepo.GetApproveCertificate(data: data);

      isLoading = false;
      update([certificatesListKey]);
    } catch (e) {
      isLoading = false;
      update([certificatesListKey]);
      ToastServices.error("Error", "Something went wrong. Please try again later!");
    }
  }

  // Available certificates to request (this will be replaced by API data)
  List<CertificateToRequest> availableCertificates = [];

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
      print('Unselected Certificate - ID: ${certificate.id}, Name: ${certificate.name}');
    } else {
      selectedCertificates.add(certificate);
      print('Selected Certificate - ID: ${certificate.id}, Name: ${certificate.name}');
    }
    
    update([requestButtonKey]);
  }

  // Request certificates
  Future<void> requestCertificate(BuildContext context) async {
    if (selectedCertificates.isEmpty) return;

    final certificateNames = selectedCertificates.map((cert) => cert.name).join(', ');
        
    // Print all selected certificates before submission
    print('Submitting certificates:');
    for (var cert in selectedCertificates) {
      print('ID: ${cert.id}, Name: ${cert.name}');
    }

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

  GetRequestCertificateResponse? _getRequestCertificateResponse;
  GetRequestCertificateResponse? get getRequestCertificateResponse => _getRequestCertificateResponse;
      
  // Get all request certificates from API
  Future<void> getAllRequestCertificates() async {
    try {
      requestCertificateLoading = true;
      update([requestCertificatesListKey]);

      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {"client_id": clientId};
      _getRequestCertificateResponse = await certificateRepo.GetRequestCertificate(data: data);
          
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
      update([requestButtonKey]); // Update the button state as well
    } catch (e) {
      print('Error fetching request certificates: $e');
      requestCertificateLoading = false;
      update([requestCertificatesListKey]);
      ToastServices.error("Error", "Something went wrong. Please try again later!");
    }
  }

  // Download certificate using flutter_file_downloader
 // Update this method in your CertificatesController class

// Add this function to your CertificatesController
Future<void> downloadCertificate(String id) async {
  try {
    // Update loading state if you have a reactive variable for it
    // _isDownloading(true);
    // update([certificatesListKey]);
    
    // Show loading indicator
    ToastServices.warning(
      'Download Started',
      'Your certificate is being downloaded...',
    );
    
    // Check storage permission
    bool hasPermission = await Permission.storage.request().isGranted;
    if (!hasPermission) {
      ToastServices.error(
        'Permission Required',
        'Storage permission is needed to download certificates'
      );
      // _isDownloading(false);
      // update([certificatesListKey]);
      return;
    }
    
    // Get auth token from storage
    final String? token = GetStorage().read(LocalStorageKeyStrings.accessToken.toString());
    if (token == null) {
      ToastServices.error('Error', 'Authentication token not found');
      // _isDownloading(false);
      // update([certificatesListKey]);
      return;
    }
    
    // Format the download URL with the exact certificate ID from the curl example
    // Replace with the actual certificate ID parameter or keep using the passed ID
    final String downloadUrl = 'https://dt1wp7hrm9.execute-api.ap-south-1.amazonaws.com/auth/api/certificate-master/$id/download';
    
    print("Starting certificate download from: $downloadUrl");
    
    // Format date for unique filename
    final formatter = DateFormat('dd-MM-yyyy_HHmmss');
    final formattedDate = formatter.format(DateTime.now());
    
    // Download using flutter_file_downloader
    FileDownloader.downloadFile(
      url: downloadUrl,
      name: "certificate_$formattedDate.pdf",
      headers: {
        'Authorization': 'Bearer $token',
      },
      onProgress: (String? fileName, double progress) {
        print('Download progress: $progress%');
      },
      onDownloadCompleted: (String? path) {
        print('Certificate downloaded to: $path');
        ToastServices.success(
          'Download Complete',
          'Certificate downloaded successfully',
        );
        // _isDownloading(false);
        // update([certificatesListKey]);
      },
      onDownloadError: (String? error) {
        print('Download error: $error');
        ToastServices.error(
          'Download Failed',
          'Could not download the certificate: $error',
        );
        // _isDownloading(false);
        // update([certificatesListKey]);
      },
    );
  } catch (e) {
    print('Error in downloadCertificate: $e');
    ToastServices.error(
      'Download Failed',
      'An error occurred: ${e.toString()}',
    );
    // _isDownloading(false);
    // update([certificatesListKey]);
  }
}
  // Request storage permission
// Add this function to your CertificatesController class
Future<bool> _requestStoragePermission() async {
  try {
    // Check if we have storage permissions
    var status = await Permission.storage.status;
    
    if (!status.isGranted) {
      // Request storage permission
      status = await Permission.storage.request();
      
      if (!status.isGranted) {
        // Show dialog if permission is denied
        Get.dialog(
          AlertDialog(
            title: const Text('Storage Permission Required'),
            content: const Text(
              'We need storage permission to download and save your certificate. Please grant this permission in your device settings.',
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () async {
                  Get.back();
                  await openAppSettings();
                },
                child: const Text('Open Settings'),
              ),
            ],
          ),
        );
        return false;
      }
    }
    
    return true;
  } catch (e) {
    print("Error requesting storage permission: $e");
    return false;
  }
}}
// Simple model for certificate request
class CertificateToRequest {
  final String id;
  final String name;

  CertificateToRequest({
    required this.id,
    required this.name,
  });
}