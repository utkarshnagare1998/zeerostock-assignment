import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';

class ScannerRepo {
  static final _instance = ScannerRepo._internal();
  ScannerRepo._internal();
  
  factory ScannerRepo() {
    return _instance;
  }
  
  final NetworkService _service = getIt<NetworkService>();
  
  // Debug version with more verbose logging
  Future<Map<String, dynamic>> markFaceAttendace({
    required File imageFile,
    required String userId,
    String? clientId,
  }) async {
    try {
      // Debug log file size and existence
      final fileSize = await imageFile.length();
      final exists = await imageFile.exists();
      log("File exists: $exists, size: $fileSize bytes");
      
      // Prepare additional data
      Map<String, dynamic> extraData = {
        'userId': userId,
      };
      
      // Add client ID if available
      if (clientId != null && clientId.isNotEmpty) {
        extraData['clientId'] = clientId;
      }
      
      log("Request data: $extraData");
      log("Image file path: ${imageFile.path}");
      
      // Make direct Dio request for maximum control
      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 60),
        followRedirects: true,
        maxRedirects: 5,
        validateStatus: (status) => true, // Accept all status codes for debugging
        headers: _getDebugHeaders(),
      ));
      
      // Add logging interceptor
      dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
        requestHeader: true,
        responseHeader: true,
      ));
      
      // Create form data
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.path.split('/').last,
        ),
        'userId': userId,
        if (clientId != null && clientId.isNotEmpty) 'clientId': clientId,
      });
      
      log("Sending request to http://13.127.215.111:8000/search_employee");
      
      // Make direct request
      final response = await dio.post(
        'http://13.127.215.111:8000/search_employee',
        data: formData,
      );
      
      // Log everything about the response
      log("Response status code: ${response.statusCode}");
      log("Response headers: ${response.headers}");
      log("Response data: ${response.data}");
      
      if (response.data == null) {
        log("WARNING: Received null response data despite successful status code ${response.statusCode}");
        
        // Return a structured response anyway
        return {
          'success': response.statusCode! >= 200 && response.statusCode! < 300,
          'response': response.data,
          'statusCode': response.statusCode,
          'headers': response.headers.map,
        };
      }
      
      return {
        'success': true,
        'response': response.data,
      };
    } on DioException catch (e) {
      log("DioError in marking face attendance: ${e.message}");
      log("DioError type: ${e.type}");
      log("DioError response status: ${e.response?.statusCode}");
      log("DioError response data: ${e.response?.data}");
      
      return {
        'success': false,
        'error': e.message ?? 'Network error occurred',
        'statusCode': e.response?.statusCode,
        'data': e.response?.data,
      };
    } catch (e) {
      log("Error in marking face attendance: $e");
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
  
  // Get debug headers for the request
  Map<String, dynamic> _getDebugHeaders() {
    final headers = {
      'Accept': 'application/json',
      'User-Agent': 'dio',
    };
    
    // Add authorization if available
    final token = LocalStorageKeyStrings.accessToken;
    if (token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    
    return headers;
  }

Future puntchInOut({required Map<String, dynamic> data}) async {
    try {
      final response =
          await _service.postRequest(EndPoint.attendanceInOut, body: data);
      log("Verify OTP Response: $response");
      return response;
    } catch (e) {
      log("Error in verifyOtp: $e");
      return e;
    }
  }
}