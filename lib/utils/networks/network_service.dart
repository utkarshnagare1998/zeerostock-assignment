import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import '../constants/local_storage_key_strings.dart';
import '../dependency_locator.dart';
import 'app_interceptor.dart';
import 'end_point.dart';

class NetworkService {
  NetworkService() {
    _dio = Dio(
      _getOptions(),
    )..interceptors.addAll({appInterceptor});
  }
  AppInterceptor appInterceptor = getIt();
  late Dio _dio;
  final String _platform = kIsWeb ? "web" : (Platform.isAndroid ? 'Android' : 'IOS');
  final String _baseUrl =  EndPoint.appBaseUrl;


  void updateAuthToken(String token) {
    // Update authorization header with new token
    _dio.options.headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
  }
  
  BaseOptions _getOptions() => BaseOptions(
        headers: _getHeaders(),
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 60),
      );

  Map<String, String?> _getHeaders() {
    String? apiKey = '';

    Map<String, String?> headers = {
      HttpHeaders.contentTypeHeader: 'application/json',
      HttpHeaders.userAgentHeader: 'dio',
      // 'api-key': apiKey,
      // 'platform': _platform,
    };

    String accessToken = GetStorage().read(LocalStorageKeyStrings.accessToken) ?? '';

    if (accessToken.isNotEmpty) {
      headers[HttpHeaders.authorizationHeader] = 'Bearer $accessToken';
    } 

    return headers;
  }

  Future<dynamic> getRequest(
    String url, {
    String? baseUrl,
    Map<String, dynamic>? queryParameters,
  }) async {
    _dio.interceptors.addAll(
      {Logging(_dio), appInterceptor},
    );
    Uri endpoint = Uri.https(baseUrl ?? _baseUrl, url, queryParameters);
    Uri.decodeQueryComponent(endpoint.toString());
    Response response = await _dio.getUri(endpoint);
    // Logging(_dio);
    return response.data;
  }

  Future<dynamic> postRequest(
    String url, {
    Map<String, dynamic>? body,
    String? baseUrl,
  }) async {
    _dio.interceptors.addAll(
      {Logging(_dio), appInterceptor},
    );
    Uri endpoint = Uri.https(
      baseUrl ?? _baseUrl,
      url,
    );

    Response response = await _dio.postUri(endpoint, data: body ?? {});

    if (response.data?.isNotEmpty ?? false) {
      return response.data;
    }

    return null;
  }

 // Updated postFileRequest method with proper headers
Future<dynamic> postFileRequest(
  String url, {
  String? baseUrl,
  required String filePath,
  Function(double progress)? onProgress,
  Map<String, dynamic>? extraBody,
}) async {
  try {
    _dio.interceptors.addAll(
      {Logging(_dio), appInterceptor},
    );
    
    final file = File(filePath);
    if (!file.existsSync()) {
      throw Exception("File does not exist");
    }
    
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: file.uri.pathSegments.last),
    });
    
    if (extraBody != null) {
      formData.fields.addAll(
        extraBody.entries.map((entry) => MapEntry(entry.key, entry.value.toString())),
      );
    }
    
    // Get authorization token
    String accessToken = GetStorage().read(LocalStorageKeyStrings.accessToken) ?? '';
    String authHeader = accessToken.isNotEmpty ? 'Bearer $accessToken' : '';
    
    // Important: Create Dio options with the exact headers from the curl command
    final options = Options(
      headers: {
        'user-agent': 'dio',
        'accept-encoding': 'gzip',
        HttpHeaders.contentTypeHeader: 'multipart/form-data',
        if (authHeader.isNotEmpty) HttpHeaders.authorizationHeader: authHeader,
        'host': baseUrl ?? _baseUrl,
      },
    );
    
    // Create URL with proper HTTP protocol - no trailing slash
    final String fullUrl = 'http://${baseUrl ?? _baseUrl}/$url';
    
    // Log request for debugging
    debugPrint('Making file POST request to: $fullUrl');
    debugPrint('Headers: ${options.headers}');
    
    // Make the request
    Response response = await _dio.post(
      fullUrl,
      data: formData,
      options: options,
      onSendProgress: onProgress != null
          ? (sent, total) {
              if (total != -1) {
                onProgress(sent / total);
              }
            }
          : null,
    );
    
    debugPrint('Response status code: ${response.statusCode}');
    
    if (response.data != null) {
      return response.data;
    }
    
    return null;
  } on DioException catch (e) {
    debugPrint('DioError in file upload: ${e.message}');
    debugPrint('DioError details: ${e.toString()}');
    debugPrint('Status code: ${e.response?.statusCode}');
    
    // Return error response if available
    if (e.response?.data != null) {
      return e.response?.data;
    }
    
    // Return structured error information
    return {
      'error': e.message ?? 'Network error occurred',
      'statusCode': e.response?.statusCode,
    };
  } catch (e) {
    debugPrint('Error in file upload: $e');
    return {
      'error': e.toString(),
    };
  }
}

  Future<dynamic> putRequest(
    String url, {
    Map<String, dynamic>? body,
  }) async {
    _dio.interceptors.addAll(
      {Logging(_dio), appInterceptor},
    );
    Uri endpoint = Uri.https(_baseUrl, url);
    Response response = await _dio.putUri(endpoint, data: body ?? {});

    return response.data;
  }

  Future<dynamic> deleteRequest(String url) async {
    _dio.interceptors.addAll(
      {Logging(_dio), appInterceptor},
    );
    Uri endpoint = Uri.https(_baseUrl, url);
    Response response = await _dio.deleteUri(endpoint);
    return response.data;
  }
}
