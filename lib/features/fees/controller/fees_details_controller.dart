import 'dart:developer';
import 'dart:io';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/fees/model/admission_seation_model.dart';
import 'package:office_book_app/utils/logger_service.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/mic/payment_webview_screen.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../certificates/model/payment_provider_model.dart';
import '../model/fees_details_model.dart';
import '../model/fees_details_reponse_components_model.dart';
import '../repo/fees_repo.dart';
import 'package:flutter/material.dart';
import 'dart:developer' as dev;

class InstallmentModel {
  final String id;
  final int installmentNumber;
  final String amount;
  final String dueDate;
  final String status;
  final String paymentDate;
  final String totalAmount;

  InstallmentModel({
    required this.id,
    required this.installmentNumber,
    required this.amount,
    required this.dueDate,
    required this.status,
    this.paymentDate = "",
    required this.totalAmount,
  });
}

class FeeTemplateModel {
  final String id;
  final String templeteId;
  final String templateName;
  final String totalAmount;
  final String paidAmount;
  final String remainingAmount;
  final dynamic isFullyPaid;
  final List<InstallmentModel> installments;
  final bool hasPendingPayments;

  FeeTemplateModel({
    required this.id,
    required this.templateName,
    required this.totalAmount,
    required this.templeteId,
    required this.paidAmount,
    required this.remainingAmount,
    required this.isFullyPaid,
    required this.installments,
    required this.hasPendingPayments,
  });
}

class FeesDetailsController extends GetxController {
  // Unique IDs for GetBuilder
  static const String feeDetailsId = 'fees_details_id';
  static const String templateExpansionId = 'template_expansion_id';
  static const String fff = "feesDetailsComponentsId";

  // Properties
  final List<FeeTemplateModel> feesTemplates = <FeeTemplateModel>[];
  final List<bool> expandedTemplates = <bool>[];
  bool isLoading = true;

  // Repository instance
  final FeesRepo feesRepo = FeesRepo();
  FeesDetailsModelResponse? _feesDetailsModelResponse;
  FeesDetailsModelResponseComponents? _feesDetailsModelResponseComponents;

  FeesDetailsModelResponse? get feesDetailsResponse =>
      _feesDetailsModelResponse;
  FeesDetailsModelResponseComponents? get feesDetailsModelResponseComponents =>
      _feesDetailsModelResponseComponents;

  @override
  void onInit() {
    super.onInit();
    fetchFeesDetails();
    getPaymentProviders();
    fetchAcademicSessions();
  }

  void refreshData() {
    // Add slight delay to ensure external process is complete
    Future.delayed(const Duration(milliseconds: 500), () {
      _refreshAllData();
    });
  }

  // ADDED: Method to refresh all data
  Future<void> _refreshAllData() async {
    try {
      // Show loading state
      isLoading = true;
      update([feeDetailsId, paymentProvidersKey, academicSessionId]);

      // Refresh all data in parallel for better performance
      await Future.wait([
        Future(() => fetchFeesDetails()),
        Future(() => getPaymentProviders()),
        Future(() => fetchAcademicSessions()),
      ]);

      dev.log("All data refreshed successfully");
    } catch (e) {
      dev.log("Error refreshing data: $e");
      ToastServices.error("Error", "Failed to refresh data");
    } finally {
      isLoading = false;
      update([feeDetailsId, paymentProvidersKey, academicSessionId]);
    }
  }

  // Toggle expansion state of fee template
  void toggleTemplateExpansion(int index) {
    if (index < expandedTemplates.length) {
      expandedTemplates[index] = !expandedTemplates[index];
      update(["${templateExpansionId}_$index"]);
    }
  }

  Future<void> payInstallment(
    String installmentId,
    String feesDetailsId,
    String admissionId,
    String templeteId,
    String clientId,
    String academicSessionId,
    String userId,
    int amount,
    String providerId,
    String providerName,
  ) async {
    String dateTime = DateTime.now().toIso8601String();

    final String returnUrl = Platform.isIOS
        ? "https://baapcompany.com/payment-return?templateId=${Uri.encodeComponent(installmentId)}&admissionId=${Uri.encodeComponent(admissionId)}"
        : "https://baapcompany.com/payment-return?templateId=${Uri.encodeComponent(installmentId)}&admissionId=${Uri.encodeComponent(admissionId)}";

    final Map<String, dynamic> data = {
      "fees_details_id": feesDetailsId,
      "user_id": userId,
      "addmission_id": admissionId,
      "installment_id": installmentId,
      "academic_session_id": academicSessionId,
      "client_id": clientId,
      "other_amount": amount,
      "remarks": " ",
      "date": dateTime,
      "gateway": providerName,
      "provider_id": providerId,
      "return_url": returnUrl,
    };

    // Check if data is empty
    if (data.values.any((value) =>
        value == null ||
        value.toString().isEmpty ||
        (value is int && value == 0))) {
      ToastServices.error(
          "Payment", "Please fill in all required payment details.");
      return;
    }

    LoggerService.log(data);

    try {
      final result = await feesRepo.initialPayment(data: data);

      if (result is Map<String, dynamic> && result['success'] == true) {
        final paymentUrl = result['payment_url'];

        if (paymentUrl != null && paymentUrl is String) {
          // FIXED: Call the method without passing controller instance
          await _openPaymentWebView(paymentUrl, admissionId, feesDetailsId);
        } else {
          ToastServices.error("Payment", "Invalid payment URL");
        }
      } else {
        ToastServices.error(
            "Payment", result['message'] ?? "Failed to initiate payment");
      }
    } catch (e) {
      ToastServices.error("Payment", "Error: ${e.toString()}");
    }
  }

  // MOVED INSIDE CONTROLLER: Payment WebView method
  Future<void> _openPaymentWebView(
      String paymentUrl, String admissionId, String feesDetailsId) async {
    final context = LocalStorageKeyStrings.appNavKey.currentContext!;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PaymentWebView(
          paymentUrl: paymentUrl,
          paymentType: PaymentType.fees,
          onPaymentComplete: (bool success, Map<String, String>? params) async {
            // Safely close the WebView if context is still valid
            if (context.mounted) {
              Navigator.of(context).pop();
            }

            // ALWAYS refresh data first (regardless of success/failure)
            await _refreshAllData();

            if (success && params != null) {
              final payload = params['payload'];
              final feesPaymentId = params['feesPaymentId'];

              if (payload != null && feesPaymentId != null) {
                // Call payment processing API
                final processed = await _processPayment(feesPaymentId, payload);

                if (processed) {
                  ToastServices.success(
                      "Payment", "Payment completed successfully!");
                  _handlePaymentSuccess(admissionId, feesDetailsId);
                  // Refresh data again after successful processing
                  await _refreshAllData();
                } else {
                  ToastServices.error("Payment", "Payment verification failed");
                }
              } else {
                ToastServices.error("Payment", "Invalid payment response");
              }
            } else {
              ToastServices.error("Payment", "Payment was cancelled or failed");
            }
          },
        ),
      ),
    );
  }


  // MOVED INSIDE CONTROLLER: Payment processing method
  Future<bool> _processPayment(String paymentId, String payload) async {
    try {
      final response = await NetworkService().postRequest(
        EndPoint.paymentProcessUrl,
        body: {"payment_id": paymentId, "payload": payload},
      );

      dev.log("Payment process response: $response");
      return response is Map<String, dynamic> && response['success'] == true;
    } catch (e) {
      dev.log("Payment processing failed: $e");
      return false;
    }
  }

  // MOVED INSIDE CONTROLLER: Payment success handler
  void _handlePaymentSuccess(String admissionId, String feesDetailsId) {
    dev.log("Payment successful for admission: $admissionId");
    // Additional success handling can be added here if needed
  }

  // Fetch fees details from API
  Future<void> fetchFeesDetails() async {
    try {
      isLoading = true;
      update([feeDetailsId]);

      await getFeesDetailsFromApi();

      // Convert API data to template model
      _convertApiDataToTemplates();

      // Initialize expansion states
      expandedTemplates.clear();
      for (int i = 0; i < feesTemplates.length; i++) {
        expandedTemplates.add(false);
      }

      // Update UI
      isLoading = false;
      update([feeDetailsId]);
    } catch (e) {
      isLoading = false;
      Get.snackbar('Error', 'Failed to load fees details: ${e.toString()}');
      update([feeDetailsId]);
    }
  }

  // Get fees details from API
  Future getFeesDetailsFromApi() async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      String? admissionId =
          GetStorage().read(LocalStorageKeyStrings.admissionId.toString());

      // Validate required values
      if (clientId == null ||
          clientId.isEmpty ||
          admissionId == null ||
          admissionId.isEmpty) {
        return null;
      }
      Map<String, dynamic> data = {
        "client_id": clientId,
        "addmission_id": admissionId
      };
      _feesDetailsModelResponse = await feesRepo.getFeesDetails(data: data);
      return _feesDetailsModelResponse;
    } catch (e) {
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
      throw e;
    }
  }

  // Convert API data to template models
  void _convertApiDataToTemplates() {
    feesTemplates.clear();

    if (_feesDetailsModelResponse?.feesDetails != null) {
      for (var feesDetail in _feesDetailsModelResponse!.feesDetails!) {
        if (feesDetail.installments != null) {
          List<InstallmentModel> installments = [];
          bool hasPendingPayments = false;

          for (var installment in feesDetail.installments!) {
            // Format the date
            String formattedDueDate = _formatDate(installment.dueDate);
            String paymentDate = "";
            String status = _mapStatusString(installment.status);

            // If paid, get the payment date
            if (status == "Paid" && installment.updatedAt != null) {
              paymentDate = _formatDate(installment.updatedAt);
            }

            // Check if any installment is not paid
            if (status != "Paid") {
              hasPendingPayments = true;
            }

            // Add installment
            installments.add(
              InstallmentModel(
                  id: installment.id ?? "",
                  installmentNumber: installment.installmentNumber ?? 0,
                  amount: installment.amount ?? "0",
                  dueDate: formattedDueDate,
                  status: status,
                  paymentDate: paymentDate,
                  totalAmount: installment.totalAmount.toString()),
            );
          }

          // Add template with all its installments
          feesTemplates.add(
            FeeTemplateModel(
              id: feesDetail.id ?? "",
              templateName: feesDetail.templateName ?? "Unknown Template",
              totalAmount: feesDetail.templateTotal?.toString() ?? "0",
              paidAmount: feesDetail.totalPaid?.toString() ?? "0",
              remainingAmount: feesDetail.remainingAmount?.toString() ?? "0",
              isFullyPaid: feesDetail.isFullyPaid,
              installments: installments,
              hasPendingPayments: hasPendingPayments,
              templeteId: feesDetail.templateId.toString(),
            ),
          );
        }
      }
    }
  }

  // Format date from API to UI format
  String _formatDate(DateTime? date) {
    if (date == null) return "";
    return "${date.day} ${_getMonthName(date.month)} ${date.year}";
  }

  // Helper method to get month name
  String _getMonthName(int month) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec"
    ];
    return months[month - 1];
  }

  // Map API status to UI status
  String _mapStatusString(String? apiStatus) {
    if (apiStatus == null) return "Pending";

    switch (apiStatus.toLowerCase()) {
      case "paid":
        return "Paid";
      case "pending":
        return "Pending";
      case "overdue":
        return "Overdue";
      default:
        return "Pending";
    }
  }

  // Get fee details components from API
  Future getFeesDetailsComponnents(String templeteId) async {
    try {
      isLoading = true;
      update([fff]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString()) ?? "";

      Map<String, dynamic> data = {
        "client_id": clientId,
      };

      _feesDetailsModelResponseComponents = await feesRepo
          .getFeesDetailsComponnents(templeteId: templeteId, data: data);

      // Process fee templates data if needed
      if (_feesDetailsModelResponseComponents != null &&
          _feesDetailsModelResponseComponents! != null) {
        // Perform any additional processing here if needed
        print("Loaded ${_feesDetailsModelResponseComponents} fee templates");
      } else {
        print("No fee templates found or response is null");
      }

      isLoading = false;
      update([fff]);
      return _feesDetailsModelResponseComponents;
    } catch (e) {
      isLoading = false;
      update([fff]);
      ToastServices.error("Error",
          "Something went wrong while loading fee templates. Please try again later!");
      print("Error loading fee templates: $e");
      throw e;
    }
  }

  // Academic Session properties
  static const String academicSessionId = "academic_session_id";
  bool isLoadingAcademicSessions = true;
  List<SessionData> academicSessions = <SessionData>[];
  SessionData? selectedAcademicSession;
  String? academicSessionIdValue;

  // Fetch academic sessions
  Future<void> fetchAcademicSessions() async {
    try {
      isLoadingAcademicSessions = true;
      update([academicSessionId]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (clientId == null) {
        ToastServices.error("Error", "Client ID not found");
        isLoadingAcademicSessions = false;
        update([academicSessionId]);
        return;
      }

      final response = await feesRepo.getAcademicSessions(clientId: clientId);

      if (response != null && response.academicSessions != null) {
        // Clear and fill the list
        academicSessions.clear();
        academicSessions.addAll(response.academicSessions!);

        log("Loaded ${academicSessions.length} academic sessions");

        // Set default selected session if available
        if (academicSessions.isNotEmpty) {
          // Find the active session or use the first one
          SessionData? activeSession;

          // Try to find current session
          for (final session in academicSessions) {
            if (session.isCurrent == true) {
              activeSession = session;
              break;
            }
          }

          // If no current session found, use the first one
          if (activeSession == null && academicSessions.isNotEmpty) {
            activeSession = academicSessions.first;
          }

          if (activeSession != null) {
            selectedAcademicSession = activeSession;
            academicSessionIdValue = activeSession.id;

            // Log selected session details
            log("Selected session: ${selectedAcademicSession?.session} (ID: ${selectedAcademicSession?.id})");
          }
        }
      } else {
        ToastServices.error("Error", "Failed to load academic sessions");
      }

      isLoadingAcademicSessions = false;
      update([academicSessionId]);
    } catch (e) {
      log("Error in fetchAcademicSessions: $e");
      isLoadingAcademicSessions = false;
      ToastServices.error(
          "Error", "Failed to load academic sessions: ${e.toString()}");
      update([academicSessionId]);
    }
  }

  // Session selection method
  void changeAcademicSession(SessionData? newSession) {
    if (newSession != null && newSession.id != selectedAcademicSession?.id) {
      selectedAcademicSession = newSession;
      academicSessionIdValue = newSession.id;

      // Log selected session details
      log("Changed to session: ${selectedAcademicSession?.session} (ID: ${selectedAcademicSession?.id})");

      update([academicSessionId]);

      // Refresh fees details with the new academic session
      fetchFeesDetails();
    }
  }

  // Payment provider properties
  final String paymentProvidersKey = "paymentProviderKeyWidget";
  bool isLoadingPaymentProviders = false;
  PaymentProviderGatewayResponse? _paymentProviderResponse;
  List<Datum> get paymentProviders => _paymentProviderResponse?.data ?? [];
  Datum? selectedPaymentProvider;

  Future<void> getPaymentProviders() async {
    try {
      isLoadingPaymentProviders = true;
      _paymentProviderResponse = null;
      selectedPaymentProvider = null;

      update([paymentProvidersKey]);
      _paymentProviderResponse = await feesRepo.GetPaymentProviderGateway();
      isLoadingPaymentProviders = false;
      update([paymentProvidersKey]);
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
    update([paymentProvidersKey]);
  }
}
