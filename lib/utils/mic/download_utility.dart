// import 'dart:developer';
// import 'dart:io';

// import 'package:dio/dio.dart';
// import 'package:flutter_file_downloader/flutter_file_downloader.dart';
// import 'package:get_storage/get_storage.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:flutter/services.dart';
// import 'package:share_plus/share_plus.dart'; // Add this dependency

// import '../constants/local_storage_key_strings.dart';
// import '../networks/toast_services/toast_services.dart';

// Future<bool> downloadFileWithFallback({
//   required String url,
//   required String filename,
//   Map<String, dynamic>? queryParams,
//   Map<String, String>? headers,
// }) async {
//   try {
//     // Check permissions first (Android only)
//     if (Platform.isAndroid && !await _requestStoragePermission()) {
//       ToastServices.error('Permission Denied', 'Storage permission required');
//       return false;
//     }

//     final String? token =
//         GetStorage().read(LocalStorageKeyStrings.accessToken.toString());

//     if (token == null) {
//       ToastServices.error('Error', 'Authentication token not found');
//       return false;
//     }

//     final dio = Dio()
//       ..options = BaseOptions(
//         connectTimeout: const Duration(seconds: 60),
//         receiveTimeout: const Duration(seconds: 60),
//         sendTimeout: const Duration(seconds: 60),
//         headers: {
//           'Authorization': 'Bearer $token',
//           'accept': 'application/pdf,application/octet-stream',
//           'accept-language': 'en-US,en;q=0.9',
//           'user-agent': 'Mozilla/5.0 (Flutter; Download Client)',
//           ...?headers,
//         },
//       );

//     final Uri finalUrl = Uri.parse(url).replace(queryParameters: queryParams);

//     // Get download directory
//     final directory = await _getDownloadDirectory();
//     if (directory == null) {
//       throw Exception("Could not access download directory");
//     }

//     // Clean filename
//     final safeFilename = _sanitizeFilename(filename);
//     final savePath = '${directory.path}/$safeFilename';

//     log('Download path: $savePath');

//     // Try Dio download first
//     try {
//       await dio.download(
//         finalUrl.toString(),
//         savePath,
//         onReceiveProgress: (received, total) {
//           if (total > 0) {
//             final progress = (received / total * 100).toInt();
//             log('Download progress: $progress%');
//           }
//         },
//       );

//       // Verify file exists and has content
//       final file = File(savePath);
//       if (await file.exists() && await file.length() > 0) {
//         // Handle platform-specific post-download actions
//         await _handlePostDownload(savePath, safeFilename);
//         return true;
//       }
//     } catch (dioError) {
//       log('Dio download failed: $dioError');
      
//       // Clean up partial file
//       try {
//         final file = File(savePath);
//         if (await file.exists()) {
//           await file.delete();
//         }
//       } catch (_) {}
//     }

//     // Fallback to FileDownloader
//     ToastServices.warning('Retry', 'Using fallback download method...');
//     return await _fallbackDownload(finalUrl.toString(), safeFilename, dio.options.headers);

//   } catch (e) {
//     log('Download error: $e');
//     ToastServices.error('Download Failed', e.toString());
//     return false;
//   }
// }

// Future<bool> _requestStoragePermission() async {
//   if (!Platform.isAndroid) return true;

//   try {
//     // For Android 13+ (API 33+), we don't need storage permissions for Downloads
//     if (Platform.isAndroid) {
//       // Check Android version
//       const platform = MethodChannel('android_version');
//       try {
//         final int sdkInt = await platform.invokeMethod('getSDKInt');
//         if (sdkInt >= 33) {
//           // Android 13+, no storage permission needed for Downloads
//           return true;
//         }
//       } catch (e) {
//         log('Could not get Android version: $e');
//       }
//     }

//     // For Android 12 and below
//     PermissionStatus status = await Permission.storage.request();
    
//     if (status.isGranted) {
//       return true;
//     }
    
//     // If denied, try to request again
//     if (status.isDenied) {
//       status = await Permission.storage.request();
//     }
    
//     // For Android 11+, also try manage external storage if regular storage failed
//     if (!status.isGranted) {
//       try {
//         final manageStatus = await Permission.manageExternalStorage.request();
//         return manageStatus.isGranted;
//       } catch (e) {
//         log('Manage external storage permission error: $e');
//       }
//     }
    
//     return status.isGranted;
//   } catch (e) {
//     log('Permission request error: $e');
//     return false;
//   }
// }

// Future<Directory?> _getDownloadDirectory() async {
//   try {
//     if (Platform.isAndroid) {
//       // Primary Downloads folder
//       final downloadsDir = Directory('/storage/emulated/0/Download');
//       if (await downloadsDir.exists()) {
//         return downloadsDir;
//       }
      
//       // Alternative Downloads path
//       final altDownloadsDir = Directory('/sdcard/Download');
//       if (await altDownloadsDir.exists()) {
//         return altDownloadsDir;
//       }
      
//       // Try external storage downloads
//       try {
//         final externalDir = await getExternalStorageDirectory();
//         if (externalDir != null) {
//           final downloadPath = Directory('${externalDir.path}/Download');
//           if (!await downloadPath.exists()) {
//             await downloadPath.create(recursive: true);
//           }
//           return downloadPath;
//         }
//       } catch (e) {
//         log('External storage error: $e');
//       }
//     } else if (Platform.isIOS) {
//       // For iOS, use Application Support directory which is accessible via Files app
//       try {
//         final appSupportDir = await getApplicationSupportDirectory();
//         final downloadPath = Directory('${appSupportDir.path}/Downloads');
//         if (!await downloadPath.exists()) {
//           await downloadPath.create(recursive: true);
//         }
//         return downloadPath;
//       } catch (e) {
//         log('iOS Application Support directory error: $e');
//       }
//     }
    
//     // Fallback to app documents directory
//     return await getApplicationDocumentsDirectory();
//   } catch (e) {
//     log('Error getting download directory: $e');
//     return await getApplicationDocumentsDirectory();
//   }
// }

// String _sanitizeFilename(String filename) {
//   // Remove invalid characters and ensure it has proper extension
//   String sanitized = filename.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
  
//   // Ensure PDF extension if not present
//   if (!sanitized.toLowerCase().endsWith('.pdf')) {
//     sanitized += '.pdf';
//   }
  
//   return sanitized;
// }

// // Handle platform-specific post-download actions
// Future<void> _handlePostDownload(String filePath, String filename) async {
//   if (Platform.isAndroid) {
//     // Add file to media scanner so it shows up in Downloads
//     await _notifyMediaScanner(filePath);
//     ToastServices.success('Download Complete', 'File saved to Downloads folder');
//   } else if (Platform.isIOS) {
//     // For iOS, offer to share the file or save to Files app
//     await _handleIOSDownload(filePath, filename);
//   }
// }

// // Add file to Android Media Scanner so it appears in Downloads
// Future<void> _notifyMediaScanner(String filePath) async {
//   if (!Platform.isAndroid) return;
  
//   try {
//     const platform = MethodChannel('media_scanner');
//     await platform.invokeMethod('scanFile', {'path': filePath});
//   } catch (e) {
//     log('Media scanner notification failed: $e');
//     // Not critical, file still exists
//   }
// }

// // Handle iOS-specific download completion
// Future<void> _handleIOSDownload(String filePath, String filename) async {
//   try {
//     // Show success message
//     ToastServices.success('Download Complete', 'Tap to save to Files or share');
    
//     // Auto-share the file so user can save it to Files app
//     final file = File(filePath);
//     if (await file.exists()) {
//       // Use share_plus to allow user to save to Files app
//       await Share.shareXFiles(
//         [XFile(filePath)],
//         text: 'Downloaded: $filename',
//         subject: filename,
//       );
//     }
//   } catch (e) {
//     log('iOS download handling error: $e');
//     // Still show success as file was downloaded
//     ToastServices.success('Download Complete', 'File downloaded successfully');
//   }
// }

// Future<bool> _fallbackDownload(String url, String filename, Map<String, dynamic> headers) async {
//   try {
//     bool success = false;
//     bool completed = false;
//     String? downloadPath;

//     await FileDownloader.downloadFile(
//       url: url,
//       name: filename,
//       headers: headers.map((k, v) => MapEntry(k, v.toString())),
//       onProgress: (name, progress) {
//         if (progress > 0) {
//           log('Fallback progress: ${(progress * 100).toInt()}%');
//         }
//       },
//       onDownloadCompleted: (path) async {
//         log('Fallback download completed: $path');
//         downloadPath = path;
        
//         // Handle platform-specific post-download actions
//         if (path != null) {
//           await _handlePostDownload(path, filename);
//         }
        
//         success = true;
//         completed = true;
//       },
//       onDownloadError: (error) {
//         log('Fallback download error: $error');
//         ToastServices.error('Download Failed', error ?? 'Unknown error');
//         success = false;
//         completed = true;
//       },
//     );

//     // Wait for completion with timeout
//     int waitTime = 0;
//     while (!completed && waitTime < 30000) {
//       await Future.delayed(const Duration(milliseconds: 100));
//       waitTime += 100;
//     }

//     return success;
//   } catch (e) {
//     log('Fallback download exception: $e');
//     return false;
//   }
// }


// // this is code for download the files and others things
//   // Future<void> downloadResumeFile(String s3Url, String fileName) async {
//   //   bool status = await getStoragePermission();
//   //   if (!status) {
//   //     return;
//   //   }
//   //   Directory? externalPath = Platform.isIOS
//   //       ? await getApplicationDocumentsDirectory() //FOR IOS
//   //       : await getExternalStorageDirectory(); //
//   //   String rootPath = '';
//   //   if (Platform.isIOS) {
//   //     await downloadFileWithDio(s3Url, fileName, externalPath!.path, context)
//   //         .then((_) {
//   //       SnackBarManager.showToastWithStatus(
//   //           status: true, message: "Resume downloaded successfully.");
//   //     });
//   //   } else {
//   //     List<String> externalPathList = externalPath!.path.split('/');
//   //     int posOfIOSDir = externalPathList.indexOf('Android');
//   //     rootPath = externalPathList.sublist(0, posOfIOSDir).join('/');
//   //     rootPath += "/";
//   //     final dir = Directory("${rootPath}Download/hireHQ Candidate");
//   //     if ((await dir.exists())) {
//   //       await downloadFileWithDio(s3Url, fileName, dir.path, context).then((_) {
//   //         if (AppConstants.navigatorKey.currentContext?.mounted ?? false) {
//   //           SnackBarManager.showToastWithStatus(
//   //               status: true, message: "Resume downloaded successfully.");
//   //         }
//   //       });
//   //     } else {
//   //       dir.create();
//   //       await downloadFileWithDio(s3Url, fileName, dir.path, context).then((_) {
//   //         SnackBarManager.showToastWithStatus(
//   //             status: true, message: "Resume downloaded successfully.");
//   //       });
//   //     }
//   //   }
//   //   isUpdating = false;
//   //   update();
//   //   ProfileController.to().update();
//   // }

//   // Future<bool> getStoragePermission() async {
//   //   try {
//   //     bool permissionGranted = false;
//   //     DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
//   //     AndroidDeviceInfo? androidInfo =
//   //         Platform.isAndroid ? await deviceInfo.androidInfo : null;
//   //     if (androidInfo != null && androidInfo.version.sdkInt >= 33) {
//   //       permissionGranted =
//   //           await Permission.manageExternalStorage.request().isGranted;
//   //     } else {
//   //       var permission = await Permission.storage.request();
//   //       permissionGranted = permission.isGranted;

//   //       if (permission.isGranted) {
//   //         permissionGranted = true;
//   //       } else if (permission.isPermanentlyDenied) {
//   //         LoggerService.log(
//   //             "Line579: You have permanently denied storage permission to this app. Do you want to enable storage access from mobile settings");
//   //       } else if (permission.isDenied) {
//   //         permissionGranted = false;
//   //       }
//   //     }

//   //     return permissionGranted;
//   //   } on Exception {
//   //     rethrow;
//   //   }
//   // }

//   // Future<void> downloadFileWithDio(
//   //     String url, String fileName, String dir, context) async {
//   //   String savePath = "$dir/$fileName";
//   //   String myUrl = '';
//   //   if (url.startsWith("https://")) {
//   //     myUrl = url;
//   //   } else {
//   //     myUrl = "https://$url";
//   //   }
//   //   try {
//   //     LoggerService.log("Line600: $savePath");
//   //     await Dio().download(myUrl, savePath,
//   //         onReceiveProgress: (received, total) async {
//   //       LoggerService.log("Line602: $received");
//   //       LoggerService.log("Line603: $total");
//   //       if (total != -1) {}
//   //     }).catchError((onError) async {
//   //       await downloadFileWithDio(
//   //           url,
//   //           "${fileName.split(".").first}(${math.Random().nextInt(10)}).${fileName.split(".").last}",
//   //           dir,
//   //           context);
//   //     });
//   //   } on DioError catch (e) {
//   //   } catch (error) {}
//   // }


// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';

import '../constants/local_storage_key_strings.dart';
import '../logger_service.dart';
import '../networks/toast_services/toast_services.dart';

class DownloadUtility {
  static final Dio _dio = Dio();
  static CancelToken? _cancelToken;
  static int _lastReportedProgress = -1; 

  /// Main download function with progress toast
  static Future<bool> downloadFile({
    required String url,
    required String filename,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
  }) async {
    _cancelToken = CancelToken();
    _lastReportedProgress = -1;
    
    try {
      LoggerService.log("=== DOWNLOAD START ===");
      LoggerService.log("URL: $url");
      LoggerService.log("Filename: $filename");
      LoggerService.log("Query Params: $queryParams");
      LoggerService.log("Headers: $headers");

      // Check permissions
      if (!await _requestPermissions()) {
        ToastServices.error('Permission Denied', 'Storage permission required');
        return false;
      }

      // Get auth token
      final token = GetStorage().read(LocalStorageKeyStrings.accessToken.toString());
      if (token == null || token.isEmpty) {
        LoggerService.log("ERROR: No auth token found");
        ToastServices.error('Error', 'Authentication token not found');
        return false;
      }

      LoggerService.log("Auth token found: ${token.substring(0, 10)}...");

      // Configure Dio
      _configureDio(token, headers);

      // Prepare download
      final finalUrl = Uri.parse(url).replace(queryParameters: queryParams);
      LoggerService.log("Final URL: $finalUrl");

      final directory = await _getDownloadDirectory();
      final safeFilename = _sanitizeFilename(filename);
      final savePath = '${directory.path}/$safeFilename';

      LoggerService.log('Download directory: ${directory.path}');
      LoggerService.log('Safe filename: $safeFilename');
      LoggerService.log('Full save path: $savePath');

      // Check if directory exists and is writable
      if (!await directory.exists()) {
        LoggerService.log("Creating download directory...");
        await directory.create(recursive: true);
      }

      // Show initial progress toast
      ToastServices.showProgressWithPercentage('Downloading $safeFilename', 0);

      // Start download
      LoggerService.log("Starting Dio download...");
      final response = await _dio.download(
        finalUrl.toString(),
        savePath,
        cancelToken: _cancelToken,
        options: Options(
          responseType: ResponseType.bytes,
          followRedirects: true,
          validateStatus: (status) => status! < 500,
        ),
        onReceiveProgress: (received, total) {
          LoggerService.log("Download progress: $received/$total bytes");
          
          if (total > 0) {
            final progress = (received / total * 100).toInt();
            
            // Only update if progress has changed by at least 1%
            if (progress != _lastReportedProgress && progress >= 0 && progress <= 100) {
              _lastReportedProgress = progress;
              
              // Update progress toast with percentage
              ToastServices.updateProgressWithPercentage(
                'Downloading $safeFilename', 
                progress
              );
              
              LoggerService.log('Download progress: $progress%');
              
              // Auto-dismiss progress toast when download reaches 100%
              if (progress >= 100) {
                Future.delayed(const Duration(milliseconds: 500), () {
                  ToastServices.dismissProgress();
                });
              }
            }
          } else {
            // Handle unknown total size
            ToastServices.updateProgressWithPercentage('Downloading $safeFilename', -1);
          }
        },
      );

      LoggerService.log("Download completed. Response status: ${response.statusCode}");

      // Check response status
      if (response.statusCode != 200) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Server returned status ${response.statusCode}',
        );
      }

      // Verify download
      final file = File(savePath);
      final exists = await file.exists();
      final length = exists ? await file.length() : 0;
      
      LoggerService.log("File exists: $exists");
      LoggerService.log("File length: $length bytes");

      if (exists && length > 0) {
        // Ensure progress toast is dismissed
        ToastServices.dismissProgress();
        
        // Show success message after a brief delay
        Future.delayed(const Duration(milliseconds: 100), () {
          _handlePostDownload(savePath, safeFilename);
        });
        
        LoggerService.log("=== DOWNLOAD SUCCESS ===");
        return true;
      } else {
        throw Exception('Downloaded file is empty or doesn\'t exist');
      }

    } on DioException catch (e) {
      ToastServices.dismissProgress();
      
      LoggerService.log("DioException: ${e.type} - ${e.message}");
      LoggerService.log("Response data: ${e.response?.data}");
      LoggerService.log("Response status: ${e.response?.statusCode}");
      
      if (e.type == DioExceptionType.cancel) {
        ToastServices.info('Cancelled', 'Download was cancelled');
      } else if (e.type == DioExceptionType.connectionTimeout) {
        ToastServices.error('Timeout', 'Connection timed out. Please check your internet connection.');
      } else if (e.type == DioExceptionType.receiveTimeout) {
        ToastServices.error('Timeout', 'Download timed out. Please try again.');
      } else if (e.response?.statusCode == 401) {
        ToastServices.error('Unauthorized', 'Please login again and try downloading.');
      } else if (e.response?.statusCode == 403) {
        ToastServices.error('Forbidden', 'You don\'t have permission to download this file.');
      } else if (e.response?.statusCode == 404) {
        ToastServices.error('Not Found', 'The requested file was not found.');
      } else {
        ToastServices.error('Download Failed', 'Network error: ${e.message}');
      }
      return false;
      
    } catch (e) {
      ToastServices.dismissProgress();
      LoggerService.log('Download error: $e');
      ToastServices.error('Download Failed', e.toString());
      return false;
    } finally {
      _lastReportedProgress = -1;
      LoggerService.log("=== DOWNLOAD END ===");
    }
  }

  /// Configure Dio with headers and timeouts
  static void _configureDio(String token, Map<String, String>? additionalHeaders) {
    _dio.options = BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(minutes: 5), // Increased for large files
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/pdf,application/octet-stream,*/*',
        'User-Agent': 'Flutter-Download-Client',
        'Connection': 'keep-alive',
        ...?additionalHeaders,
      },
    );

    LoggerService.log("Dio configured with headers: ${_dio.options.headers}");
  }

  /// Request storage permissions based on Android version
  static Future<bool> _requestPermissions() async {
    if (!Platform.isAndroid) {
      LoggerService.log("iOS platform - no permissions needed");
      return true;
    }

    try {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      
      LoggerService.log("Android SDK version: ${androidInfo.version.sdkInt}");
      
      // Android 13+ (API 33+) doesn't need storage permission for Downloads
      if (androidInfo.version.sdkInt >= 33) {
        LoggerService.log("Android 13+ - no storage permission needed");
        return true;
      }

      // Android 11-12 (API 30-32) - try manage external storage first
      if (androidInfo.version.sdkInt >= 30) {
        LoggerService.log("Android 11-12 - checking manage external storage permission");
        var status = await Permission.manageExternalStorage.status;
        if (!status.isGranted) {
          status = await Permission.manageExternalStorage.request();
        }
        if (status.isGranted) {
          LoggerService.log("Manage external storage permission granted");
          return true;
        }
      }

      // Fallback to regular storage permission
      LoggerService.log("Checking regular storage permission");
      var storageStatus = await Permission.storage.status;
      if (!storageStatus.isGranted) {
        storageStatus = await Permission.storage.request();
      }
      
      LoggerService.log("Storage permission status: $storageStatus");
      return storageStatus.isGranted;
    } catch (e) {
      LoggerService.log('Permission request error: $e');
      return false;
    }
  }

  /// Get appropriate download directory
  static Future<Directory> _getDownloadDirectory() async {
    if (Platform.isAndroid) {
      // Try primary Downloads folder
      final downloadsDir = Directory('/storage/emulated/0/Download');
      if (await downloadsDir.exists()) {
        LoggerService.log("Using Android Downloads directory: ${downloadsDir.path}");
        return downloadsDir;
      }
      
      // Try external storage
      final externalDir = await getExternalStorageDirectory();
      if (externalDir != null) {
        final downloadPath = Directory('${externalDir.path}/Download');
        await downloadPath.create(recursive: true);
        LoggerService.log("Using Android external storage: ${downloadPath.path}");
        return downloadPath;
      }
    } else if (Platform.isIOS) {
      // iOS - use Application Support directory
      final appSupportDir = await getApplicationSupportDirectory();
      final downloadPath = Directory('${appSupportDir.path}/Downloads');
      await downloadPath.create(recursive: true);
      LoggerService.log("Using iOS app support directory: ${downloadPath.path}");
      return downloadPath;
    }
    
    // Fallback
    final fallbackDir = await getApplicationDocumentsDirectory();
    LoggerService.log("Using fallback directory: ${fallbackDir.path}");
    return fallbackDir;
  }

  /// Sanitize filename for safe storage
  static String _sanitizeFilename(String filename) {
    String sanitized = filename.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
    
    // Add PDF extension if not present
    if (!sanitized.toLowerCase().endsWith('.pdf')) {
      sanitized += '.pdf';
    }
    
    return sanitized;
  }

  /// Handle platform-specific post-download actions
  static Future<void> _handlePostDownload(String filePath, String filename) async {
    if (Platform.isAndroid) {
      await _notifyMediaScanner(filePath);
      ToastServices.success('Download Complete', 'File saved to Downloads');
    } else if (Platform.isIOS) {
      await _handleIOSDownload(filePath, filename);
    }
  }

  /// Add file to Android Media Scanner
  static Future<void> _notifyMediaScanner(String filePath) async {
    if (!Platform.isAndroid) return;
    
    try {
      const platform = MethodChannel('media_scanner');
      await platform.invokeMethod('scanFile', {'path': filePath});
    } catch (e) {
      LoggerService.log('Media scanner notification failed: $e');
    }
  }

  /// Handle iOS download completion
  static Future<void> _handleIOSDownload(String filePath, String filename) async {
    try {
      ToastServices.success('Download Complete', 'Tap to save to Files');
      
      final file = File(filePath);
      if (await file.exists()) {
        await Share.shareXFiles(
          [XFile(filePath)],
          text: 'Downloaded: $filename',
          subject: filename,
        );
      }
    } catch (e) {
      LoggerService.log('iOS download handling error: $e');
      ToastServices.success('Download Complete', 'File downloaded successfully');
    }
  }

  /// Cancel ongoing download
  static void cancelDownload() {
    _cancelToken?.cancel('User cancelled download');
    ToastServices.dismissProgress();
  }
}