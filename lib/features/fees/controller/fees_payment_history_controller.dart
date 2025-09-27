import 'dart:ui';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/mic/download_utility.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/logger_service.dart';
import '../model/fees_payment_history_model.dart';
import '../repo/fees_repo.dart';

class FeesPaymentHistoryController extends GetxController {
  static const String paymentHistoryId = 'payment_history_id';

  // Properties
  final List<Payment> payments = <Payment>[];
  bool isLoading = true;
  int totalRecords = 0;
  final IFeesRepo feesRepo = FeesRepo(); 
  FeesPaymentHistoryResponse? _paymentHistoryResponse;

  // Filter properties
  RxString selectedStatusFilter = "All".obs;
  RxString selectedPaymentModeFilter = "All".obs;

  // Track which payment ID is currently downloading
  RxString downloadingPaymentId = "".obs;

  // @override
  // void onInit() {
  //   super.onInit();
  //   // fetchPaymentHistory();
  // }

  // Fetch payment history from API
  void fetchPaymentHistory(String type) async {
    try {
      isLoading = true;
      update([paymentHistoryId]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      // String? userId =
      //     GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());
          
      Map<String, dynamic> data = {"type": type};

      _paymentHistoryResponse =
          await feesRepo.getFeesPaymentHistory( data: data,clientId: clientId.toString());

      // Process payment history data
      if (_paymentHistoryResponse != null &&
          _paymentHistoryResponse!.success == true &&
          _paymentHistoryResponse!.payments != null) {
        payments.clear();
        payments.addAll(_paymentHistoryResponse!.payments!);

        if (_paymentHistoryResponse!.pagination != null) {
          totalRecords = _paymentHistoryResponse!.pagination!.totalRecords ?? 0;
        }
      } else {
        // ToastServices.error("Error", "Failed to load payment history");
      }

      isLoading = false;
      update([paymentHistoryId]);
    } catch (e) {
      isLoading = false;
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
      update([paymentHistoryId]);
    }
  }

  // Apply filters
  void applyFilters(String status, String paymentMode) {
    selectedStatusFilter.value = status;
    selectedPaymentModeFilter.value = paymentMode;
    // fetchPaymentHistory();
  }

  // Clear filters
  void clearFilters() {
    selectedStatusFilter.value = "All";
    selectedPaymentModeFilter.value = "All";
    // fetchPaymentHistory(); 
  }

  // Helper method to format currency
  String formatCurrency(String? amount) {
    if (amount == null) return "₹0";
    return "₹$amount";
  }

  // Helper method to format date with IST conversion
  String formatDate(DateTime? date) {
    if (date == null) return "-";
    
    // Convert UTC to IST (UTC + 5:30)
    final istDate = date.toUtc().add(const Duration(hours: 5, minutes: 30));
    
    return "${istDate.day} ${_getMonthName(istDate.month)} ${istDate.year}";
  }

  // Helper method to format date string from backend with IST conversion
  String formatDateString(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "-";
    
    try {
      // Parse the date string (assuming it's in UTC from backend)
      final utcDate = DateTime.parse(dateStr);
      
      // Convert to IST (UTC + 5:30)
      final istDate = utcDate.toUtc().add(const Duration(hours: 5, minutes: 30));
      
      return "${istDate.day} ${_getMonthName(istDate.month)} ${istDate.year}";
    } catch (e) {
      LoggerService.log('Error formatting date string in fees payment history: $e');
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

  // Helper method to get status color
  Color getStatusColor(String? status) {
    if (status == null) return AppColors.greyTextColor;

    switch (status.toLowerCase()) {
      case "paid":
        return AppColors.parentBgColor;
      case "pending":
        return AppColors.orangeColor;
      case "overdue":
        return AppColors.redColor;
      default:
        return AppColors.greyTextColor;
    }
  }

  // Helper method to get capitalized payment mode
  String getPaymentModeFormatted(String? mode) {
    if (mode == null) return "-";

    // Convert snake_case to Title Case
    final words = mode.split('_');
    final capitalizedWords = words.map((word) =>
        word.isEmpty ? '' : '${word[0].toUpperCase()}${word.substring(1)}');
    return capitalizedWords.join(' ');
  }

  // Check if a specific payment is downloading
  bool isPaymentDownloading(String paymentId) {
    return downloadingPaymentId.value == paymentId;
  }

  Future<bool> downloadReceipt({
    required String paymentId,
    required String clientId,
    required String admissionId,
  }) async {
    // Check for empty fields
    if (paymentId.isEmpty || clientId.isEmpty || admissionId.isEmpty) {
      ToastServices.error(
        'Download Failed',
        'Missing required information. Please check payment, client, and admission details.',
      );
      return false;
    }
    final formatter = DateFormat('dd-MM-yyyy_HHmmss');
    final formattedDate = formatter.format(DateTime.now());
    final filename = 'payment_receipt_$formattedDate.pdf';
    final url =
        'https://${EndPoint.appBaseUrl}/auth/api/pdf-templates/generate';

    final queryParams = {
      'template_type': 'hostel',
      'client_id': clientId,
      'admission_id': admissionId,
      'payment_id': paymentId,
      'type':"hostel"
    };

    // ToastServices.success('Download Started', 'Downloading receipt...');
    return await DownloadUtility.downloadFile(
      url: url,
      filename: filename,
      queryParams: queryParams,
    );
  }

 Future<bool> acadamicfeesdownloadReceipt({
    required String paymentId,
    required String clientId,
    required String admissionId,
  }) async {
    // Check for empty fields
    if (paymentId.isEmpty || clientId.isEmpty || admissionId.isEmpty) {
      ToastServices.error(
        'Download Failed',
        'Missing required information. Please check payment, client, and admission details.',
      );
      return false;
    }
    final formatter = DateFormat('dd-MM-yyyy_HHmmss');
    final formattedDate = formatter.format(DateTime.now());
    final filename = 'payment_receipt_$formattedDate.pdf';
    final url =
        'https://${EndPoint.appBaseUrl}/auth/api/pdf-templates/generate';

    final queryParams = {
      'template_type': 'receipt',
      'client_id': clientId,
      'admission_id': admissionId,
      'payment_id': paymentId,
      'type':"admission"
    };

    // ToastServices.success('Download Started', 'Downloading receipt...');
    return await DownloadUtility.downloadFile(
      url: url,
      filename: filename,
      queryParams: queryParams,
    );
  }

}
