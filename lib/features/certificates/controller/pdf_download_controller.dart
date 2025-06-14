import 'package:flutter_file_downloader/flutter_file_downloader.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart'; // Import for DateFormat
import 'package:permission_handler/permission_handler.dart';

import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';

class PdfDownLoadDocument extends GetxController {

  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  void downloadPDF(BuildContext context, String pdfUrl) async {
    if (kIsWeb) {
      // Handle web download if needed
    } else {
      await _downloadPDFMobile(context, pdfUrl);
    }
  }

  Future<void> _downloadPDFMobile(BuildContext context, String pdfUrl) async {
    _isLoading(true);
    if (await _requestStoragePermission()) {
      try {
        final now = DateTime.now();
        final formatter = DateFormat('dd-MM-yyyy_HHmmss');
        final formattedDate = formatter.format(now);

        FileDownloader.downloadFile(
          url: pdfUrl,
          name: "salaryslip_$formattedDate.pdf",
          onProgress: (String? fileName, double progress) {
            LoggerService.log('FILE $fileName HAS PROGRESS $progress');
          },
          onDownloadCompleted: (String? path) {
            ToastServices.success("ownload Successful! ", " $path");
            // Get.find<UtilsController>().showSnackBar(
            //   content: "Download Successful! $path",
            //   context: context,
            //   snackType: SnackType.success,
            // );
            _isLoading(false);
            LoggerService.log('Download completed: $path');
          },
          onDownloadError: (String? error) {
            _isLoading(false);
            ToastServices.success("Download Failed", "Download Failed! $error");
            // Get.find<UtilsController>().showSnackBar(
            //   content: "Download Failed! $error",
            //   context: context,
            //   snackType: SnackType.error,
            // );
            LoggerService.log('Download failed: $error');
          },
        );
      } catch (e) {
        _isLoading(false);
                    ToastServices.success("Download Failed", "Download Failed! $e");

        // Get.find<UtilsController>().showSnackBar(
        //   content: "Download Failed! $e",
        //   context: context,
        //   snackType: SnackType.error,
        // );
        LoggerService.log('Download failed: $e');
      }
    } else {
      _isLoading(false);
      LoggerService.log('Permission denied');
    }
  }

  Future<bool> _requestStoragePermission() async {
    if (await Permission.storage.request().isGranted) {
      return true;
    } else if (await Permission.manageExternalStorage.request().isGranted) {
      return true;
    }
    return false;
  }
}
