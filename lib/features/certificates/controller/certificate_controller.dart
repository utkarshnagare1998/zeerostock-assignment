import 'dart:io';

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
import '../model/payment_provider_model.dart';
import 'package:go_router/go_router.dart';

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
      print(
          'Deselected Certificate - ID: ${certificate.id}, Name: ${certificate.name}');
    } else {
      // Select the new certificate
      selectedCertificate = certificate;
      print(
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
                  isPaid: cert.isPaid ?? false,
                  amount: cert.fees ?? 0,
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

  GetRequestCertificateResponse? _getRequestCertificateResponse;
  GetRequestCertificateResponse? get getRequestCertificateResponse =>
      _getRequestCertificateResponse;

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
            ? "https://platform.baap.company/certificates/certificates/request?certificateId=${selectedCertificate!.id}"
            : "https://platform.baap.company/certificates/certificates/request?certificateId=${selectedCertificate!.id}";

        // Handle payment for the selected certificate
        Map<String, dynamic> paymentData = {
          "certificate_id": selectedCertificate!.id,
          "client_id": clientId,
          "user_id": userId,
          "provider_id": selectedPaymentProvider?.id,
          "gateway": selectedPaymentProvider?.providerName?.toLowerCase() ??
              "cashfree",
          "amount": selectedCertificate!.amount,
          // "return_url": "schoolbook://certificates/certificates/request?certificateId=${selectedCertificate!.id}",
          "return_url": returnUrl,
          "date": DateTime.now().toIso8601String(),
          "remarks": "Certificate payment for ${selectedCertificate!.name}"
        };

        showLoadingDialog();
        final paymentUrl =
            await certificateRepo.requestCertificatePayment(data: paymentData);
        hideLoadingDialog();
        getAllRequestCertificates();

        if (paymentUrl != null) {
          launchWebUrl(paymentUrl);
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
          "client_id": clientId
        };

        showLoadingDialog();
        success = await certificateRepo.requestCertificate(data: requestData);
        hideLoadingDialog();

        if (success) {
          getAllRequestCertificates();
          ToastServices.success(
              "Success", "Certificate request submitted successfully");
          resetSelection();
          LocalStorageKeyStrings.appNavKey.currentContext?.pop();
        } else {
          LocalStorageKeyStrings.appNavKey.currentContext?.pop();
          ToastServices.error("Error", "Failed to submit certificate request");
        }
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

  // MODIFIED: Helperπ method to reset selection after successful submission
  void resetSelection() {
    selectedCertificate = null;
    selectedPaymentProvider = null;
    update([requestButtonKey, requestCertificatesListKey]);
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
