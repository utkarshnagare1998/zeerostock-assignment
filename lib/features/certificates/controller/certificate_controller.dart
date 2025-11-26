import 'dart:io';
import 'dart:developer' as dev;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/mic/download_utility.dart';
import '../../../utils/mic/payment_webview_screen.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/get_approve_certificate_response_model.dart';
import '../model/get_request_certificate_response_model.dart';
import '../model/payment_provider_model.dart';
import 'package:go_router/go_router.dart';

import '../repo/certificate_repo.dart';

class CertificatesController extends GetxController {
  // Widget rebuild keys
  final String certificatesListKey = 'certificatesListKey';
  final String requestButtonKey = 'requestButtonKey';
  final String requestCertificatesListKey = 'requestCertificateWidgetKey';
  final String getCertificateRequestWidgetKey =
      'getCertificateRequestWidgetKey';
  final String paymentProvidersKey = 'paymentProvidersKey';

  static CertificatesController to() {
    if (!Get.isRegistered<CertificatesController>()) {
      Get.lazyPut<CertificatesController>(() => CertificatesController());
    }
    return Get.find<CertificatesController>();
  }

  // Loading states
  bool isLoading = true;
  bool requestCertificateLoading = true;
  final RxBool _isDownloading = false.obs;
  bool get isDownloading => _isDownloading.value;
  bool isPaginationLoading = false;

  // Pagination Properties
  int currentPage = 1;
  int pageSize = 10;
  int totalRequests = 0;
  bool hasMoreData = true;

  List<CertificateElement> allCertificateRequests = [];

  // API response
  GetApproveCertificateResponse? _certificateResponse;
  GetApproveCertificateResponse? get certificateResponse =>
      _certificateResponse;

  // Repository instance
  final ICertificateRepo certificateRepo = CertificateRepo();

  // Initialize controller
  @override
  void onInit() {
    super.onInit();
    getAllCertificates(page: 1);
  }

  Future<void> refreshData() async {
    getAllCertificates(page: 1);
  }

  // Get all approved certificates from API
  Future<void> getAllCertificates({int page = 1, int? pageSize}) async {
    try {
      isLoading = true;
      update([certificatesListKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      _certificateResponse = await certificateRepo.getApproveCertificate(
          clientId: clientId.toString(),
          page: page,
          pageSize: pageSize ?? this.pageSize);

      currentPage = page;
      this.pageSize = pageSize ?? this.pageSize;

      if (_certificateResponse?.certificates != null) {
        if (page == 1) allCertificateRequests.clear();
        allCertificateRequests.addAll(_certificateResponse!.certificates!);
        totalRequests = _certificateResponse!.totalCertificates ?? 0;
      }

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

  // MODIFIED: Changed from List to single certificate selection
  CertificateToRequest? selectedCertificate;

  // MODIFIED: Check if a certificate is selected
  bool isCertificateSelected(String id) {
    return selectedCertificate != null && selectedCertificate!.id == id;
  }

  // MODIFIED: Select a single certificate
  void selectCertificate(CertificateToRequest certificate) {
    if (isCertificateSelected(certificate.id)) {
      // If the same certificate is selected again, deselect it
      selectedCertificate = null;
      LoggerService.log(
          'Deselected Certificate - ID: ${certificate.id}, Name: ${certificate.name}');
    } else {
      // Select the new certificate
      selectedCertificate = certificate;
      LoggerService.log(
          'Selected Certificate - ID: ${certificate.id}, Name: ${certificate.name}');
    }

    update([requestButtonKey, requestCertificatesListKey]);
  }

  // Get all request certificates from API
  Future<void> getAllRequestCertificates() async {
    try {
      requestCertificateLoading = true;
      update([requestCertificatesListKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      _getRequestCertificateResponse =
          await certificateRepo.getRequestCertificate(clientId: clientId.toString());

      // Update the available certificates list based on API response
      if (_getRequestCertificateResponse != null &&
          _getRequestCertificateResponse!.certificates != null) {
        availableCertificates = _getRequestCertificateResponse!.certificates!
            .map((cert) => CertificateToRequest(
                  id: cert.id ?? '',
                  name: cert.certificateName ?? 'Unknown',
                  isPaid: cert.isPaid ?? false,
                  amount: cert.fees ?? 0,
                ))
            .toList();
      }

      requestCertificateLoading = false;
      update([requestCertificatesListKey]);
      update([requestButtonKey]);
    } catch (e) {
      LoggerService.log('Error fetching request certificates: $e');
      requestCertificateLoading = false;
      update([requestCertificatesListKey]);
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
    }
  }

  GetRequestCertificateResponse? _getRequestCertificateResponse;
  GetRequestCertificateResponse? get getRequestCertificateResponse =>
      _getRequestCertificateResponse;

  Future<void> downloadCertificate(String id , String clientId) async {
    final formatter = DateFormat('dd-MM-yyyy_HHmmss');
    final formattedDate = formatter.format(DateTime.now());
    final filename = 'certificate_$formattedDate.pdf';
    final url =
        'https://${EndPoint.appBaseUrl}/auth/api/certificate-master/client/$clientId/$id/download';
    await DownloadUtility.downloadFile(
      url: url,
      filename: filename,
    );
  }

  Future<void> downloadPaymentReceipt(String? id, String ?paymentId) async {
    if (id == null || id.isEmpty) {
      ToastServices.error("Info", "receipt is missing");
      return;
    }
    if (paymentId == null || paymentId.isEmpty) {
      ToastServices.error("Info", "Payment ID is missing");
      return;
    }
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    final formatter = DateFormat('dd-MM-yyyy_HHmmss');
    final formattedDate = formatter.format(DateTime.now());
    final filename = 'certificate_$formattedDate.pdf';

    final url =
        'https://${EndPoint.appBaseUrl}/auth/api/pdf-templates/generate';

    Map<String, dynamic> queryParams = {
      'template_type': 'certificate',
      'client_id': clientId.toString(),
      'admission_id': id,
      'payment_id':paymentId,
      'type': 'certificate',
    };

    await DownloadUtility.downloadFile(
      url: url,
      filename: filename,
      queryParams: queryParams,
    );
  }

  // MODIFIED: Get amount for selected certificate
  double getTotalAmount() {
    if (selectedCertificate != null && selectedCertificate!.isPaid) {
      return selectedCertificate!.amount.toDouble();
    }
    return 0;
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
          await certificateRepo.getPaymentProviderGateway();

      isLoadingPaymentProviders = false;
      update([paymentProvidersKey, requestButtonKey]);
    } catch (e) {
      LoggerService.log('Error fetching payment providers: $e');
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

  // MODIFIED: Submit certificate request for single certificate
  Future<void> submitCertificateRequest() async {
    try {
      // Check if loading or no certificate selected
      if (isLoading || selectedCertificate == null) return;

      isLoading = true;
      update([requestButtonKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      String? userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());

      // Check if selected certificate requires payment
      bool isPaidCertificate = selectedCertificate!.isPaid;
      bool success = false;

      if (isPaidCertificate) {
        final String returnUrl = Platform.isIOS
            ? "https://baapcompany.com/payment-return?type=certificate&certificateId=${selectedCertificate!.id}"
            : "https://baapcompany.com/payment-return?type=certificate&certificateId=${selectedCertificate!.id}";

        // Handle payment for the selected certificate
        Map<String, dynamic> paymentData = {
          "certificate_id": selectedCertificate!.id,
          "client_id": clientId,
          "user_id": userId,
          "provider_id": selectedPaymentProvider?.id,
          "gateway": selectedPaymentProvider?.providerName?.toLowerCase() ??
              "cashfree",
          "amount": selectedCertificate!.amount,
          "return_url": returnUrl,
          "date": DateTime.now().toIso8601String(),
          "remarks": "Certificate payment for ${selectedCertificate!.name}"
        };

        showLoadingDialog();
        final paymentUrl =
            await certificateRepo.requestCertificatePayment(data: paymentData);
        hideLoadingDialog();

        if (paymentUrl != null) {
          LocalStorageKeyStrings.appNavKey.currentContext?.pop();
          // Open WebView instead of external browser
          _openPaymentWebView(paymentUrl);
        } else {
          LocalStorageKeyStrings.appNavKey.currentContext?.pop();
          ToastServices.error("Error",
              "Failed to process payment for ${selectedCertificate!.name}");
        }
      } else {
        // Process non-paid certificate
        Map<String, dynamic> requestData = {
          "certificate": selectedCertificate!.id,
          "requested_by": userId,
        };

        showLoadingDialog();
        final result = await certificateRepo.requestCertificate(
            data: requestData, clientId: clientId.toString());
        hideLoadingDialog();

        final bool ok = result['success'] == true;
        final String message = (result['message']?.toString() ?? '').isNotEmpty
            ? result['message'].toString()
            : (ok
                ? 'Certificate request submitted successfully'
                : 'Failed to submit certificate request');

        if (ok) {
          getAllCertificates();
          ToastServices.success("Success", message);
          resetSelection();
          LocalStorageKeyStrings.appNavKey.currentContext?.pop();
        } else {
          LocalStorageKeyStrings.appNavKey.currentContext?.pop();
          ToastServices.error("Error", message);
        }
      }

      isLoading = false;
      update([requestButtonKey]);
    } catch (e) {
      LoggerService.log('Error submitting certificate request: $e');
      isLoading = false;
      update([requestButtonKey]);
      ToastServices.error("Error", "An unexpected error occurred");
    }
  }

  void _openPaymentWebView(String paymentUrl) {
    Navigator.push(
      LocalStorageKeyStrings.appNavKey.currentContext!,
      MaterialPageRoute(
        builder: (context) => PaymentWebView(
          paymentUrl: paymentUrl,
          paymentType: PaymentType.certificate,
          onPaymentComplete: _handlePaymentComplete,
        ),
      ),
    );
  }
// Handle payment completion callback
  void _handlePaymentComplete(bool success, Map<String, String>? params) async {
    // Close the WebView (already handled by the widget)

    if (success && params != null) {
      // Process the certificate payment
      await _processCertificatePaymentResult(params);
    } else {
      // Payment failed or cancelled
      ToastServices.error("Payment", "Payment was cancelled or failed");
      getAllRequestCertificates(); // Refresh the list
    }

    // Close the certificate request dialog if still open
    if (Navigator.canPop(LocalStorageKeyStrings.appNavKey.currentContext!)) {
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
    }
  }

// Process certificate payment result
  Future<void> _processCertificatePaymentResult(
      Map<String, String> params) async {
    try {
      showLoadingDialog();

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      String? userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());

      // Extract certificate ID from params or use selected certificate
      String? certificateId =
          params['certificateId'] ?? selectedCertificate?.id.toString();

      final Map<String, dynamic> processData = {
        "certificate_id": certificateId,
      };

      // Add additional parameters if available
      if (clientId != null) processData["client_id"] = clientId;
      if (userId != null) processData["user_id"] = userId;
      if (params['payload'] != null) processData["payload"] = params['payload'];
      if (params['payment_id'] != null)
        processData["payment_id"] = params['payment_id'];

      // Add any other relevant parameters from the return URL
      params.forEach((key, value) {
        if (!processData.containsKey(key) && value.isNotEmpty) {
          processData[key] = value;
        }
      });

      bool success = await _processCertificatePayment(processData);
      hideLoadingDialog();

      if (success) {
        ToastServices.success(
            "Certificate Payment", "Payment processed successfully");
        await _refreshAllDataAfterPayment();
        getAllRequestCertificates(); // Refresh the certificates list
        resetSelection();
      } else {
        ToastServices.error("Certificate Payment", "Failed to process payment");
      }
    } catch (e) {
      hideLoadingDialog();
      LoggerService.log('Error processing certificate payment: $e');
      ToastServices.error(
          "Error", "An unexpected error occurred while processing payment");
    }
  }

  Future<void> _refreshAllDataAfterPayment() async {
    // Call ALL 3 APIs in parallel:
    await Future.wait([getAllCertificates()], eagerError: false);
  }

// Process certificate payment API call
  Future<bool> _processCertificatePayment(Map<String, dynamic> data) async {
    try {
      // Make API call to process certificate payment
      final response = await NetworkService().postRequest(
        EndPoint.paymentProcessCertificateUrl,
        body: data,
      );
      dev.log("Certificate payment process response: $response");
      return response is Map<String, dynamic> &&
          (response['success'] == true || response['status'] == 'success');
    } catch (e) {
      dev.log("Certificate payment processing failed: $e");
      return false;
    }
  }

  // MODIFIED: Helperπ method to reset selection after successful submission
  void resetSelection() {
    selectedCertificate = null;
    selectedPaymentProvider = null;
    update([requestButtonKey, requestCertificatesListKey]);
  }

  // Delete certificate 
  Future<void> deleteCertificate(String requestId) async {
    try {
      showLoadingDialog();
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      
      final success = await certificateRepo.deleteCertificate(
        clientId: clientId.toString(),
        requestId: requestId,
      );
      
      hideLoadingDialog();
      
      if (success) {
        ToastServices.success("Success", "Certificate deleted successfully");
        await getAllCertificates(page: 1);
      } else {
        ToastServices.error("Error", "Failed to delete certificate");
      }
    } catch (e) {
      hideLoadingDialog();
      LoggerService.log('Error deleting certificate: $e');
      ToastServices.error("Error", e.toString());
    }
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
