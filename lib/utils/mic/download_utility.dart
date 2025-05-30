import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_file_downloader/flutter_file_downloader.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart'; // Add this dependency

import '../constants/local_storage_key_strings.dart';
import '../networks/toast_services/toast_services.dart';

Future<bool> downloadFileWithFallback({
  required String url,
  required String filename,
  Map<String, dynamic>? queryParams,
  Map<String, String>? headers,
}) async {
  try {
    // Check permissions first (Android only)
    if (Platform.isAndroid && !await _requestStoragePermission()) {
      ToastServices.error('Permission Denied', 'Storage permission required');
      return false;
    }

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
        sendTimeout: const Duration(seconds: 60),
        headers: {
          'Authorization': 'Bearer $token',
          'accept': 'application/pdf,application/octet-stream',
          'accept-language': 'en-US,en;q=0.9',
          'user-agent': 'Mozilla/5.0 (Flutter; Download Client)',
          ...?headers,
        },
      );

    final Uri finalUrl = Uri.parse(url).replace(queryParameters: queryParams);

    // Get download directory
    final directory = await _getDownloadDirectory();
    if (directory == null) {
      throw Exception("Could not access download directory");
    }

    // Clean filename
    final safeFilename = _sanitizeFilename(filename);
    final savePath = '${directory.path}/$safeFilename';

    log('Download path: $savePath');

    // Try Dio download first
    try {
      await dio.download(
        finalUrl.toString(),
        savePath,
        onReceiveProgress: (received, total) {
          if (total > 0) {
            final progress = (received / total * 100).toInt();
            log('Download progress: $progress%');
          }
        },
      );

      // Verify file exists and has content
      final file = File(savePath);
      if (await file.exists() && await file.length() > 0) {
        // Handle platform-specific post-download actions
        await _handlePostDownload(savePath, safeFilename);
        return true;
      }
    } catch (dioError) {
      log('Dio download failed: $dioError');
      
      // Clean up partial file
      try {
        final file = File(savePath);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }

    // Fallback to FileDownloader
    ToastServices.warning('Retry', 'Using fallback download method...');
    return await _fallbackDownload(finalUrl.toString(), safeFilename, dio.options.headers);

  } catch (e) {
    log('Download error: $e');
    ToastServices.error('Download Failed', e.toString());
    return false;
  }
}

Future<bool> _requestStoragePermission() async {
  if (!Platform.isAndroid) return true;

  try {
    // For Android 13+ (API 33+), we don't need storage permissions for Downloads
    if (Platform.isAndroid) {
      // Check Android version
      const platform = MethodChannel('android_version');
      try {
        final int sdkInt = await platform.invokeMethod('getSDKInt');
        if (sdkInt >= 33) {
          // Android 13+, no storage permission needed for Downloads
          return true;
        }
      } catch (e) {
        log('Could not get Android version: $e');
      }
    }

    // For Android 12 and below
    PermissionStatus status = await Permission.storage.request();
    
    if (status.isGranted) {
      return true;
    }
    
    // If denied, try to request again
    if (status.isDenied) {
      status = await Permission.storage.request();
    }
    
    // For Android 11+, also try manage external storage if regular storage failed
    if (!status.isGranted) {
      try {
        final manageStatus = await Permission.manageExternalStorage.request();
        return manageStatus.isGranted;
      } catch (e) {
        log('Manage external storage permission error: $e');
      }
    }
    
    return status.isGranted;
  } catch (e) {
    log('Permission request error: $e');
    return false;
  }
}

Future<Directory?> _getDownloadDirectory() async {
  try {
    if (Platform.isAndroid) {
      // Primary Downloads folder
      final downloadsDir = Directory('/storage/emulated/0/Download');
      if (await downloadsDir.exists()) {
        return downloadsDir;
      }
      
      // Alternative Downloads path
      final altDownloadsDir = Directory('/sdcard/Download');
      if (await altDownloadsDir.exists()) {
        return altDownloadsDir;
      }
      
      // Try external storage downloads
      try {
        final externalDir = await getExternalStorageDirectory();
        if (externalDir != null) {
          final downloadPath = Directory('${externalDir.path}/Download');
          if (!await downloadPath.exists()) {
            await downloadPath.create(recursive: true);
          }
          return downloadPath;
        }
      } catch (e) {
        log('External storage error: $e');
      }
    } else if (Platform.isIOS) {
      // For iOS, use Application Support directory which is accessible via Files app
      try {
        final appSupportDir = await getApplicationSupportDirectory();
        final downloadPath = Directory('${appSupportDir.path}/Downloads');
        if (!await downloadPath.exists()) {
          await downloadPath.create(recursive: true);
        }
        return downloadPath;
      } catch (e) {
        log('iOS Application Support directory error: $e');
      }
    }
    
    // Fallback to app documents directory
    return await getApplicationDocumentsDirectory();
  } catch (e) {
    log('Error getting download directory: $e');
    return await getApplicationDocumentsDirectory();
  }
}

String _sanitizeFilename(String filename) {
  // Remove invalid characters and ensure it has proper extension
  String sanitized = filename.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
  
  // Ensure PDF extension if not present
  if (!sanitized.toLowerCase().endsWith('.pdf')) {
    sanitized += '.pdf';
  }
  
  return sanitized;
}

// Handle platform-specific post-download actions
Future<void> _handlePostDownload(String filePath, String filename) async {
  if (Platform.isAndroid) {
    // Add file to media scanner so it shows up in Downloads
    await _notifyMediaScanner(filePath);
    ToastServices.success('Download Complete', 'File saved to Downloads folder');
  } else if (Platform.isIOS) {
    // For iOS, offer to share the file or save to Files app
    await _handleIOSDownload(filePath, filename);
  }
}

// Add file to Android Media Scanner so it appears in Downloads
Future<void> _notifyMediaScanner(String filePath) async {
  if (!Platform.isAndroid) return;
  
  try {
    const platform = MethodChannel('media_scanner');
    await platform.invokeMethod('scanFile', {'path': filePath});
  } catch (e) {
    log('Media scanner notification failed: $e');
    // Not critical, file still exists
  }
}

// Handle iOS-specific download completion
Future<void> _handleIOSDownload(String filePath, String filename) async {
  try {
    // Show success message
    ToastServices.success('Download Complete', 'Tap to save to Files or share');
    
    // Auto-share the file so user can save it to Files app
    final file = File(filePath);
    if (await file.exists()) {
      // Use share_plus to allow user to save to Files app
      await Share.shareXFiles(
        [XFile(filePath)],
        text: 'Downloaded: $filename',
        subject: filename,
      );
    }
  } catch (e) {
    log('iOS download handling error: $e');
    // Still show success as file was downloaded
    ToastServices.success('Download Complete', 'File downloaded successfully');
  }
}

Future<bool> _fallbackDownload(String url, String filename, Map<String, dynamic> headers) async {
  try {
    bool success = false;
    bool completed = false;
    String? downloadPath;

    await FileDownloader.downloadFile(
      url: url,
      name: filename,
      headers: headers.map((k, v) => MapEntry(k, v.toString())),
      onProgress: (name, progress) {
        if (progress > 0) {
          log('Fallback progress: ${(progress * 100).toInt()}%');
        }
      },
      onDownloadCompleted: (path) async {
        log('Fallback download completed: $path');
        downloadPath = path;
        
        // Handle platform-specific post-download actions
        if (path != null) {
          await _handlePostDownload(path, filename);
        }
        
        success = true;
        completed = true;
      },
      onDownloadError: (error) {
        log('Fallback download error: $error');
        ToastServices.error('Download Failed', error ?? 'Unknown error');
        success = false;
        completed = true;
      },
    );

    // Wait for completion with timeout
    int waitTime = 0;
    while (!completed && waitTime < 30000) {
      await Future.delayed(const Duration(milliseconds: 100));
      waitTime += 100;
    }

    return success;
  } catch (e) {
    log('Fallback download exception: $e');
    return false;
  }
}