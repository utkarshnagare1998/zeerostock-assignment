


import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../model/hostel_fee_admission.dart';
import '../model/hostel_fee_details_model.dart' show FeesDetailsModelResponse;
import '../model/hostel_fee_response.dart';
import '../model/hostel_fees_total_calculetion_model.dart';
import '../repo/hostel_fee_repo.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';


import '../../../../utils/logger_service.dart';

class InstallmentModel {
  final String id;
  final int installmentNumber;
  final String amount;
  final String dueDate;
  final String status;
  final String paymentDate;
  final String totalAmount;
  final String totalDiscountAmount;

  InstallmentModel({
    required this.id,
    required this.installmentNumber,
    required this.amount,
    required this.dueDate,
    required this.status,
    this.paymentDate = "",
    required this.totalAmount,
    required this.totalDiscountAmount,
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
  final String totalDiscountAmount;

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
    required this.totalDiscountAmount,
  });
}
class HostelFeeController extends GetxController 
{


static const String feeDetailsId = 'fees_details_id';
  static const String templateExpansionId = 'template_expansion_id';
  static const String feesDetailsComponentsId = "feesDetailsComponentsId";
  static const String academicSessionId = "academic_session_id";

  // Properties
  final List<FeeTemplateModel> feesTemplates = <FeeTemplateModel>[];
  final List<bool> expandedTemplates = <bool>[];
  bool isLoading = true;

  // Repository instance
  final HostelFeesRepo feesRepo = HostelFeesRepo();
  FeesDetailsModelResponse? _feesDetailsModelResponse;
  FeesDetailsModelResponseComponents? _feesDetailsModelResponseComponents;
    HostelFeesTotalResponceModel? _hostelFeesTotalResponceModel;

  // Academic Session properties
  bool isLoadingAcademicSessions = true;
  List<SessionData> academicSessions = <SessionData>[];
  SessionData? selectedAcademicSession;
  String? academicSessionIdValue;
  String? get academicSessionIds => academicSessionIdValue;

  // Getters
  FeesDetailsModelResponse? get feesDetailsResponse =>
      _feesDetailsModelResponse;
  FeesDetailsModelResponseComponents? get feesDetailsModelResponseComponents =>
      _feesDetailsModelResponseComponents;
   HostelFeesTotalResponceModel? get hostelFeesTotalResponceModel =>
    _hostelFeesTotalResponceModel;

  @override
  void onInit() {
    super.onInit();
    _initApis();
  } 
  Future<void> _initApis() async {
    // await fetchAcademicSessions(); 
    await fetchFeesDetails();
    await fetchFeesTotalDetails();    
      }

  void refreshData() {
    // Add slight delay to ensure external process is complete
    Future.delayed(const Duration(milliseconds: 500), () {
      _refreshAllData();
    });
  }

  // Method to refresh all data
  Future<void> _refreshAllData() async {
    try {
      // Show loading state
      isLoading = true;
      update([feeDetailsId, academicSessionId]);

      // Refresh all data in parallel for better performance
      await Future.wait([
        // Future(() => fetchAcademicSessions()),
         Future(()=>fetchFeesTotalDetails()),
        Future(() => fetchFeesDetails()),
      ]);

      LoggerService.log("All data refreshed successfully");
    } catch (e) {
      LoggerService.log("Error refreshing data: $e");
      ToastServices.error("Error", "Failed to refresh data");
    } finally {
      isLoading = false;
      update([feeDetailsId, academicSessionId]);
    }
  }

  // Toggle expansion state of fee template
  void toggleTemplateExpansion(int index) {
    if (index < expandedTemplates.length) {
      expandedTemplates[index] = !expandedTemplates[index];
      update(["${templateExpansionId}_$index"]);
    }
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
    Future<void>  fetchFeesTotalDetails() async {
    try {
      isLoading = true;
      update([feeDetailsId]);
      await getFeesTotalDetailsFromApi();
      _convertApiDataToTemplates();
      for (int i = 0; i < feesTemplates.length; i++) {
        expandedTemplates.add(false);
      }
      isLoading = false;
      update([feeDetailsId]);
    } catch (e) {
      isLoading = false;
       ToastServices.error("Error", "Failed to refresh data");
      update([feeDetailsId]);
    }
  }

  // Get fees details from API
  Future getFeesDetailsFromApi() async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      String? admissionId =
          GetStorage().read(LocalStorageKeyStrings.hostelAddmissionId.toString());

      // Validate required values
      if (clientId == null ||
          clientId.isEmpty ||
          admissionId == null ||
          admissionId.isEmpty) {
        return null;
      }

      Map<String, dynamic> data = {
        // "client_id": clientId,
        "addmission_id": admissionId,
        // "academic_session": academicSessionIdValue ?? "",
      };

      _feesDetailsModelResponse = await feesRepo.getFeesDetails(data: data);
      return _feesDetailsModelResponse;
    } catch (e) {
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
      rethrow;
    }
  }
Future getFeesTotalDetailsFromApi() async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      String? admissionId =
          GetStorage().read(LocalStorageKeyStrings.hostelAddmissionId.toString());
      if (clientId == null ||
          clientId.isEmpty ||
          admissionId == null ||
          admissionId.isEmpty) {
        return null;
      }
      _hostelFeesTotalResponceModel = await feesRepo.getFeesTotalDetails(clientId: clientId,addmitionId: admissionId);
      return _hostelFeesTotalResponceModel;
    } catch (e) {
      rethrow;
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
                totalAmount: installment.totalAmount.toString(),
                totalDiscountAmount: installment.discount.toString(
              ),)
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
              totalDiscountAmount: feesDetail.totalDiscount.toString(),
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
      LoggerService.log('Error formatting date string: $e');
      return dateStr; // Return original string if parsing fails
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

  // Fetch academic sessions
  // Future<void> fetchAcademicSessions() async {
  //   try {
  //     isLoadingAcademicSessions = true;
  //     update([academicSessionId]);

  //     String? clientId =
  //         GetStorage().read(LocalStorageKeyStrings.clientId.toString());
  //     if (clientId == null) {
  //       ToastServices.error("Error", "Client ID not found");
  //       isLoadingAcademicSessions = false;
  //       update([academicSessionId]);
  //       return;
  //     }

  //     final response = await feesRepo.getAcademicSessions(clientId: clientId);

  //     if (response != null && response.academicSessions != null) {
  //       // Clear and fill the list
  //       academicSessions.clear();
  //       academicSessions.addAll(response.academicSessions!);

  //       LoggerService.log("Loaded ${academicSessions.length} academic sessions");

  //       // Set default selected session if available
  //       if (academicSessions.isNotEmpty) {
  //         // Find the active session or use the first one
  //         SessionData? activeSession;

  //         // Try to find current session
  //         for (final session in academicSessions) {
  //           if (session.isCurrent == true) {
  //             activeSession = session;
  //             break;
  //           }
  //         }

  //         // If no current session found, use the first one
  //         if (activeSession == null && academicSessions.isNotEmpty) {
  //           activeSession = academicSessions.first;
  //         }

  //         if (activeSession != null) {
  //           selectedAcademicSession = activeSession;
  //           academicSessionIdValue = activeSession.id;

  //           // Log selected session details
  //           LoggerService.log("Selected session: ${selectedAcademicSession?.session} (ID: ${selectedAcademicSession?.id})");
  //         }
  //       }
  //     } else {
  //       // ToastServices.error("Error", "Failed to load academic sessions");
  //     }

  //     isLoadingAcademicSessions = false;
  //     update([academicSessionId]);
  //   } catch (e) {
  //     LoggerService.log("Error in fetchAcademicSessions: $e");
  //     isLoadingAcademicSessions = false;
  //     ToastServices.error(
  //         "Error", "Failed to load academic sessions: ${e.toString()}");
  //     update([academicSessionId]);
  //   }
  // }

  // Session selection method
  void changeAcademicSession(SessionData? newSession) {
    if (newSession != null && newSession.id != selectedAcademicSession?.id) {
      selectedAcademicSession = newSession;
      academicSessionIdValue = newSession.id;

      // Log selected session details
      LoggerService.log("Changed to session: ${selectedAcademicSession?.session} (ID: ${selectedAcademicSession?.id})");

      update([academicSessionId]);

      // Refresh fees details with the new academic session
      fetchFeesDetails();
    }
  }
  Future<void> deleteInstallment({required String installmentId}) async {
    try {
      isLoading = true;
      update([feeDetailsId]);
      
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
      update([feeDetailsId]);
    }
  }
}





