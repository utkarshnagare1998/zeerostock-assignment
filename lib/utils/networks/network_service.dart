import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
// ignore: depend_on_referenced_packages
import 'package:http_parser/http_parser.dart' as http_parser;
import '../extension/sized_box_extension.dart';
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
  final String _baseUrl = EndPoint.appBaseUrl;

  void updateAuthToken(String token) {
    _dio.options.headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
  }
  
  BaseOptions _getOptions() => BaseOptions(
        headers: _getHeaders(),
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 60),
      );

  Map<String, String?> _getHeaders() {
    Map<String, String?> headers = {
      HttpHeaders.contentTypeHeader: 'application/json',
      HttpHeaders.userAgentHeader: 'dio',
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
    bool unauthorizedFallback = false,
  }) async {
    try {
      final dioInstance = _createDioInstance(unauthorizedFallback);
      Uri endpoint = Uri.https(baseUrl ?? _baseUrl, url, queryParameters);
      Uri.decodeQueryComponent(endpoint.toString());
      Response response = await dioInstance.getUri(endpoint);
      return response.data;
    } catch (e) {
      _handleDioError(e, unauthorizedFallback);
    }
  }

  Future<List<int>?> getPdfRequest(
    String url, {
    String? baseUrl,
    Map<String, dynamic>? queryParameters,
    bool unauthorizedFallback = false,
  }) async {
    final dioInstance = _createDioInstance(unauthorizedFallback);
    Uri endpoint = Uri.https(baseUrl ?? _baseUrl, url, queryParameters);
    Uri.decodeQueryComponent(endpoint.toString());
    Response response = await dioInstance.getUri(
      endpoint,
      options: Options(
        responseType: ResponseType.bytes,
        validateStatus: (status) => status != null && status < 500,
      ),
    );
    if (response.statusCode == 200 && response.data != null) {
      return response.data as List<int>;
    }
    return null;
  }

  Future<dynamic> postRequest(
    String url, {
    Map<String, dynamic>? body,
    String? baseUrl,
    bool unauthorizedFallback = false,
  }) async {
    try {
      final dioInstance = _createDioInstance(unauthorizedFallback);
      Uri endpoint = Uri.https(
        baseUrl ?? _baseUrl,
        url,
      );
      Response response = await dioInstance.postUri(endpoint, data: body ?? {});
      if (response.data?.isNotEmpty ?? false) {
        return response.data;
      }
      return null;
    } catch (e) {
      _handleDioError(e, unauthorizedFallback);
    }
  }
Future<dynamic> postFormDataRequest(
  String url, {
  String? baseUrl,
  required Map<String, dynamic> data,
  File? imageFile,
  bool unauthorizedFallback = false,
}) async {
  try {
    final uploadDio = Dio(BaseOptions(
      baseUrl: 'https://${baseUrl ?? _baseUrl}',
      connectTimeout: const Duration(seconds: 120), 
      receiveTimeout: const Duration(seconds: 120),
      sendTimeout: const Duration(seconds: 120),
    ));
    
    if (!unauthorizedFallback) {
      uploadDio.interceptors.add(appInterceptor);
    }

    String accessToken = GetStorage().read(LocalStorageKeyStrings.accessToken) ?? '';
    if (accessToken.isEmpty) {
      throw Exception("Access token not found");
    }

    final formData = FormData();
    
    formData.fields.add(MapEntry('data', jsonEncode(data)));
    
    if (imageFile != null && imageFile.existsSync()) {
      final fileName = imageFile.path.split('/').last;
      
      String contentType = 'image/jpeg'; 
      if (fileName.toLowerCase().endsWith('.png')) {
        contentType = 'image/png';
      } else if (fileName.toLowerCase().endsWith('.jpg') || 
                 fileName.toLowerCase().endsWith('.jpeg')) {
        contentType = 'image/jpeg';
      }
      
      formData.files.add(MapEntry(
        'image',
        await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
          contentType: http_parser.MediaType.parse(contentType),
        ),
      ));
      
    }


    Response response = await uploadDio.post(
      url,
      data: formData,
      options: Options(
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Accept': '*/*',
          'Accept-Language': 'en-US,en;q=0.9',
        },
        validateStatus: (status) => status != null && status < 500,
        followRedirects: false,
      ),
      onSendProgress: (sent, total) {
        if (total > 0) {
          final progress = (sent / total * 100).toStringAsFixed(0);
        }
      },
    );

    if (response.statusCode == null || response.statusCode! < 200 || response.statusCode! >= 300) {
      String errorMsg = 'Request failed with status ${response.statusCode}';
      
      if (response.data is Map) {
        errorMsg = response.data['message'] ??
                   response.data['error'] ??
                   response.data['detail'] ??
                   errorMsg;
      } else if (response.data is String) {
        errorMsg = response.data;
      }
      
      throw Exception(errorMsg);
    }

    if (response.data is Map) {
      final map = response.data as Map<String, dynamic>;
      if (map['success'] == false || (map['error'] != null && map['error'].toString().isNotEmpty)) {
        final errorMsg = map['message'] ?? map['error'] ?? 'Request failed';
        throw Exception(errorMsg);
      }
    }

    return response.data;

  } catch (e) {
     _handleDioError(e, unauthorizedFallback);
  }
}

  Future<dynamic> postFileRequest(
    String url, {
    String? baseUrl,
    required String filePath,
    Function(double progress)? onProgress,
    Map<String, dynamic>? extraBody,
    bool unauthorizedFallback = false,
  }) async {
    try {
      final uploadDio = Dio(BaseOptions(
        baseUrl: 'https://${baseUrl ?? _baseUrl}',
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 60),
      ));
      if (!unauthorizedFallback) {
        uploadDio.interceptors.add(appInterceptor);
      }
      
      uploadDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.data is FormData) {
            } else {
            }
            
            handler.next(options);
          },
          onResponse: (response, handler) {
            handler.next(response);
          },
          onError: (error, handler) {
            handler.next(error);
          },
        ),
      );
      
      final file = File(filePath);
      if (!file.existsSync()) {
        throw Exception("File does not exist");
      }

      String accessToken = GetStorage().read(LocalStorageKeyStrings.accessToken) ?? '';
      if (accessToken.isEmpty) {
        throw Exception("Access token not found");
      }

      final fileName = file.path.split('/').last;
      final contentType = fileName.getContentType();
      
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          filePath, 
          filename: fileName,
          contentType: http_parser.MediaType.parse(contentType),
        ),
      });
      if (extraBody != null) {
        formData.fields.addAll(
          extraBody.entries.map((entry) => MapEntry(entry.key, entry.value.toString())),
        );
      }

      Response response = await uploadDio.post(
        url,
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
            'Accept': '*/*',
            'Accept-Language': 'en-US,en;q=0.9',
          },
          validateStatus: (status) => status != null && status < 500,
        ),
        onSendProgress: onProgress != null 
          ? (sent, total) {
              if (total > 0) {
                onProgress(sent / total);
              }
            }
          : null,
      );

      if (response.data?.isNotEmpty ?? false) {
        return response.data;
      }

      return null;
    } catch (e) {
       _handleDioError(e, unauthorizedFallback);
    }
  }
  Future<dynamic> putRequest(
    String url, {
    Map<String, dynamic>? body,
    bool unauthorizedFallback = false,
  }) async {
    try {
      final dioInstance = _createDioInstance(unauthorizedFallback);
      Uri endpoint = Uri.https(_baseUrl, url);
      Response response = await dioInstance.putUri(endpoint, data: body ?? {});
      return response.data;
    } catch (e) {
       _handleDioError(e, unauthorizedFallback);
    }
  }

  Future<dynamic> deleteRequest(
    String url, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool unauthorizedFallback = false,
  }) async {
    final dioInstance = _createDioInstance(unauthorizedFallback);
    Uri endpoint = Uri.https(_baseUrl, url, queryParameters);
    Response response = await dioInstance.deleteUri(endpoint, data: body ?? {});
    return response.data;
  }

  Dio _createDioInstance(bool unauthorizedFallback) {
    final dioInstance = Dio(_getOptions());
    dioInstance.interceptors.add(Logging(dioInstance));
    if (!unauthorizedFallback) {
      dioInstance.interceptors.add(appInterceptor);
    }
    return dioInstance;
  }

  void _handleDioError(dynamic e, bool unauthorizedFallback) {
    if (e is DioException) {
      if (e.response?.statusCode == 401 && unauthorizedFallback) {
      }

      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionTimeout ||
          e.response == null) {
        throw Exception('Network error occurred');
      }

      String errorMsg = 'Network error occurred';
      if (e.response?.data is Map) {
        final data = e.response!.data;
        if (data['captchaRequired'] == true || 
            (data['error']?.toString().toLowerCase().contains('captcha') ?? false) ||
            (data['message']?.toString().toLowerCase().contains('captcha') ?? false)) {
          throw e;
         }
        
        errorMsg = data['message'] ??
            data['error'] ??
            data['detail'] ??
            errorMsg;
      } else if (e.response?.data is String) {
        errorMsg = e.response!.data;
      } else if (e.message != null) {
        errorMsg = 'Network error occurred';
      }

      throw Exception(errorMsg);
    }

  }
}
