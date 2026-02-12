import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart' as dio;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:http_parser/http_parser.dart' as http_parser;
import 'package:office_book_app/utils/dependency_locator.dart';
import 'package:office_book_app/utils/logger_service.dart';
import 'package:office_book_app/utils/networks/app_interceptor.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../repo/dashboard_repo.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/dependency_locator.dart';

class BreakAdjustmentController extends GetxController {
  final IDashboardRepo dashboardRepo = DashboardRepo();
  final NetworkService _networkService = getIt<NetworkService>();
  
  final TextEditingController reasonController = TextEditingController();
  final TextEditingController breakStartTimeController = TextEditingController();
  final TextEditingController resumedTimeController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  
  DateTime? selectedDate;
  TimeOfDay? breakStartTime;
  TimeOfDay? resumedTime;
  TimeOfDay? dayStartTime;
  TimeOfDay? dayEndTime;
  String? breakStartTimeError;
  String? resumedTimeError;

  
  List<String> proofPaths = [];
  List<String> attachmentFileNames = [];
  List<String> localAttachmentPaths = [];
  bool isUploading = false;
  double uploadProgress = 0.0;

  TimeOfDay? originalBreakStartTime;
  TimeOfDay? originalResumedTime;
  
  String? attendanceId;

  void initializeTime({
    required DateTime date,
    required String? attId,
    TimeOfDay? initialBreakTime,
    TimeOfDay? initialResumeTime,
    TimeOfDay? dayStart,
    TimeOfDay? dayEnd,
  }) {
    selectedDate = date;
    attendanceId = attId;
    dayStartTime = dayStart;
    dayEndTime = dayEnd;
    
    originalBreakStartTime = initialBreakTime;
    originalResumedTime = initialResumeTime;
    
    breakStartTime = initialBreakTime;
    resumedTime = initialResumeTime;
    
    dateController.text = DateFormat('yyyy-MM-dd').format(date);
    if (breakStartTime != null) {
      breakStartTimeController.text = _formatTimeOfDay(breakStartTime!);
    }
    
    if (resumedTime != null) {
      resumedTimeController.text = _formatTimeOfDay(resumedTime!);
    } else {
      resumedTimeController.clear();
    }
    
    reasonController.clear();
    proofPaths.clear();
    attachmentFileNames.clear();
    localAttachmentPaths.clear();
    breakStartTimeError = null;
    resumedTimeError = null;
    
    update();
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat('hh:mm a').format(dt);
  }

  bool isTimeBefore(TimeOfDay time1, TimeOfDay time2) {
    return time1.hour < time2.hour || 
           (time1.hour == time2.hour && time1.minute < time2.minute);
  }

  bool isTimeAfter(TimeOfDay time1, TimeOfDay time2) {
    return time1.hour > time2.hour || 
           (time1.hour == time2.hour && time1.minute > time2.minute);
  }

  bool isTimeEqual(TimeOfDay time1, TimeOfDay time2) {
    return time1.hour == time2.hour && time1.minute == time2.minute;
  }

 void _validateTimes() {
  breakStartTimeError = null;
  resumedTimeError = null;

  if (breakStartTime != null && originalBreakStartTime != null) {
    if (isTimeBefore(breakStartTime!, originalBreakStartTime!)) {
      breakStartTimeError = "Time must be after or equal to ${_formatTimeOfDay(originalBreakStartTime!)}";
    }
  }

  if (breakStartTime != null && originalResumedTime != null) {
    if (isTimeAfter(breakStartTime!, originalResumedTime!)) {
      breakStartTimeError = "Time must be before or equal to ${_formatTimeOfDay(originalResumedTime!)}";
    }
  }

  if (resumedTime != null && originalResumedTime != null) {
    if (isTimeAfter(resumedTime!, originalResumedTime!)) {
      resumedTimeError = "Time must be before or equal to ${_formatTimeOfDay(originalResumedTime!)}";
    }
  }

  if (resumedTime != null && originalBreakStartTime != null) {
    if (isTimeBefore(resumedTime!, originalBreakStartTime!)) {
      resumedTimeError = "Time must be after or equal to ${_formatTimeOfDay(originalBreakStartTime!)}";
    }
  }

  if (breakStartTime != null && resumedTime != null) {
    if (isTimeAfter(breakStartTime!, resumedTime!)) {
      breakStartTimeError = "Start time (${_formatTimeOfDay(breakStartTime!)}) must be before or equal to resume time (${_formatTimeOfDay(resumedTime!)})";
      resumedTimeError = "Resume time (${_formatTimeOfDay(resumedTime!)}) must be after or equal to start time (${_formatTimeOfDay(breakStartTime!)})";
    }
  }

  update();
}

Future<void> pickBreakStartTime(BuildContext context) async {
  final TimeOfDay? timeBeforePicker = breakStartTime;
  
  final TimeOfDay? picked = await showTimePicker(
    context: context,
    initialTime: breakStartTime ?? originalBreakStartTime ?? TimeOfDay.now(),
    builder: (context, child) {
      return Theme(
        data: ThemeData.dark().copyWith(
          primaryColor: AppColors.parentBgColor,
          colorScheme: const ColorScheme.dark(
            primary: AppColors.parentBgColor,
            onPrimary: Colors.white,
            surface: Color(0xFF363845),
            onSurface: Colors.white,
          ),
          timePickerTheme: TimePickerThemeData(
            backgroundColor: const Color(0xFF363845),
            hourMinuteTextColor: AppColors.backgroundColor,
            dialHandColor: AppColors.parentBgColor,
            dialBackgroundColor: Colors.grey[700],
            dayPeriodColor: WidgetStateColor.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? AppColors.parentBgColor
                  : AppColors.bottomBarBackColor,
            ),
          ),
        ),
        child: child!,
      );
    },
  );
  
  if (picked != null && picked != timeBeforePicker) {
    breakStartTime = picked;
    breakStartTimeController.text = _formatTimeOfDay(picked);
    _validateTimes();
  } else {
    update();
  }
}

Future<void> pickResumedTime(BuildContext context) async {
  final TimeOfDay? timeBeforePicker = resumedTime;
  
  final TimeOfDay? picked = await showTimePicker(
    context: context,
    initialTime: resumedTime ?? originalResumedTime ?? TimeOfDay.now(),
    builder: (context, child) {
      return Theme(
        data: ThemeData.dark().copyWith(
          primaryColor: AppColors.parentBgColor,
          colorScheme: ColorScheme.dark(
            primary: AppColors.parentBgColor,
            onPrimary: Colors.white,
            surface: Colors.grey[800]!,
            onSurface: Colors.white,
          ),
          timePickerTheme: TimePickerThemeData(
            backgroundColor: const Color(0xFF363845),
            hourMinuteTextColor: AppColors.backgroundColor,
            dialHandColor: AppColors.parentBgColor,
            dialBackgroundColor: Colors.grey[700],
            dayPeriodColor: WidgetStateColor.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? AppColors.parentBgColor
                  : AppColors.bottomBarBackColor,
            ),
          ),
        ),
        child: child!,
      );
    },
  );
  
  if (picked != null && picked != timeBeforePicker) {
    resumedTime = picked;
    resumedTimeController.text = _formatTimeOfDay(picked);
    _validateTimes();
  } else {
    update();
  }
}


  Future<void> pickAttachment() async {
  try {
    if (isUploading) {
      ToastServices.error("Wait", "A file is already uploading...");
      return;
    }

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
    if (clientId == null || clientId.isEmpty) {
      ToastServices.error("Error", "Client ID not found");
      return;
    }

    if (attendanceId == null) {
      ToastServices.error("Error", "Attendance ID missing");
      return;
    }

    final typeMap = {
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'svg': 'image/svg',
      'pdf': 'application/pdf',
      'xls': 'application/vnd.ms-excel',
    };
    
    final allowedExtensions = typeMap.keys.toList();
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
      withData: kIsWeb,
      allowMultiple: true,
    );

    if (result == null || result.files.isEmpty) {
      return;
    }

    for (final pickedFile in result.files) {
      final fileName = pickedFile.name.toLowerCase();
      final fileExtension = fileName.split('.').last;
      
      if (!allowedExtensions.contains(fileExtension)) {
        ToastServices.error(
          "Invalid File Type", 
          "Only JPG, JPEG, PNG, SVG, PDF and Excel files are allowed.\n\n'${pickedFile.name}' is not supported."
        );
        continue;
      }

      const int maxFileSize = 5 * 1024 * 1024; 
      if (pickedFile.size > maxFileSize) {
        ToastServices.error("Error", 'File "${pickedFile.name}" is too large. Maximum size is 5MB.');
        continue;
      }

      if (kIsWeb) {
        if (pickedFile.bytes == null) {
          ToastServices.error("Error", "Could not access file data for ${pickedFile.name}");
          continue;
        }

        await _uploadFileBytes(
          bytes: pickedFile.bytes!,
          fileName: pickedFile.name,
          fileSize: pickedFile.size,
          clientId: clientId,
        );
      } else {
        if (pickedFile.path == null) {
          ToastServices.error("Error", "Could not access file path for ${pickedFile.name}");
          continue;
        }
        final file = File(pickedFile.path!);
        if (!await file.exists()) {
          ToastServices.error("Error", "File does not exist: ${pickedFile.name}");
          continue;
        }

        await _uploadFile(
          file: file,
          fileName: pickedFile.name,
          fileSize: pickedFile.size,
        );
      }
    }
  } catch (e) {
    if (e.toString().contains('file_picker')) {
      ToastServices.error(
        "File Selection Error", 
        "Please select valid files (Images, PDF, Excel)."
      );
    } else {
      ToastServices.error("Error", "Failed to pick file: $e");
    }
  }
}

  Future<void> _uploadFile({
    required File file,
    required String fileName,
    required int fileSize,
  }) async {
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    if (clientId == null || attendanceId == null) {
      ToastServices.error("Error", "Client ID or Attendance ID missing");
      return;
    }

    try {
      final alreadyUploaded = attachmentFileNames.any(
        (uploaded) => uploaded.toLowerCase() == fileName.toLowerCase(),
      );

      if (alreadyUploaded) {
        ToastServices.error("Error", "This file has already been uploaded.");
        return;
      }

      isUploading = true;
      uploadProgress = 0.0;
      update();

      final response = await dashboardRepo.uploadAdjustmentFile(
        clientId: clientId,
        adjustmentId: attendanceId!,
        filePath: file.path,
        onProgress: (progress) {
          uploadProgress = progress;
          update();
        },
      );

      _handleUploadResponse(response, fileName, file.path);

    } on dio.DioException catch (e) {
      _handleUploadError(e);
    } catch (e) {
      String errorMessage = "Failed to upload file";
      if (e.toString().contains('Exception:')) {
        errorMessage = e.toString()
            .replaceFirst('Exception:', '')
            .replaceAll('Exception ', '')
            .trim();
      }
      log("Upload Error: $e");
      ToastServices.error("Upload Failed", errorMessage);
    } finally {
      isUploading = false;
      uploadProgress = 0.0;
      update();
    }
  }

  Future<void> _uploadFileBytes({
    required List<int> bytes,
    required String fileName,
    required int fileSize,
    required String clientId,
  }) async {
    try {
      final alreadyUploaded = attachmentFileNames.any(
        (uploaded) => uploaded.toLowerCase() == fileName.toLowerCase(),
      );

      if (alreadyUploaded) {
        ToastServices.error("Error", "This file has already been uploaded.");
        return;
      }

      isUploading = true;
      uploadProgress = 0.0;
      update();

      final uploadDio = dio.Dio(dio.BaseOptions(
        baseUrl: 'https://${EndPoint.appBaseUrl}',
        connectTimeout: const Duration(minutes: 5),
        receiveTimeout: const Duration(minutes: 5),
        sendTimeout: const Duration(minutes: 5),
      ));

      final appInterceptor = getIt<AppInterceptor>();
      uploadDio.interceptors.add(appInterceptor);

      String accessToken = GetStorage().read(LocalStorageKeyStrings.accessToken) ?? '';
      if (accessToken.isEmpty) {
        throw Exception("Access token not found");
      }

      final mimeType = _getMimeType(fileName);
      final contentType = http_parser.MediaType.parse(mimeType);

      final formData = dio.FormData.fromMap({
        'file': dio.MultipartFile.fromBytes(
          bytes,
          filename: fileName,
          contentType: contentType,
        ),
      });

      final url = '${EndPoint.uploadAdjustmentFileUrl}$clientId/adjustment/$attendanceId/upload';

      final response = await uploadDio.post(
        url,
        data: formData,
        options: dio.Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
            'Accept': '*/*',
          },
          validateStatus: (status) => status != null && status < 500,
        ),
        onSendProgress: (sent, total) {
          if (total > 0) {
            uploadProgress = sent / total;
            update();
          }
        },
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        final errorMsg = response.data is Map
            ? (response.data['message'] ?? response.data['error'] ?? "Upload failed")
            : "Upload failed";
        throw Exception(errorMsg);
      }

      if (response.data == null || response.data.isEmpty) {
        throw Exception("Upload failed — empty response");
      }

      _handleUploadResponse({'success': true, 'data': response.data}, fileName, fileName); 

    } catch (e) {
      String errorMessage = "Upload failed";
      if (e.toString().contains('Exception:')) {
        errorMessage = e.toString()
            .replaceFirst('Exception:', '')
            .replaceAll('Exception ', '')
            .trim();
      }
      ToastServices.error("Upload Failed", errorMessage);
      LoggerService.error("Upload Error: $e");
    } finally {
      isUploading = false;
      uploadProgress = 0.0;
      update();
    }
  }

void _handleUploadResponse(Map<String, dynamic> response, String fileName, String localPath) {
  if (response['success'] == true || response['data'] != null) {
    String? storedPath;
    final data = response['data'];
    
    if (data is Map) {
      storedPath = data['path'] ?? 
                   data['key'] ?? 
                   data['file_path'] ?? 
                   data['url'];
    } else if (data is String) {
      storedPath = data;
    }
    
    if (storedPath == null && response['path'] != null) {
      storedPath = response['path'];
    }
    
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

    if (storedPath == null || storedPath.isEmpty) {
       storedPath = "client/$clientId/break-adjustment/$attendanceId/proof/$fileName";
    }

    proofPaths.add(storedPath);
    attachmentFileNames.add(fileName);
    localAttachmentPaths.add(localPath);
    
    String successMessage = "File uploaded successfully";
    if (response['message'] != null && response['message'].toString().isNotEmpty) {
      successMessage = response['message'].toString();
    } else if (data is Map && data['message'] != null) {
      successMessage = data['message'].toString();
    }
    
    ToastServices.success("Success", successMessage);
  } else {
    throw Exception(response['message'] ?? "Upload failed");
  }
}

  void _handleUploadError(dio.DioException e) {
    String errorMessage = "Failed to upload file";

    if (e.response?.data != null) {
      if (e.response!.data is Map<String, dynamic>) {
        errorMessage = e.response!.data['message'] ??
            e.response!.data['error'] ??
            "Upload failed";
      } else if (e.response!.data is String) {
        errorMessage = e.response!.data;
      }
    } else {
      switch (e.type) {
        case dio.DioExceptionType.connectionTimeout:
        case dio.DioExceptionType.sendTimeout:
        case dio.DioExceptionType.receiveTimeout:
          errorMessage = "Upload timeout. Please check your internet connection.";
          break;
        case dio.DioExceptionType.connectionError:
          errorMessage = "Network error.";
          break;
        case dio.DioExceptionType.badResponse:
          errorMessage = "Server error. Please try again later.";
          break;
        default:
          errorMessage = "Upload failed. Please try again.";
      }
    }

    ToastServices.error("Upload Failed", errorMessage);
  }

  String _getMimeType(String fileName) {
    if (fileName.toLowerCase().endsWith('.jpg') || fileName.toLowerCase().endsWith('.jpeg')) {
      return 'image/jpeg';
    } else if (fileName.toLowerCase().endsWith('.png')) {
      return 'image/png';
    } else if (fileName.toLowerCase().endsWith('.pdf')) {
      return 'application/pdf';
    } else if (fileName.toLowerCase().endsWith('.svg')) {
      return 'image/svg+xml';
    } else if (fileName.toLowerCase().endsWith('.xls')) {
      return 'application/vnd.ms-excel';
    }
    return 'application/octet-stream';
  }

  void removeAttachment(int index) {
    if (index < attachmentFileNames.length) {
      attachmentFileNames.removeAt(index);
      proofPaths.removeAt(index);
      if (index < localAttachmentPaths.length) {
        localAttachmentPaths.removeAt(index);
      }
      update();
    }
  }

  Future<void> submitAdjustment() async {
  if (breakStartTime == null || resumedTime == null) {
    ToastServices.error("Error", "Please select break and resume times");
    return;
  }

  _validateTimes();
  if (breakStartTimeError != null || resumedTimeError != null) {
    ToastServices.error("Error", "Please fix the time validation errors");
    return;
  }

  if (reasonController.text.isEmpty) {
    ToastServices.error("Error", "Please enter a reason");
    return;
  }

  final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
  if (clientId == null) return;

  showLoadingDialog();
  try {
    String applyUrl = "${EndPoint.breakAttachmentUrl}$clientId";
    
    String formatToISO(TimeOfDay time) {
      final dt = DateTime(selectedDate!.year, selectedDate!.month, selectedDate!.day, time.hour, time.minute);
      return dt.toUtc().toIso8601String();
    }

    Map<String, dynamic> payload = {
      "break_start_time": formatToISO(breakStartTime!),
      "resumed_time": formatToISO(resumedTime!),
      "date": DateFormat('yyyy-MM-dd').format(selectedDate!),
      "reason": reasonController.text,
      "proof": proofPaths,
    };

    final response = await _networkService.postRequest(
      applyUrl,
      body: payload,
    );

    if (response != null && response is Map && response['success'] == false) {
      String errorMessage = response['message'] ?? response['error'] ?? 'Failed to apply break adjustment';
      ToastServices.error("Error", errorMessage);
      return;
    }

    String successMessage = "Break adjustment applied successfully"; 
    if (response != null && response is Map) {
      if (response['message'] != null && response['message'].toString().isNotEmpty) {
        successMessage = response['message'].toString();
      } else if (response['data'] != null && response['data'] is Map) {
        if (response['data']['message'] != null) {
          successMessage = response['data']['message'].toString();
        }
      }
    }

    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
    ToastServices.success("Success", successMessage); 
  } on dio.DioException catch (e) {
    log("Apply adjustment error: $e");
    final data = e.response?.data;
    String errorMessage = 'Failed to apply break adjustment';
    if (data != null) {
      if (data['message'] != null) {
        errorMessage = data['message'].toString();
      } else if (data['error'] != null) {
        errorMessage = data['error'].toString();
      } else if (data['detail'] != null) {
        errorMessage = data['detail'].toString();
      }
    } else if (e.message != null && e.message!.isNotEmpty) {
      errorMessage = e.message!;
    }
    ToastServices.error("Error", errorMessage);
  } catch (e) {
    log("Apply adjustment error: $e");
    ToastServices.error("Error", "Something went wrong. Please try again later!");
  } finally {
    hideLoadingDialog();
  }
}
}