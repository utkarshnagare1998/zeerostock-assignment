import 'dart:io';
import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http_parser/http_parser.dart' as http_parser;
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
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
  }) async {
    _dio.interceptors.addAll(
      {Logging(_dio), appInterceptor},
    );
    Uri endpoint = Uri.https(baseUrl ?? _baseUrl, url, queryParameters);
    Uri.decodeQueryComponent(endpoint.toString());
    Response response = await _dio.getUri(endpoint);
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

  Future<dynamic> postFileRequest(
    String url, {
    String? baseUrl,
    required String filePath,
    Function(double progress)? onProgress,
    Map<String, dynamic>? extraBody,
  }) async {
    try {
      // Create a separate Dio instance for file uploads to avoid interceptor conflicts
      final uploadDio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 60),
      ));
      
      final file = File(filePath);
      if (!file.existsSync()) {
        throw Exception("File does not exist");
      }

      // Get access token
      String accessToken = GetStorage().read(LocalStorageKeyStrings.accessToken) ?? '';
      if (accessToken.isEmpty) {
        throw Exception("Access token not found");
      }

      // Get proper filename and content type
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

      // Build the full URL as string
      final fullUrl = 'https://${baseUrl ?? _baseUrl}$url';

      Response response = await uploadDio.post(
        fullUrl,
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
      if (e is DioException) {
      }
      rethrow;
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