import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';

import '../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../features/login/model/login_response.dart';
import '../auth_storage_helper.dart';
import '../constants/local_storage_key_strings.dart';
import 'api_logger.dart';
import 'end_point.dart';
import 'package:get/get.dart' as get_x;

enum RefreshTokenStatus { active, expired, fail, pending }

enum ErrorCheckResults { end, retry, next, renewSession }

class AppInterceptor extends Interceptor {
  AppInterceptor(
    this._baseUrl, {
    this.skipUnauthorizedHandler = false,
  });

  final String _baseUrl;
  final bool skipUnauthorizedHandler;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // You can add the skipUnauthorizedHandler flag to request options
    // so it can be accessed in other interceptor methods
    options.extra['skipUnauthorizedHandler'] = skipUnauthorizedHandler;
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    return handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    Response? response = err.response;
    
    // Check if we should skip unauthorized handling
    final skipHandler = err.requestOptions.extra['skipUnauthorizedHandler'] as bool? ?? false;
    
    if (err.response?.statusCode == 401) {
      // If skipUnauthorizedHandler is true, don't perform logout
      if (skipHandler) {
        handler.next(err);
        return;
      }

      String? newAccessToken;

      // Fetch login response from storage
      Map<String, dynamic> loginResp = GetStorage().read(LocalStorageKeyStrings.loginResp)??{};
      if (loginResp.isEmpty) {
        logout();
        return;
      }

    final loginResponse = LoginResponse.fromJson(loginResp);
    //   final loginTime = DateTime.parse(loginResponse.expiresIn.toString() ?? '${DateTime.now()}');
    //   final refreshExpiresIn = loginResponse.response?.refreshExpiresIn ?? 0;

    //   // Check if refresh token is expired
    //   if (DateTime.now().difference(loginTime).inMinutes > refreshExpiresIn) {
    //     logout();
    //     return;
    //   }

      newAccessToken = await onRequireRefreshAccessToken(response, loginResponse.refreshToken ?? '');

      try {
        // Prepare refreshed request
        final requestOptions = err.response!.requestOptions;
        requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';

        final dioRefresh = Dio(
          BaseOptions(
            baseUrl: requestOptions.baseUrl,
            headers: <String, String>{'accept': 'application/json'},
          ),
        );

        final response = await dioRefresh.request<dynamic>(
          requestOptions.path,
          data: requestOptions.data,
          queryParameters: requestOptions.queryParameters,
          options: Options(
            method: requestOptions.method,
            headers: requestOptions.headers,
          ),
        );

        return handler.resolve(response);
      } on DioException catch (e) {
        if (e.response?.statusCode == 401) {
          logout();
        }
      }
    }

    handler.next(err);
  }

  Future<String?> onRequireRefreshAccessToken(Response? response, String refreshToken) async {
    try {
      String? accessToken;
      const refreshTokenUrl = EndPoint.refreshTokenUrl;
      Uri uri = Uri.https(_baseUrl, refreshTokenUrl);
      final resp = await Dio().postUri(uri, data: {'refresh_token': refreshToken});
      final LoginResponse loginResponse = LoginResponse.fromJson(resp.data);
      AuthStorageHelper.saveTokenPreferences(loginResponse);
      accessToken = loginResponse.accessToken;
      return accessToken;
    } catch (e) {
      log('$e');
    }
    return '';
  }
}

logout() async {
  log("logout unauthorize");
  await GetStorage().erase();
  get_x.Get.delete<BottomNavBarController>(force: true);  
  LocalStorageKeyStrings.appNavKey.currentContext!.go('/');
}

class Logging extends Interceptor {
  final Dio dio;

  Logging(this.dio);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    ApiLogger.logDioRequest(options);
    return super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    ApiLogger.logDioResponse(response);
    return super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    ApiLogger.logDioError(err);
    return super.onError(err, handler);
  }
}