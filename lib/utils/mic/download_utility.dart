import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_file_downloader/flutter_file_downloader.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path_provider/path_provider.dart';

import '../constants/local_storage_key_strings.dart';
import '../networks/toast_services/toast_services.dart';

Future<bool> downloadFileWithFallback({
  required String url,
  required String filename,
  Map<String, dynamic>? queryParams,
  Map<String, String>? headers,
}) async {
  try {
    final String? token =
        GetStorage().read(LocalStorageKeyStrings.accessToken.toString());

    if (token == null) {
      ToastServices.error('Error', 'Authentication token not found');
      return false;
    }

    final dio = Dio()
      ..options = BaseOptions(
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        headers: {
          'Authorization': 'Bearer $token',
          'accept': 'application/pdf,application/octet-stream',
          'accept-language': 'en-US,en;q=0.9',
          'user-agent': 'Mozilla/5.0 (Flutter; Download Client)',
          ...?headers,
        },
      );

    final Uri finalUrl = Uri.parse(url).replace(queryParameters: queryParams);

    Directory? directory;
    if (Platform.isAndroid) {
      directory = Directory('/storage/emulated/0/Download');
      if (!await directory.exists()) {
        directory = await getExternalStorageDirectory();
      }
    } else {
      directory = await getApplicationDocumentsDirectory();
    }

    if (directory == null) {
      throw Exception("Could not access download directory");
    }

    final savePath = '${directory.path}/$filename';

    // --- Try Primary Download (Dio)
    try {
      await dio.download(
        finalUrl.toString(),
        savePath,
        onReceiveProgress: (received, total) {
          if (total > 0) {
            final progress = (received / total * 100).toInt();
            if (progress == 100) {
              ToastServices.success(
                  'Download Complete', 'File saved to Downloads');
            }
          }
        },
      );
      return true;
    } catch (e) {
      log('Dio download failed: ${e.toString()}');
      ToastServices.warning('Download Retry', 'Trying fallback method...');
    }

    // --- Fallback with FileDownloader
    bool fallbackSuccess = false;
    int invalidProgressCount = 0;
    const int maxInvalidProgressAttempts = 5;

    await FileDownloader.downloadFile(
      url: finalUrl.toString(),
      name: filename,
      headers: dio.options.headers
          .map((key, value) => MapEntry(key, value.toString())),
      onProgress: (String? fileName, double progress) {
        if (progress > 0 && progress.isFinite && !progress.isNaN) {
          final p = (progress * 100).toInt();
          log('Progress: $p%');
          invalidProgressCount = 0;
        } else {
          invalidProgressCount++;
          if (invalidProgressCount > maxInvalidProgressAttempts) return;

          log('⚠️ Invalid progress $invalidProgressCount');
        }
      },
      onDownloadCompleted: (String? path) {
        ToastServices.success('Download Complete', 'File saved at $path');
        fallbackSuccess = true;
      },
      onDownloadError: (String? error) {
        ToastServices.error('Download Failed', 'Error: $error');
        fallbackSuccess = false;
      },  
    );
    return fallbackSuccess;
  } catch (e) {
    ToastServices.error('Download Failed', 'Error: ${e.toString()}');
    return false;
  }
}
