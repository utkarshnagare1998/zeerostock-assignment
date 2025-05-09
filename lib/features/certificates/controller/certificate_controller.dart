import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_file_downloader/flutter_file_downloader.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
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
    try {
      _isDownloading.value = true;
      update([certificatesListKey]);

      ToastServices.success(
        'Download Started',
        'Your certificate is being downloaded...',
      );

      // Get auth token from storage
      final String? token =
          GetStorage().read(LocalStorageKeyStrings.accessToken.toString());
      if (token == null) {
        ToastServices.error('Error', 'Authentication token not found');
        _isDownloading.value = false;
        update([certificatesListKey]);
        return;
      }

      final String downloadUrl =
          'https://${EndPoint.appBaseUrl}/auth/api/certificate-master/$id/download';

      print("Starting certificate download from: $downloadUrl");

      // Format date for unique filename
      final formatter = DateFormat('dd-MM-yyyy_HHmmss');
      final formattedDate = formatter.format(DateTime.now());

      // Try to directly use the dio download approach
      try {
        final dio = Dio();
        dio.options.headers = {
          'Authorization': 'Bearer $token',
          'accept': 'application/pdf,application/octet-stream',
          'accept-language': 'en-US,en;q=0.9',
          'user-agent': 'Mozilla/5.0 (Flutter; Download Client)'
        };

        // Get the directory for downloads
        Directory? directory;
        if (Platform.isAndroid) {
          directory = Directory('/storage/emulated/0/Download');
          // Create the directory if it doesn't exist
          if (!await directory.exists()) {
            directory = await getExternalStorageDirectory();
          }
        } else {
          directory = await getApplicationDocumentsDirectory();
        }

        if (directory == null) {
          throw Exception("Could not access download directory");
        }

        final savePath = '${directory.path}/certificate_$formattedDate.pdf';

        await dio.download(
          downloadUrl,
          savePath,
          onReceiveProgress: (received, total) {
            print(
                'Download progress: ${(received / total * 100).toStringAsFixed(0)}%');
          },
        );

        print('Certificate downloaded to: $savePath');
        ToastServices.success(
          'Download Complete',
          'Certificate downloaded successfully to Downloads folder',
        );
      } catch (e) {
        ToastServices.error(
          'Download Failed',
          'Could not download the certificate. Please try again.',
        );
        print('Direct download error: $e');

        // Fallback to FileDownloader if direct download fails
        await FileDownloader.downloadFile(
          url: downloadUrl,
          name: "certificate_$formattedDate.pdf",
          headers: {
            'Authorization': 'Bearer $token',
            'accept': 'application/pdf,application/octet-stream',
            'accept-language': 'en-US,en;q=0.9',
            'user-agent': 'Mozilla/5.0 (Flutter; Download Client)'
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
          },
          onDownloadError: (String? error) {
            print('Download error: $error');
            ToastServices.error(
              'Download Failed',
              'Could not download the certificate. Please try again.',
            );
          },
        );
      }

      _isDownloading.value = false;
      update([certificatesListKey]);
    } catch (e) {
      print('Error in downloadCertificate: $e');
      ToastServices.error(
        'Download Failed',
        'An error occurred: ${e.toString()}',
      );
      _isDownloading.value = false;
      update([certificatesListKey]);
    }
  }

  // // Add this function to your CertificatesController class
  // Future<bool> _requestStoragePermission() async {
  //   try {
  //     if (Platform.isAndroid) {
  //       // For Android 10+ (API 29+), we need to handle scoped storage
  //       DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
  //       AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;

  //       // For Android 13+ (API 33+)
  //       if (androidInfo.version.sdkInt >= 33) {
  //         // Request notification permission for downloads
  //         final notificationStatus = await Permission.notification.status;
  //         if (!notificationStatus.isGranted) {
  //           await Permission.notification.request();
  //         }

  //         // For Android 13+, we don't need to request storage permission
  //         // for downloads to the Download folder
  //         return true;
  //       }
  //       // For Android 10-12
  //       else if (androidInfo.version.sdkInt >= 29) {
  //         // Check storage permission
  //         var status = await Permission.storage.status;
  //         if (!status.isGranted) {
  //           status = await Permission.storage.request();
  //           if (!status.isGranted) {
  //             return false;
  //           }
  //         }
  //         return true;
  //       }
  //       // For Android 9 and below
  //       else {
  //         var status = await Permission.storage.status;
  //         if (!status.isGranted) {
  //           status = await Permission.storage.request();
  //           return status.isGranted;
  //         }
  //         return true;
  //       }
  //     }
  //     // For non-Android platforms
  //     return true;
  //   } catch (e) {
  //     print("Error requesting storage permission: $e");
  //     return false;
  //   }
  // }
} // Simple model for certificate request

class CertificateToRequest {
  final String id;
  final String name;

  CertificateToRequest({
    required this.id,
    required this.name,
  });
}
