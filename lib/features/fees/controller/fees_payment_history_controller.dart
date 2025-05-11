// fees_payment_history_controller.dart
import 'dart:developer';
import 'dart:io';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_file_downloader/flutter_file_downloader.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/fees_payment_history_model.dart';
import '../repo/fees_repo.dart';

class FeesPaymentHistoryController extends GetxController {
  static const String paymentHistoryId = 'payment_history_id';

  // Properties
  final List<PaymentHistory> payments = <PaymentHistory>[];
  bool isLoading = true;
  int totalRecords = 0;
  final FeesRepo feesRepo = FeesRepo();
  FeesPaymentHistoryResponse? _paymentHistoryResponse;

  // Filter properties
  RxString selectedStatusFilter = "All".obs;
  RxString selectedPaymentModeFilter = "All".obs;

  // Track which payment ID is currently downloading
  RxString downloadingPaymentId = "".obs;

  @override
  void onInit() {
    super.onInit();
    fetchPaymentHistory();
  }

  // Fetch payment history from API
  void fetchPaymentHistory() async {
    try {
      isLoading = true;
      update([paymentHistoryId]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      String? userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());

      Map<String, dynamic> data = {"client_id": clientId,"user_id":userId};

      // Apply filters if selected
      if (selectedStatusFilter.value != "All") {
        data["status"] = selectedStatusFilter.value.toLowerCase();
      }

      if (selectedPaymentModeFilter.value != "All") {
        data["mode_of_payment"] = selectedPaymentModeFilter.value.toLowerCase();
      }

      _paymentHistoryResponse =
          await feesRepo.getFeesPaymentHistory(data: data);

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
        ToastServices.error("Error", "Failed to load payment history");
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
    fetchPaymentHistory();
  }

  // Clear filters
  void clearFilters() {
    selectedStatusFilter.value = "All";
    selectedPaymentModeFilter.value = "All";
    fetchPaymentHistory();
  }

  // Helper method to format currency
  String formatCurrency(String? amount) {
    if (amount == null) return "₹0";
    return "₹$amount";
  }

  // Helper method to format date
  String formatDate(DateTime? date) {
    if (date == null) return "-";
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
    try {
      final String? token =
          GetStorage().read(LocalStorageKeyStrings.accessToken.toString());
      if (paymentId.isEmpty) {
        ToastServices.error('Error', 'Payment ID is required');
        return false;
      }

      if (clientId.isEmpty) {
        ToastServices.error('Error', 'Client ID is required');
        return false;
      }

      if (admissionId.isEmpty) {
        ToastServices.error('Error', 'Admission ID is required');
        return false;
      }

      // Set the downloading payment ID to show the loader
      downloadingPaymentId.value = paymentId;
      update([paymentHistoryId]);

      // Show initial download toast
      ToastServices.success(
        'Download Started',
        'Preparing to download your receipt...',
      );

      final queryParams = {
        'template_type': 'receipt',
        'client_id': clientId,
        'admission_id': admissionId,
        'payment_id': paymentId,
      };

      final String downloadUrl =
          'https://${EndPoint.appBaseUrl}/auth/api/pdf-templates/generate';

      log("Starting receipt download from: $downloadUrl with params: $queryParams");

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

        final savePath = '${directory.path}/payment_receipt_$formattedDate.pdf';

        // Add query parameters to the URL
        final url = Uri.parse(downloadUrl)
            .replace(queryParameters: queryParams)
            .toString();

        // Show toast that download is starting
        ToastServices.success(
          'Download Progress',
          'Download starting...',
        );

        int lastProgress = 0;
        await dio.download(
          url,
          savePath,
          onReceiveProgress: (received, total) {
            final progress = (received / total * 100).toInt();

            // Only show toast when progress increases by 25%
            if (progress >= lastProgress + 25 || progress == 100) {
              lastProgress = progress;
              // ToastServices.success(
              //   'Download Progress',
              //   'Downloaded $progress%',
              // );
            }

            log('Download progress: ${progress.toString()}%');
          },
        );

        // Reset the downloading payment ID
        downloadingPaymentId.value = "";
        update([paymentHistoryId]);

        // Show success toast with file path
        ToastServices.success(
          'Download Complete',
          'Receipt saved to Downloads folder',
        );

        log('Receipt downloaded to: $savePath');
        return true;
      } catch (e) {
        log('Direct download error: $e');

        // Show toast that we're trying alternative download method
        ToastServices.warning(
          'Download Retry',
          'Trying alternative download method...',
        );

        // Fallback to FileDownloader if direct download fails
        final url = Uri.parse(downloadUrl)
            .replace(queryParameters: queryParams)
            .toString();

        int lastProgress = 0;
        final result = await FileDownloader.downloadFile(
          url: url,
          name: "payment_receipt_$formattedDate.pdf",
          headers: {
            'Authorization': 'Bearer $token',
            'accept': 'application/pdf,application/octet-stream',
            'accept-language': 'en-US,en;q=0.9',
            'user-agent': 'Mozilla/5.0 (Flutter; Download Client)'
          },
          onProgress: (String? fileName, double progress) {
            final progressInt = (progress * 100).toInt();

            // Only show toast when progress increases by 25%
            if (progressInt >= lastProgress + 25 || progressInt == 100) {
              lastProgress = progressInt;
              // ToastServices.warning(
              //   'Download Progress',
              //   'Downloaded $progressInt%',
              // );
            }

            log('Download progress: $progress%');
          },
          onDownloadCompleted: (String? path) {
            // Reset the downloading payment ID
            downloadingPaymentId.value = "";
            update([paymentHistoryId]);

            // Show success toast with file path
            ToastServices.success(
              'Download Complete',
              'Receipt saved to Downloads folder : $path',
            );

            log('Receipt downloaded to: $path');
          },
          onDownloadError: (String? error) {
            // Reset the downloading payment ID
            downloadingPaymentId.value = "";
            update([paymentHistoryId]);

            // Show error toast
            ToastServices.error(
              'Download Failed',
              'Error: ${error ?? "Unknown error"}',
            );

            log('Download error: $error');
          },
        );

        return result != null;
      }
    } catch (e) {
      // Reset the downloading payment ID
      downloadingPaymentId.value = "";
      update([paymentHistoryId]);

      // Show error toast
      ToastServices.error(
        'Download Failed',
        'Error: ${e.toString()}',
      );
      log('Error in downloadReceipt: $e');
      return false;
    }
  }
}
