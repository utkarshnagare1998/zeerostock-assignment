import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../model/fees_details_total_count_model.dart';
import '../repo/fees_total_repo.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/admission_pending_fees_model.dart';
import '../model/admission_seation_model.dart';
import '../model/fees_details_model.dart';
import '../model/fees_details_reponse_components_model.dart';
import '../model/get_academic_session_model.dart';
import '../repo/fees_repo.dart';

class InstallmentModel {
  final String id;
  final int installmentNumber;
  final String amount;
  final String dueDate;
  final String status;
  final String paymentDate;
  final String totalAmount;
  final String feesDetailsId;

  InstallmentModel({
    required this.id,
    required this.installmentNumber,
    required this.amount,
    required this.dueDate,
    required this.status,
    this.paymentDate = "",
    required this.totalAmount,
    required this.feesDetailsId,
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
  final String? discountAmount;
  final String? totalDiscount;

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
    required this.discountAmount,
    this.totalDiscount,
  });
}

class FeesDetailsController extends GetxController {
  // Unique IDs for GetBuilder
  static const String feeDetailsId = 'fees_details_id';
  static const String templateExpansionId = 'template_expansion_id';
  static const String feesDetailsComponentsId = "feesDetailsComponentsId";
  static const String academicSessionId = "academic_session_id";
  static const String pendingFeesId = "pending_fees_id";

  // Properties
  final List<FeeTemplateModel> feesTemplates = <FeeTemplateModel>[];
  final List<bool> expandedTemplates = <bool>[];
  bool isLoading = true;
  bool hasLoadedData = false;
  bool _isFetchingAll = false;
  bool isLoadingPendingFees = false;
  bool _isOnlyAdmissionIdMode = false;
  int _feesFetchId = 0;
  int _summaryFetchId = 0;

  // Repository instance
  final IFeesRepo feesRepo = FeesRepo();
  final AcadamicFeesRepo acadamicFeesRepo = AcadamicFeesRepo();
  FeesDetailsModelResponse? _feesDetailsModelResponse;
  FeesDetailsModelResponseComponents? _feesDetailsModelResponseComponents;
  FeesDetailsTotalResponceModel? _feesDetailsTotalResponceModel;

  // Academic Session properties
  bool isLoadingFees = true;
  bool isLoadingAcademicSessions = true;
  GetAcademicSessionModel? _getAcademicSessionModel;
  List<Datum> academicSessionsData = <Datum>[];
  List<Datum> currentAcademicSessionsData = <Datum>[];
  Datum? selectedSessionDatum;
  List<SessionData> academicSessions = <SessionData>[];
  List<SessionData> currentAcademicSessions = <SessionData>[];
  SessionData? selectedAcademicSession;
  String? academicSessionIdValue;
  String? get academicSessionIds => academicSessionIdValue;

  // Getters
  FeesDetailsModelResponse? get feesDetailsResponse =>
      _feesDetailsModelResponse;
  FeesDetailsModelResponseComponents? get feesDetailsModelResponseComponents =>
      _feesDetailsModelResponseComponents;
  FeesDetailsTotalResponceModel? get feesDetailsTotalResponceModel =>
      _feesDetailsTotalResponceModel;
  AdmissionPendingFeesModel? admissionPendingFeesModel;

  @override
  void onInit() {
    super.onInit();
    _initApis();
  }

  Future<void> _initApis() async {
    if (hasLoadedData) return;
    hasLoadedData = true;
    await fetchAcademicSessionss();
    await fetchFeesTotalDetails();
    await fetchFeesDetails();
    await fetchPendingFees();
  }

  void refreshData() {
    _isOnlyAdmissionIdMode = false;
    _refreshAllData();
  }

  // Method to refresh all data
  Future<void> _refreshAllData() async {
    if (_isFetchingAll) return;
    _isFetchingAll = true;
    try {
      // Show loading state
      isLoading = true;
      update([feeDetailsId, academicSessionId]);

      // Refresh all data in parallel for better performance
      await fetchAcademicSessionss();
      await Future.wait([
        Future(() => fetchFeesTotalDetails()),
        Future(() => fetchFeesDetails()),
        Future(() => fetchPendingFees()),
      ]);

      LoggerService.log("All data refreshed successfully");
    } catch (e) {
      LoggerService.log("Error refreshing data: $e");
      ToastServices.error("Error", "Failed to refresh data");
    } finally {
      isLoading = false;
      update([feeDetailsId, academicSessionId]);
      _isFetchingAll = false;
    }
  }

  // Toggle expansion state of fee template
  void toggleTemplateExpansion(int index) {
    if (index < expandedTemplates.length) {
      expandedTemplates[index] = !expandedTemplates[index];
      update(["${templateExpansionId}_$index"]);
    }
  }

  void resetExpansionState() {
    for (int i = 0; i < expandedTemplates.length; i++) {
        expandedTemplates[i] = false;
    }
    update([feeDetailsId]); 
  }

  // Fetch fees details from API
  Future<void> fetchFeesDetails({bool? onlyAdmissionId}) async {
    final currentFetchId = ++_feesFetchId;
    if (onlyAdmissionId != null) {
      _isOnlyAdmissionIdMode = onlyAdmissionId;
    }
    try {
      isLoading = true;
      isLoadingFees = true;
      update([feeDetailsId]);

      await getFeesDetailsFromApi(
          onlyAdmissionId: onlyAdmissionId ?? _isOnlyAdmissionIdMode);
      if (currentFetchId != _feesFetchId) return;

      // Convert API data to template model
      _convertApiDataToTemplates();

      // Initialize expansion states
      expandedTemplates.clear();
      for (int i = 0; i < feesTemplates.length; i++) {
        expandedTemplates.add(false);
      }

      // Update UI
      isLoading = false;
      isLoadingFees = false;
      update([feeDetailsId]);
    } catch (e) {
      if (currentFetchId != _feesFetchId) return;
      isLoading = false;
      isLoadingFees = false;
      update([feeDetailsId]);
    }
  }

  Future<void> fetchFeesTotalDetails() async {
    if (_isOnlyAdmissionIdMode) {
      await fetchPendingFeesSummary();
      return;
    }
    final currentSummaryId = ++_summaryFetchId;
    try {
      await getFeesDetailsTotalFromApi(onlyAdmissionId: _isOnlyAdmissionIdMode);

      if (currentSummaryId != _summaryFetchId) return;
      update([feeDetailsId]);
    } catch (e) {
      if (currentSummaryId != _summaryFetchId) return;
      ToastServices.error("Error", "Failed to refresh data");
    }
  }

  // Get fees details from API
  Future getFeesDetailsFromApi({bool onlyAdmissionId = false}) async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      String? admissionId =
          GetStorage().read(LocalStorageKeyStrings.admissionId.toString());
             String? userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());

      // Validate required values
      if (clientId == null ||
          clientId.isEmpty ||
          admissionId == null ||
          admissionId.isEmpty) {
        return null;
      }

      String usageAdmissionId = admissionId;
      String usageAcademicSessionId = academicSessionIdValue ?? "";

      if (selectedSessionDatum != null) {
          usageAdmissionId = selectedSessionDatum!.id;
          usageAcademicSessionId = ""; 
      } else if (selectedAcademicSession != null) {
          usageAdmissionId = selectedAcademicSession!.id.toString();
          usageAcademicSessionId = ""; 
      }

      if (onlyAdmissionId) {
        usageAdmissionId = userId ?? "";
        usageAcademicSessionId = "";
      }

      Map<String, dynamic> data = {
          "client_id": clientId,
          "addmission_id": usageAdmissionId,
          "academic_session": usageAcademicSessionId,
      };

      _feesDetailsModelResponse = await feesRepo.getFeesDetails(data: data);

      return _feesDetailsModelResponse;
    } catch (e) {
   
      rethrow;
    }
  }
  Future getFeesDetailsTotalFromApi({bool onlyAdmissionId = false}) async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      String? admissionId =
          GetStorage().read(LocalStorageKeyStrings.admissionId);
      String? userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      String usageAdmissionId = admissionId.toString();
      String usageAcademicSessionId = academicSessionIdValue ?? "";

      if (selectedSessionDatum != null) {
          usageAdmissionId = selectedSessionDatum!.id;
          usageAcademicSessionId = selectedSessionDatum!.academicSessions.id;
      } else if (selectedAcademicSession != null) {
          usageAdmissionId = selectedAcademicSession!.id.toString();
          usageAcademicSessionId = "";
      } 
      
      if (onlyAdmissionId) {
        usageAdmissionId = userId ?? "";
        usageAcademicSessionId = "";
      }

      _feesDetailsTotalResponceModel =
          await acadamicFeesRepo.getFeesTotalDetails(
              clientId: clientId,
              addmitionId: usageAdmissionId,
              academicSessionId: usageAcademicSessionId);
      return _feesDetailsTotalResponceModel;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> fetchPendingFeesSummary() async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      String? userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      if (clientId == null || userId == null) return;

      _feesDetailsTotalResponceModel = await acadamicFeesRepo.getPendingFeesSummary(
        clientId: clientId,
        admissionId: userId,
      );
      update([feeDetailsId]);
    } catch (e) {
      LoggerService.log("Error fetching pending fees summary: $e");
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
          String formattedDueDate = installment.dueDate?.toIso8601String() ?? "";
            String paymentDate = "";
            String status = _mapStatusString(installment.status);

            // If paid, get the payment date
            if (status == "Paid" && installment.updatedAt != null) {
              paymentDate = installment.updatedAt!.toIso8601String();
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
                totalAmount: installment.totalAmount.toString(),
              feesDetailsId: installment.feesDetailsId ?? feesDetail.id ?? "", // Add this line
              ),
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
              discountAmount: feesDetail.installments!.isNotEmpty
                  ? feesDetail.installments!.first.discount?.toString()
                  : null,
              totalDiscount: feesDetail.totalDiscount?.toString() ?? "0",
            ),
          );
        }
      }
    }
  }
  // Format date from API to UI format with IST conversion
  String _formatDate(DateTime? date) {
    if (date == null) return "";

    // Convert UTC to IST (UTC + 5:30)
    final istDate = date.toUtc().add(const Duration(hours: 5, minutes: 30));

    return "${istDate.day} ${_getMonthName(istDate.month)} ${istDate.year}";
  }

  // Format date string from backend with IST conversion
  String _formatDateString(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "";

    try {
      // Parse the date string (assuming it's in UTC from backend)
      final utcDate = DateTime.parse(dateStr);

      // Convert to IST (UTC + 5:30)
      final istDate = utcDate.toUtc().add(const Duration(hours: 5, minutes: 30));

      return "${istDate.day} ${_getMonthName(istDate.month)} ${istDate.year}";
    } catch (e) {
      LoggerService.log('Error formatting date string in fees details: $e');
      return dateStr ; // Return original string if parsing fails
    }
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
      case "partially_paid":
        return "Partially Paid";
      default:
        return "Pending";
    }
  }

  // Get fee details components from API
  Future getFeesDetailsComponents(String templeteId) async {
    try {
      isLoading = true;
      update([feesDetailsComponentsId]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString()) ?? "";

      Map<String, dynamic> data = {
        "client_id": clientId,
      };

      _feesDetailsModelResponseComponents = await feesRepo
          .getFeesDetailsComponnents(templeteId: templeteId, data: data);

      // Process fee templates data if needed
      if (_feesDetailsModelResponseComponents != null) {
        LoggerService.log("Loaded fee templates successfully");
      } else {
        LoggerService.log("No fee templates found or response is null");
      }

      isLoading = false;
      update([feesDetailsComponentsId]);
      return _feesDetailsModelResponseComponents;
    } catch (e) {
      isLoading = false;
      update([feesDetailsComponentsId]);
      ToastServices.error("Error",
          "Something went wrong while loading fee templates. Please try again later!");
      LoggerService.log("Error loading fee templates: $e");
      throw e;
    }
  }

  Future<void> fetchAcademicSessionss() async {
    try {
      isLoadingAcademicSessions = true;
      update([academicSessionId]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (clientId == null) {
        isLoadingAcademicSessions = false;
        update([academicSessionId]);
        return;
      }

      _getAcademicSessionModel = await feesRepo.getAcademicSessionss(clientId: clientId);

      if (_getAcademicSessionModel != null && _getAcademicSessionModel!.data.isNotEmpty) {
        academicSessionsData.clear();
        currentAcademicSessionsData.clear();
        academicSessions.clear();
        currentAcademicSessions.clear();
        
        for (var datum in _getAcademicSessionModel!.data) {
          academicSessionsData.add(datum);
          
          final session = SessionData(
            id: datum.academicSessions.id,
            session: datum.academicSessions.session,
            startDate: datum.academicSessions.startDate,
            endDate: datum.academicSessions.endDate,
            isCurrent: datum.academicSessions.isCurrent,
            enabled: true,
          );
          
          academicSessions.add(session);
          
          if (datum.academicSessions.isCurrent == true) {
            currentAcademicSessionsData.add(datum);
            currentAcademicSessions.add(session);
          }
        }

        LoggerService.log("Loaded ${academicSessionsData.length} academic sessions from GetAcademicSessionModel");

        if (currentAcademicSessionsData.isNotEmpty) {
          selectedSessionDatum = currentAcademicSessionsData.first;
          selectedAcademicSession = currentAcademicSessions.first;
        } else if (academicSessionsData.isNotEmpty) {
          selectedSessionDatum = academicSessionsData.first;
          selectedAcademicSession = academicSessions.first;
        } else {
          selectedSessionDatum = null;
          selectedAcademicSession = null;
        }
        
        academicSessionIdValue = selectedAcademicSession?.id;
      }

      isLoadingAcademicSessions = false;
      update([academicSessionId]);
    } catch (e) {
      LoggerService.log("Error in fetchAcademicSessions: $e");
      isLoadingAcademicSessions = false;
      ToastServices.error(
          "Error", "Failed to load academic sessions: ${e.toString()}");
      update([academicSessionId]);
    }
  }

  // Session selection method
  void changeAcademicSession(SessionData? newSession,
      {bool triggerFetch = true, bool onlyAdmissionId = false}) {
    if (newSession != null) {
      final actualSession = academicSessions.firstWhereOrNull((e) => e.id == newSession.id) ?? newSession;
      
      selectedAcademicSession = actualSession;
      academicSessionIdValue = actualSession.id;
      _isOnlyAdmissionIdMode = onlyAdmissionId;

      selectedSessionDatum = academicSessionsData.firstWhereOrNull(
          (e) => e.academicSessions.id == actualSession.id);

      // Log selected session details
      LoggerService.log(
          "Changed to session: ${selectedAcademicSession?.session} (ID: ${selectedAcademicSession?.id})");

      update([academicSessionId]);

      if (triggerFetch) {
        if (!onlyAdmissionId) {
          feesTemplates.clear();
          _feesDetailsTotalResponceModel = null;
        }

        // Refresh fees details with the new academic session
        fetchFeesTotalDetails();
        fetchFeesDetails(onlyAdmissionId: _isOnlyAdmissionIdMode);
      }
    }
  }

  Future<void> fetchPendingFees() async {
    try {
      isLoadingPendingFees = true;
      update([pendingFeesId]);

      String? admissionId =
          GetStorage().read(LocalStorageKeyStrings.admissionId.toString());
            String? userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());

      if (admissionId == null || admissionId.isEmpty) {
        isLoadingPendingFees = false;
        update([pendingFeesId]);
        return;
      }

      Map<String, dynamic> data = {
       'user_id':userId
      };

      admissionPendingFeesModel =
          await feesRepo.getPendingFees(data: data, admissionId: admissionId);

      isLoadingPendingFees = false;
      update([pendingFeesId, academicSessionId]);
    } catch (e) {
      isLoadingPendingFees = false;
      update([pendingFeesId, academicSessionId]);
      LoggerService.log("Error fetching pending fees: $e");
    }
  }

  Future<void> fetchFeesPaymentHistoryWithUserId() async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      String? userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      if (clientId == null || userId == null) return;
      final response = await feesRepo.getFeesPaymentHistory(
        data: {"type": "receipt"},
        clientId: clientId,
        academicSessionId: userId,
      );
      
      if (response != null && response.success == true) {
         LoggerService.log("Fetched Payment History ${response.payments?.length} records");
      }

    } catch (e) {
      LoggerService.log("Error fetching fees payment history: $e");
    }
  }

  Future<void> deleteInstallment({required String installmentId}) async {
    try {
      isLoading = true;
      update([feeDetailsId, pendingFeesId]);
      
      final response = await feesRepo.deleteInstallment(installmentId: installmentId);
      
      if (response != null && response["success"] == true) {
        String message = response["message"] ?? "Installment deleted successfully";
        ToastServices.success("Success", message);
        await _refreshAllData();
      } else {
        String message = response != null && response["message"] != null 
            ? response["message"] 
            : "Failed to delete installment";
        ToastServices.error("Error", message);
      }
    } catch (e) {
      LoggerService.log("Error in deleteInstallment controller: $e");
      ToastServices.error("Error", "An unexpected error occurred");
    } finally {
      isLoading = false;
      update([feeDetailsId, pendingFeesId]);
    }
  }
}
