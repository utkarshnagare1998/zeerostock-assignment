// document_repo.dart
import 'dart:io';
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

  /// Get signed URL for file upload using NetworkService
  Future<SignedUrlResponse?> getSignedUrl({
    required String fileName,
    bool public = true,
    String action = 'write',
  }) async {
    try {
      final encodedFileName = Uri.encodeComponent(fileName);
      
      LoggerService.log("Requesting signed URL for file: $fileName");
      Map<String,dynamic> data = {
          'fileName': encodedFileName,
          'public': public.toString(),
          'action': action,
        };
      
      // Use NetworkService with external base URL for AWS API Gateway
      final response = await _service.getRequest(
        EndPoint.getSignedUrlBase, 
        baseUrl: EndPoint.documentBaseUrl, 
        queryParameters: data 
      );

      LoggerService.log("Signed URL response received: $response");
      
      final signedUrlResponse = SignedUrlResponse.fromJson(response);
      LoggerService.log("Parsed signed URL: ${signedUrlResponse.signedUrl}");
      
      return signedUrlResponse;
    } catch (e) {
      LoggerService.error("Failed to get signed URL: $e");
      return null;
    }
  }

  /// Upload file to S3 using signed URL with Dio
  Future<bool> uploadFileToS3({
    required String signedUrl,
    required File file,
    required String mimeType,
  }) async {
    try {
      LoggerService.log("Uploading file to S3: $signedUrl");

      // Validate signed URL
      if (signedUrl.isEmpty) {
        LoggerService.error("Signed URL is empty");
        return false;
      }

      // Parse the signed URL to extract components
      final uri = Uri.parse(signedUrl);
      if (uri.host.isEmpty) {
        LoggerService.error("Invalid signed URL - no host: $signedUrl");
        return false;
      }

      final bytes = await file.readAsBytes();
      LoggerService.log("File size: ${bytes.length} bytes, MIME: $mimeType");

      // Create a separate Dio instance for S3 upload (no auth headers needed)
      final s3Dio = Dio(BaseOptions(
        connectTimeout: const Duration(minutes: 5),
        receiveTimeout: const Duration(minutes: 5),
        sendTimeout: const Duration(minutes: 5),
      ));

      final response = await s3Dio.putUri(
        uri,
        data: bytes,
        options: Options(
          headers: {
            'Content-Type': mimeType,
            'Content-Length': bytes.length,
          },
          responseType: ResponseType.plain,
        ),
      );

      LoggerService.log("S3 upload status: ${response.statusCode}");

      if (response.statusCode == 200) {
        LoggerService.log("File uploaded successfully to S3");
        return true;
      } else {
        LoggerService.error("S3 upload failed: ${response.statusCode} - ${response.statusMessage}");
        return false;
      }
    } catch (e) {
      LoggerService.error("Failed to upload file to S3: $e");
      return false;
    }
  }

  /// Upload document metadata to backend
  Future<bool> uploadDocument({
    required String clientId,
    required String roleDocumentRequirementId,
    required String documentTypeId,
    required String originalFilename,
    required String filePath,
    required String mimeType,
    String? documentNumber,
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
        "file_path": filePath,
        "mime_type": mimeType,
        "document_number": documentNumber ?? _generateDocumentNumber(),
        "approval_status": approvalStatus,
        "notes": notes,
        "is_active": isActive,
      };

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

  /// Generate unique document number
  String _generateDocumentNumber() {
    return "DOC-${DateTime.now().millisecondsSinceEpoch}";
  }
}