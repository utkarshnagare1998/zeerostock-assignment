import 'dart:io';
import 'package:intl/intl.dart';
import '../model/assignment_model.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/network_service.dart';

class UploadResponse {
  final String? url;
  final String? key;
  final String? filename;
  final String? mimetype;

  UploadResponse({
    this.url,
    this.key,
    this.filename,
    this.mimetype,
  });

  factory UploadResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;
    return UploadResponse(
      url: data?['url'],
      key: data?['key'],
      filename: data?['filename'],
      mimetype: data?['mimetype'],
    );
  }
}

class AssignmentRepo {
  static final _instance = AssignmentRepo._internal();
  factory AssignmentRepo() => _instance;
  AssignmentRepo._internal();
  
  final NetworkService _service = getIt<NetworkService>();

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
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );
      
      return response != null ? AssignmentResponseModel.fromJson(response) : null;
    } catch (e) {
      return null;
    }
  }

  Future<UploadResponse?> uploadFile({
    required String clientId,
    required String submissionId,
    required File file,
    Function(double)? onProgress,
  }) async {
    try {

      final response = await _service.postFileRequest(
        '/auth/api/assignment/submissions/client/$clientId/submission/$submissionId/upload',
        filePath: file.path,
        onProgress: onProgress,
      );

      return response != null ? UploadResponse.fromJson(response) : null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> submitAssignment(String clientId, Map<String, dynamic> submissionData) async {
    try {
      final response = await _service.postRequest(
        '/auth/api/assignment/submissions/client/$clientId',
        body: submissionData,
      );
      return response != null;
    } catch (e) {
      return false;
    }
  }
}