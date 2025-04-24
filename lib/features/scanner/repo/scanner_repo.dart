import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:mime/mime.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import 'package:http_parser/http_parser.dart';


class ScannerRepo {
  static final _instance = ScannerRepo._internal();
  ScannerRepo._internal();
  
  factory ScannerRepo() {
    return _instance;
  }
  
  final NetworkService _service = getIt<NetworkService>();
  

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
    log("Image file path: ${imageFile.path}");
    
    // Create Dio instance
    final dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 60),
      followRedirects: true,
      maxRedirects: 5,
      validateStatus: (status) => true,
      headers: {
        'accept': 'application/json',
      },
    ));
    
    // Add logging interceptor
    dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
      requestHeader: true,
      responseHeader: true,
    ));
    
    // Get MIME type of the file
    final mimeType = lookupMimeType(imageFile.path) ?? 'image/jpeg';
    
    // Create form data
    final formData = FormData();
    
    // Add file to form data
    formData.files.add(MapEntry(
      'file',
      await MultipartFile.fromFile(
        imageFile.path,
        filename: imageFile.path.split('/').last,
        contentType: MediaType.parse(mimeType),
      ),
    ));
    
    // Add other fields
    formData.fields.add(MapEntry('userId', userId));
    if (clientId != null && clientId.isNotEmpty) {
      formData.fields.add(MapEntry('clientId', clientId));
    }
    
    log("Sending request to http://13.127.215.111:8000/search_employee");
    print("face url : ${'${EndPoint.faceBaseUrl}/search_employee'}");
    
    // Note the trailing slash in the URL to match your working example
    final response = await dio.post(
      '${EndPoint.faceBaseUrl}/search_employee',
      data: formData,
    );
    
    // Log everything about the response
    log("Response status code: ${response.statusCode}");
    log("Response headers: ${response.headers}");
    log("Response data: ${response.data}");
    
    if (response.data == null) {
      log("WARNING: Received null response data despite status code ${response.statusCode}");
      
      return {
        'success': response.statusCode! >= 200 && response.statusCode! < 300,
        'response': null,
        'statusCode': response.statusCode,
        'headers': response.headers.map,
      };
    }
    
    return {
      'success': response.statusCode! >= 200 && response.statusCode! < 300,
      'response': response.data,
      'statusCode': response.statusCode,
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