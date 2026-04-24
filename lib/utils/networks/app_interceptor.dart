import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';

import '../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../features/login/model/login_response.dart';
import '../constants/local_storage_key_strings.dart';
import '../logger_service.dart' show LoggerService;
import 'api_logger.dart';
import 'end_point.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' as get_x;

import '../dependency_locator.dart';
import 'network_service.dart';
import '../../features/profile/controller/profile_controller.dart';
import '../constants/app_colors.dart';
import '../themes/app_text_style.dart';
import '../navigation/app_routes.dart';

enum RefreshTokenStatus { active, expired, fail, pending }

enum ErrorCheckResults { end, retry, next, renewSession }

class AppInterceptor extends Interceptor {
  static bool _isHealthCheckInProgress = false;

  AppInterceptor(
    this._baseUrl, {
    this.skipUnauthorizedHandler = false,
  });

  final String _baseUrl;
  final bool skipUnauthorizedHandler;
  static bool _isSessionDialogShowing = false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.extra['skipUnauthorizedHandler'] = skipUnauthorizedHandler;
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    if (response.data is Map<String, dynamic>) {
      final data = response.data as Map<String, dynamic>;
      if (data['is_session_expired'] == true) {
        _showSessionExpiredDialog();
      }
    }
    return handler.next(response);
  }

  void _showSessionExpiredDialog() {
    if (_isSessionDialogShowing) return;
    _isSessionDialogShowing = true;

    final context = LocalStorageKeyStrings.appNavKey.currentContext;
    if (context == null) {
      logout();
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: AppColors.backgroundColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text(
            "Session Expired",
            style: AppTextStyle.largeHeader.copyWith(color: AppColors.white),
          ),
          content: Text(
            "Your session has expired. Please login again to continue.",
            style: AppTextStyle.mediumNormalText.copyWith(color: AppColors.white),
          ),
          actions: [
            ElevatedButton(
              onPressed: () async {
                LocalStorageKeyStrings.appNavKey.currentContext!.pop();
                await logout();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.parentBgColor,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                'Log Out',
                style: AppTextStyle.mediumNormalText
                    .copyWith(color: AppColors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response == null || 
        err.response?.statusCode == 502 || 
        err.response?.statusCode == 503) {
      _callHealthCheck();
    }

    if (err.response?.data is Map<String, dynamic>) {
      final data = err.response!.data as Map<String, dynamic>;
      if (data['is_session_expired'] == true) {
        _showSessionExpiredDialog();
        handler.reject(err);
        return;
      }
    }

    Response? response = err.response;
    final skipHandler =
        err.requestOptions.extra['skipUnauthorizedHandler'] as bool? ?? false;

    if (err.response?.statusCode == 401) {
      if (skipHandler) {
        handler.next(err);
        return;
      }

      String? newAccessToken;

      Map<String, dynamic> loginResp =
          GetStorage().read(LocalStorageKeyStrings.loginResp) ?? {};
      if (loginResp.isEmpty) {
        logout();
        return;
      }

      final loginResponse = LoginResponse.fromJson(loginResp);
      newAccessToken = await onRequireRefreshAccessToken(
          response, loginResponse.refreshToken ?? '');

      try {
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

  Future<String?> onRequireRefreshAccessToken(
      Response? response, String refreshToken) async {
    try {
      const refreshTokenUrl = EndPoint.refreshTokenUrl;
      GetStorage().remove(LocalStorageKeyStrings.refreshToken);
      Uri uri = Uri.https(_baseUrl, refreshTokenUrl);
      final resp = await Dio().postUri(uri, data: {
        'refresh_token': refreshToken,
      });
      final newRefreshToken = resp.data['refresh_token'];
      GetStorage().write(LocalStorageKeyStrings.refreshToken, newRefreshToken);
      final accessToken = resp.data['assess_token'];
      if (accessToken != null) {
        GetStorage().write(LocalStorageKeyStrings.accessToken, "$accessToken");
      }

      return accessToken;
    } catch (e, stack) {
      log('Error while refreshing token: $e\n$stack');
      return null;
    }
  }

  void _callHealthCheck() async {
    if (_isHealthCheckInProgress) {
      return;
    }

    _isHealthCheckInProgress = true;
    try {
      final response = await Dio().get(EndPoint.healthCheckUrl);
      
      if (response.statusCode == 502 || response.statusCode == 503) {
        _navigateToMaintenance();
      }
    } on DioException catch (e) {
      if (e.response == null || 
          e.response?.statusCode == 502 || 
          e.response?.statusCode == 503) {
        _navigateToMaintenance();
      }
    } catch (e) {
    } finally {
      _isHealthCheckInProgress = false;
    }
  }

  void _navigateToMaintenance() {
    final context = LocalStorageKeyStrings.appNavKey.currentContext;
    if (context != null) {
      final router = GoRouter.of(context);
      final currentUri = router.routeInformationProvider.value.uri;

      if (currentUri.path == AppRoutes.maintenance) {
        return;
      }

      context.push(AppRoutes.maintenance);
    }
  }
}


logout() async {
  LoggerService.log("logout unauthorize or session expired");
  try {
    if (get_x.Get.isRegistered<ProfileController>()) {
      final profileController = get_x.Get.find<ProfileController>();
      await profileController.handleLogoutWithAvailability();
    }
  } catch (e) {
    LoggerService.log("Failed to update availability during logout: $e");
  }


  try {
    String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId)?.toString();
    String? userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId)?.toString();
    
    if (clientId != null && userId != null) {
      final networkService = getIt<NetworkService>();
      await networkService.deleteRequest(
        '/auth/api/firebase-tokens/client/$clientId/user/$userId',
        queryParameters: {
          'platform': 'app',
          'app_id': EndPoint.appId.toString(),
        },
      );
      LoggerService.log("Firebase token api deleted successfully for user: $userId");
    }
  } catch (e) {
    LoggerService.log("Error during logout api calls: $e");
  }

  try {
    await FirebaseMessaging.instance.deleteToken();
    LoggerService.log("Firebase messaging token deleted locally");
  } catch (e) {
    LoggerService.log("Error deleting Firebase token locally: $e");
  }

  await GetStorage().erase();
  get_x.Get.delete<BottomNavBarController>(force: true);
  get_x.Get.deleteAll(force: true);
  LocalStorageKeyStrings.appNavKey.currentContext!.go('/splash');
  await get_x.Get.deleteAll(force: true);

  final context = LocalStorageKeyStrings.appNavKey.currentContext;
  if (context != null) {
    context.go('/');
  }
  AppInterceptor._isSessionDialogShowing = false;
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