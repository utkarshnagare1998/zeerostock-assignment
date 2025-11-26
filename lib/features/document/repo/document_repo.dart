import 'package:dio/dio.dart';

import '../../../../utils/dependency_locator.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/networks/end_point.dart';
import '../../../../utils/networks/network_service.dart';
import '../model/document_model.dart';

class DocumentRepo {
  static final _instance = DocumentRepo._internal();
  DocumentRepo._internal();
  factory DocumentRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  /// Get all documents for a client
  Future<DocumentResponse?> getAllDocuments({
    required String clientId,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      LoggerService.log("Fetching documents for client: $clientId, page: $page");
      
      final response = await _service.getRequest(
        "${EndPoint.getDocumentsUrl}$clientId/myown",
        queryParameters: {
          'page': page.toString(),
          'limit': limit.toString(),
        },
      );
      
      return DocumentResponse.fromJson(response);
    } catch (e) {
      LoggerService.error("Failed to get documents: $e");
      return null;
    }
  }

  /// Upload document directly to server with file
  Future<DocumentUploadResponse?> uploadDocumentWithFile({
    required String clientId,
    required String documentId,
    required String filePath,
    Function(double progress)? onProgress,
  }) async {
    try {
      LoggerService.log("Uploading document file for client: $clientId, document: $documentId");
      
      final response = await _service.postFileRequest(
        "/auth/api/documents/client/$clientId/document/$documentId/upload",
        filePath: filePath,
        onProgress: onProgress,
      );

      if (response != null) {
        LoggerService.log("Document uploaded successfully: $response");
        return DocumentUploadResponse.fromJson(response);
      }
      
      return null;
    } catch (e) {
      LoggerService.error("Failed to upload document: $e");
      return null;
    }
  }

  /// Upload document metadata to backend
  Future<bool> uploadDocumentMetadata({
    required String clientId,
    required String roleDocumentRequirementId,
    required String documentTypeId,
    required String originalFilename,
    required String fileKey, 
    required String mimeType,
    String? documentNumber,
    DateTime? issueDate,
    DateTime? expiryDate,
    String approvalStatus = 'pending',
    String notes = 'Uploaded via mobile app',
    bool isActive = true,
  }) async {
    try {
      final data = {
        "client_id": clientId,
        "role_document_requirement_id": roleDocumentRequirementId,
        "document_type_id": documentTypeId,
        "original_filename": originalFilename,
        "file_path": fileKey, 
        "mime_type": mimeType,
        "approval_status": approvalStatus,
        "notes": notes,
        "is_active": isActive,
      };

      if (documentNumber != null && documentNumber.isNotEmpty) {
        data["document_number"] = documentNumber;
      }

      if (issueDate != null) {
        data["issue_date"] = issueDate.toIso8601String();
      }

      if (expiryDate != null) {
        data["expiry_date"] = expiryDate.toIso8601String();
      }

      LoggerService.log("Uploading document metadata for: $originalFilename");

      await _service.postRequest(
        "${EndPoint.getDocumentsUrl}$clientId/upload",
        body: data,
      );

      LoggerService.log("Document metadata uploaded successfully");
      return true;
    } on DioException catch (e) {
      final errorMessage = _extractErrorMessage(e);
      LoggerService.error("API Error uploading metadata: $errorMessage");
      throw errorMessage;
    } catch (e) {
      LoggerService.error("Unexpected error uploading metadata: $e");
      throw 'Failed to upload document metadata';
    }
  }

    Future<String?> getPresignedUrl({
    required String documentKey,
  }) async {
    try {
      LoggerService.log("Requesting presigned URL for document: $documentKey");
      
      final response = await _service.postRequest(
        "/auth/api/documents/presigned-url",
        body: {
          "key": documentKey,
        },
      );

      if (response != null && response['data'] != null) {
        LoggerService.log("Presigned URL received: ${response['data']}");
        return response['data'];
      }
      
      LoggerService.error("Failed to get presigned URL - no data in response");
      return null;
    } catch (e) {
      LoggerService.error("Failed to get presigned URL: $e");
      return null;
    }
  }


  /// Delete document
  Future<bool> deleteDocument({
    required String clientId,
    required String documentId,
  }) async {
    try {
      LoggerService.log("Deleting document: $documentId");

      await _service.deleteRequest(
        "${EndPoint.getDocumentsUrl}$clientId/documents/$documentId",
      );

      LoggerService.log("Document deleted successfully");
      return true;
    } on DioException catch (e) {
      final errorMessage = _extractErrorMessage(e);
      LoggerService.error("API Error deleting document: $errorMessage");
      throw errorMessage;
    } catch (e) {
      LoggerService.error("Unexpected error deleting document: $e");
      throw 'Failed to delete document';
    }
  }

  /// Extract error message from DioException
  String _extractErrorMessage(DioException e) {
    if (e.response?.data != null) {
      if (e.response!.data is Map) {
        return e.response!.data['error'] ?? 
               e.response!.data['message'] ?? 
               'Something went wrong';
      }
      return e.response!.data.toString();
    }
    return e.message ?? 'Network error occurred';
  }

}

/// Response model for document upload
class DocumentUploadResponse {
  final bool success;
  final String message;
  final DocumentUploadData? data;

  DocumentUploadResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory DocumentUploadResponse.fromJson(Map<String, dynamic> json) {
    return DocumentUploadResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? DocumentUploadData.fromJson(json['data']) : null,
    );
  }
}

class DocumentUploadData {
  final String url;
  final String key;
  final String filename;
  final String mimetype;

  DocumentUploadData({
    required this.url,
    required this.key,
    required this.filename,
    required this.mimetype,
  });

  factory DocumentUploadData.fromJson(Map<String, dynamic> json) {
    return DocumentUploadData(
      url: json['url'] ?? '',
      key: json['key'] ?? '',
      filename: json['filename'] ?? '',
      mimetype: json['mimetype'] ?? '',
    );
  }
}