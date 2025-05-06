import 'dart:ffi';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/mic/office_book_webluncher.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/fees_details_model.dart';
import '../model/fees_details_reponse_components_model.dart';
import '../repo/fees_repo.dart';

class InstallmentModel {
  final String id;
  final int installmentNumber;
  final String amount;
  final String dueDate;
  final String status;
  final String paymentDate;

  InstallmentModel({
    required this.id,
    required this.installmentNumber,
    required this.amount,
    required this.dueDate,
    required this.status,
    this.paymentDate = "",
  });
}

class FeeTemplateModel {
  final String id;
  final String templateName;
  final String totalAmount;
  final String paidAmount;
  final String remainingAmount;
  final int? isFullyPaid;
  final List<InstallmentModel> installments;
  final bool hasPendingPayments;

  FeeTemplateModel({
    required this.id,
    required this.templateName,
    required this.totalAmount,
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
    getFeesDetailsComponnents();
  }

void refreshData() {
  // Add slight delay to ensure external process is complete
  Future.delayed(const Duration(milliseconds: 500), () {
    fetchFeesDetails();
    getFeesDetailsComponnents();
  });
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
      String clientId,
      String academicSessionId,
      int amount,
    ) async {
      String dateTime = DateTime.now().toIso8601String();
      final Map<String, dynamic> data = {
        "fees_details_id": feesDetailsId,
        "installment_id": installmentId,
        "academic_session_id": academicSessionId,
        "client_id": clientId,
        "other_amount": 1,
        "remarks": "",
        "date": dateTime,
        "gateway": "HDFC",
        "admission_id": admissionId,
        "return_url": "schoolbook://payment-return?templateId=${Uri.encodeComponent(installmentId)}&admissionId=${Uri.encodeComponent(admissionId)}",    };

      try {
        final result = await feesRepo.initialPayment(data: data);

        if (result is Map<String, dynamic> && result['success'] == true) {
          final paymentUrl = result['payment_url'];
          if (paymentUrl != null && paymentUrl is String) {
            await launchWebUrl(paymentUrl);
            // Get.delete<FeesDetailsController>();
            ToastServices.success("Payment", "Payment initiated for installment");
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

  // Fetch fees details from API
  void fetchFeesDetails() async {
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
      String? userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());
      Map<String, dynamic> data = {
        "client_id": "178832c7-613c-41ee-9db1-a216d3cad345",
        "addmission_id": "a4a5e0f4-bd9a-4da4-8c1f-d9c0a0364bc9"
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
  Future getFeesDetailsComponnents() async {
    try {
      isLoading = true;
      update([fff]);

      String? clientId = GetStorage()
              .read(LocalStorageKeyStrings.clientId.toString()) ??
          "178832c7-613c-41ee-9db1-a216d3cad345"; // Default value if not found

      Map<String, dynamic> data = {"client_id": clientId};

      _feesDetailsModelResponseComponents =
          await feesRepo.getFeesDetailsComponnents(data: data);

      // Process fee templates data if needed
      if (_feesDetailsModelResponseComponents != null &&
          _feesDetailsModelResponseComponents!.feesTemplates != null) {
        // Perform any additional processing here if needed
        print(
            "Loaded ${_feesDetailsModelResponseComponents!.feesTemplates!.length} fee templates");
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
}

// Class to represent a fee component
// class FeeComponentModel {
//   final String id;
//   final String name;
//   final int amount;
//   final int totalAmount;
//   final bool taxable;
//   final int tax;

//   FeeComponentModel({
//     required this.id,
//     required this.name,
//     required this.amount,
//     required this.totalAmount,
//     required this.taxable,
//     required this.tax,
//   });
// }

// class FeeComponentsController extends GetxController {
//   final String templateId;

//   FeeComponentsController({required this.templateId});

//   // Properties
//   final List<FeeComponentModel> feeComponents = <FeeComponentModel>[];
//   bool isLoading = true;
//   String? templateType;
//   String? academicSession;
//   bool allowInstallments = false;
//   bool allowDiscount = false;

//   // Repository instance
//   final FeesRepo feesRepo = FeesRepo();

//   @override
//   void onInit() {
//     super.onInit();
//     fetchFeeComponents();
//   }

//   // Calculate total amount from all components
//   int calculateTotalAmount() {
//     int total = 0;
//     for (var component in feeComponents) {
//       total += component.totalAmount;
//     }
//     return total;
//   }

//   // Fetch fee components from API
//   void fetchFeeComponents() async {
//     try {
//       isLoading = true;
//       update();

//       await getFeeComponentsFromApi();

//       isLoading = false;
//       update();
//     } catch (e) {
//       isLoading = false;
//       Get.snackbar('Error', 'Failed to load fee components: ${e.toString()}');
//       update();
//     }
//   }

//   // Get fee components from API
//   Future getFeeComponentsFromApi() async {
//     try {
//       String? clientId =
//           GetStorage().read(LocalStorageKeyStrings.clientId.toString());
//       Map<String, dynamic> data = {
//         "client_id": clientId,
//         "template_id": templateId
//       };

//       final componentsResponse =
//           await feesRepo.getFeesDetailsComponnents(data: data);

//       if (componentsResponse?.success == true &&
//           componentsResponse?.feesTemplates != null &&
//           componentsResponse!.feesTemplates!.isNotEmpty) {
//         final template = componentsResponse.feesTemplates![0];

//         // Get template metadata
//         if (template.templateType != null) {
//           templateType = template.templateType!.templateType;
//         }

//         if (template.academicSession != null) {
//           academicSession = template.academicSession!.session;
//         }

//         allowInstallments = template.allowInstallments == 1;
//         allowDiscount = template.allowDiscount == 1;

//         // Get components
//         if (template.components != null) {
//           feeComponents.clear();

//           for (var component in template.components!) {
//             feeComponents.add(
//               FeeComponentModel(
//                 id: component.id ?? "",
//                 name: component.name ?? "Unknown",
//                 amount: component.amount ?? 0,
//                 totalAmount: component.totalAmount ?? 0,
//                 taxable: component.taxable == 1,
//                 tax: component.tax ?? 0,
//               ),
//             );
//           }
//         }
//       }
//     } catch (e) {
//       ToastServices.error(
//           "Error", "Failed to load fee components: ${e.toString()}");
//       throw e;
//     }
//   }
// }
