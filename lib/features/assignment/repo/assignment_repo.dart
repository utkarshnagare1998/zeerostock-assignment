// assignment_repo.dart (With Date Filter)
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../model/assignment_model.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/network_service.dart';

class SignedUrlResponse {
  final String? signedUrl;
  final String? uploadUrl;
  final String? fileUrl;

  SignedUrlResponse({this.signedUrl, this.uploadUrl, this.fileUrl});

  factory SignedUrlResponse.fromJson(Map<String, dynamic> json) {
    return SignedUrlResponse(
      signedUrl: json['signedUrl'] ?? json['signed_url'] ?? json['url'],
      uploadUrl: json['uploadUrl'] ?? json['upload_url'],
      fileUrl: json['fileUrl'] ?? json['file_url'],
    );
  }

  String? get effectiveUploadUrl => signedUrl ?? uploadUrl;
  String? get effectiveFileUrl => fileUrl ?? effectiveUploadUrl?.split('?').first;
}

class AssignmentRepo {
  static final _instance = AssignmentRepo._internal();
  factory AssignmentRepo() => _instance;
  AssignmentRepo._internal();
  
  final NetworkService _service = getIt<NetworkService>();
  final Dio _uploadDio = Dio();
  
  static const String _documentUploadBaseUrl = 'mzdj9zyo62.execute-api.ap-south-1.amazonaws.com';
  static const String _assignmentBaseUrl = 'dt1wp7hrm9.execute-api.ap-south-1.amazonaws.com';

  Future<AssignmentResponseModel?> getAssignmentData({
    required String clientId,
    int? page,
    int? pageSize,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      
      // Add pagination parameters
      if (page != null) queryParams["page"] = page.toString();
      if (pageSize != null) queryParams["pageSize"] = pageSize.toString();
      
      // Add date filter parameters
      if (startDate != null) {
        queryParams["startDate"] = DateFormat('yyyy-MM-dd').format(startDate);
      }
      if (endDate != null) {
        queryParams["endDate"] = DateFormat('yyyy-MM-dd').format(endDate);
      }

      final response = await _service.getRequest(
        "/auth/api/assignments/client/$clientId/myown",
        baseUrl: _assignmentBaseUrl,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );
      
      return response != null ? AssignmentResponseModel.fromJson(response) : null;
    } catch (e) {
      return null;
    }
  }

  Future<SignedUrlResponse?> getSignedUrl(String fileName) async {
    try {
      final response = await _service.getRequest(
        '/doc-upload/signed-url',
        baseUrl: _documentUploadBaseUrl,
        queryParameters: {
          'fileName': fileName,
          'public': 'true',
          'action': 'write',
        },
      );

      return response != null ? SignedUrlResponse.fromJson(response) : null;
    } catch (e) {
      return null;
    }
  }

  Future<String?> uploadFileToS3(
    File file,
    SignedUrlResponse signedUrlResponse, {
    Function(double)? onProgress,
  }) async {
    try {
      final uploadUrl = signedUrlResponse.effectiveUploadUrl;
      if (uploadUrl == null) return null;

      final fileBytes = await file.readAsBytes();
      final contentType = _getContentType(file.path);

      final response = await _uploadDio.put(
        uploadUrl,
        data: fileBytes,
        options: Options(
          headers: {
            'Content-Type': contentType,
            'Content-Length': fileBytes.length.toString(),
          },
          followRedirects: false,
          validateStatus: (status) => status != null && status >= 200 && status < 300,
        ),
        onSendProgress: onProgress != null
            ? (sent, total) => total > 0 ? onProgress(sent / total) : null
            : null,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return signedUrlResponse.effectiveFileUrl ?? uploadUrl;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> submitAssignment(String clientId, Map<String, dynamic> submissionData) async {
    try {
      final response = await _service.postRequest(
        '/auth/api/assignment/submissions/client/$clientId',
        baseUrl: _assignmentBaseUrl,
        body: submissionData,
      );
      return response != null;
    } catch (e) {
      return false;
    }
  }

  String _getContentType(String filePath) {
    final extension = filePath.split('.').last.toLowerCase();
    final typeMap = {
      'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'png': 'image/png',
      'pdf': 'application/pdf', 'doc': 'application/msword',
      'docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'mp4': 'video/mp4', 'txt': 'text/plain',
    };
    return typeMap[extension] ?? 'application/octet-stream';
  }
}