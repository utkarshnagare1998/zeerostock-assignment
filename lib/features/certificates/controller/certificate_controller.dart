import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/mic/download_utility.dart';
import 'package:office_book_app/features/certificates/model/get_request_certificate_response_model.dart';
import 'package:office_book_app/features/certificates/repo/certificate_repo.dart';
import 'package:office_book_app/utils/mic/office_book_webluncher.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/end_point.dart';
import '../model/get_approve_certificate_response_model.dart';
import 'package:go_router/go_router.dart';
import '../model/payment_provider_model.dart';

class CertificatesController extends GetxController {
  // Widget rebuild keys
  final String certificatesListKey = 'certificatesListKey';
  final String requestButtonKey = 'requestButtonKey';
  final String requestCertificatesListKey = 'requestCertificateWidgetKey';
  final String getCertificateRequestWidgetKey =
      'getCertificateRequestWidgetKey';
  final String paymentProvidersKey = 'paymentProvidersKey';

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

  Future<void> refreshData() async {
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
    final Map<String, dynamic> payload = {
      'certificateIds': selectedCertificates.map((cert) => cert.id).toList(),
    };

    final certificateNames =
        selectedCertificates.map((cert) => cert.name).join(', ');
    // Add payment info if any certificate requires payment
    if (selectedCertificates.any((cert) => cert.isPaid)) {
      payload['paymentProvider'] = selectedPaymentProvider;
      payload['totalAmount'] = getTotalAmount();
      payload['isPaid'] = true;
    }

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

  double getTotalAmount() {
    double total = 0;
    for (var cert in selectedCertificates) {
      if (cert.isPaid) {
        total += cert.amount;
      }
    }
    return total;
  }

// Controller Updates
  bool isLoadingPaymentProviders = false;
  PaymentProviderGatewayResponse? _paymentProviderResponse;
  List<Datum> get paymentProviders => _paymentProviderResponse?.data ?? [];
  Datum? selectedPaymentProvider;

  Future<void> getPaymentProviders() async {
    try {
      isLoadingPaymentProviders = true;
      update([paymentProvidersKey]);
      _paymentProviderResponse =
          await certificateRepo.GetPaymentProviderGateway();

      isLoadingPaymentProviders = false;
      update([paymentProvidersKey, requestButtonKey]);
    } catch (e) {
      print('Error fetching payment providers: $e');
      isLoadingPaymentProviders = false;
      update([paymentProvidersKey]);
      ToastServices.error(
          "Error", "Failed to load payment providers. Please try again later.");
    }
  }

// Method to set selected payment provider
  void setSelectedPaymentProvider(Datum? provider) {
    selectedPaymentProvider = provider;
    update([requestButtonKey]);
  }

// Add this method to your CertificatesController class
// Update this method in your CertificatesController class
  Future<void> submitCertificateRequest() async {
    try {
      // Check if loading
      if (isLoading) return;

      isLoading = true;
      update([requestButtonKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      String? userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());

      // Check if any selected certificate requires payment
      bool hasPaidCertificate = selectedCertificates.any((cert) => cert.isPaid);

      bool success = false;

      if (hasPaidCertificate) {
        // If any certificate requires payment, handle payment flow
        // For simplicity, we'll handle one paid certificate at a time
        // In a real app, you might want to handle multiple payments differently

        for (var certificate
            in selectedCertificates.where((cert) => cert.isPaid)) {
          // Create payment request payload
          Map<String, dynamic> paymentData = {
            "certificate_id": certificate.id,
            "client_id": clientId,
            "user_id": userId,
            "provider_id": selectedPaymentProvider?.id,
            "gateway": selectedPaymentProvider?.providerName?.toLowerCase() ??
                "cashfree",
            "amount": certificate.amount,
            "return_url":
                "schoolbook://certificates/certificates/request?certificateId=${certificate.id}",
            "date": DateTime.now().toIso8601String(),
            "remarks": "Certificate payment for ${certificate.name}"
          };
          showLoadingDialog();

          final paymentUrl = await certificateRepo.requestCertificatePayment(
              data: paymentData);
          hideLoadingDialog();
          getAllRequestCertificates();
          if (paymentUrl != null) {
            launchWebUrl(paymentUrl);
          } else {
            LocalStorageKeyStrings.appNavKey.currentContext?.pop();
            ToastServices.error(
                "Error", "Failed to process payment for ${certificate.name}");
            break;
          }
        }
      }

      // Process non-paid certificates or continue if payment was successful
      if (!hasPaidCertificate || success) {
        // Get only non-paid certificates or all if payment was successful
        List<CertificateToRequest> certificatesToRequest = hasPaidCertificate
            ? selectedCertificates.where((cert) => !cert.isPaid).toList()
            : selectedCertificates;

        if (certificatesToRequest.isNotEmpty) {
          Map<String, dynamic> requestData = {
            "certificate":
                certificatesToRequest.map((cert) => cert.id).toList().join(','),
            "requested_by": userId,
            "client_id": clientId
          };
          showLoadingDialog();

          success = await certificateRepo.requestCertificate(
            data: requestData,
          );
          hideLoadingDialog();
          if (success) {
            getAllRequestCertificates();
            ToastServices.success(
                "Success", "Certificate request submitted successfully");
          } else {
            LocalStorageKeyStrings.appNavKey.currentContext?.pop();
            ToastServices.error(
                "Error", "Failed to submit certificate request");
          }
        }
      }

      if (success) {
        resetSelection();
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      }

      isLoading = false;
      update([requestButtonKey]);
    } catch (e) {
      print('Error submitting certificate request: $e');
      isLoading = false;
      update([requestButtonKey]);
      ToastServices.error("Error", "An unexpected error occurred");
    }
  }

// Helper method to reset selections after successful submission
  void resetSelection() {
    selectedCertificates.clear();
    selectedPaymentProvider = null;
    update();
  }
}

class CertificateToRequest {
  final String id;
  final String name;
  final bool isPaid;
  final int amount;

  CertificateToRequest({
    required this.id,
    required this.name,
    this.isPaid = false,
    this.amount = 0,
  });
}
