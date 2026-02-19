import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/networks/app_interceptor.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/mic/download_utility.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/profile_data_saver_helper.dart';
import '../model/admission_details_response_model.dart';
import '../model/get_all_users_response_model.dart';
import '../model/get_my_own_approval_resignation_request_model.dart';
import '../model/get_resignation_request_model.dart';
import '../model/profile_user_model.dart';
import '../model/resignation_configuration_model.dart';
import '../model/resignation_request_detail_model.dart';
import '../model/workflow_trigger_model.dart';
import '../../dashboard/model/attendance_response_model.dart';

abstract class IProfileRepo {
  Future<ProfileUserModel?> getProfileUserData({String? clientId});
  Future<AdmissionDetailsResponseModel?> getAdmissionUserData(
      {String? clientId, String? userId});
  Future<void> updateProfileUserData(
      Map<String, dynamic> data, String uuid, String clientId);
  Future<Map<String, dynamic>?> removeProfilePhoto(
      Map<String, dynamic> data, String uuid, String clientId);
  Future<bool> userAvailability(
      String clientId, String userId, Map<String, dynamic> payload);
  Future<ResignationConfigurationModel?> getResignationConfiguration(
      {int page, int limit, String type});
  Future<Map<String, dynamic>> submitResignationRequest(
      Map<String, dynamic> payload);
  Future<GetResignationRequestModel?> getResignationRequests(
      {int page, int limit});
  Future<bool> updateResignationRequest(
      String resignationId, Map<String, dynamic> payload);
  Future<List<int>?> getResignationLetterPdfUrl({
    required String clientId,
    required String resignationId,
  });
  Future<bool> downloadResignationLetter({
    required String clientId,
    required String resignationId,
  });
  Future<GetMyOwnApprovalResignationRequestModel?>
      getMyOwnApprovalResignationRequests({int page = 1, int limit = 10});
  Future<ResignationRequestDetailsModel?> getResignationRequestDetails(
      String clientId, String resignationRequestId);
  Future<WorkflowTriggerModel?> getResignationWorkflowTriggerData(
      {required String clientId, required String triggerId});
  Future<dynamic> approveResignationWorkflowTriggerRequest(
      {required String clientId,
      required String approverId,
      Map<String, dynamic>? data});
  Future<ResignationConfigurationModel?> getConfiguration(
      {int page = 1, int limit = 10});

  Future<bool> getConfigurationValue(String subType);
  Future<GetAllUsersResponseModel?> getHierarchyUsers(
      {required String clientId,
      int page = 1,
      int limit = 100,
      Map<String, dynamic>? data});
Future<Map<String, dynamic>> updateUserAttendance(
    Map<String, dynamic> data, String clientId);
      Future<AttendenaceResponseModel?> getUserAttendance(Map<String, dynamic> data);
}

class ProfileRepo implements IProfileRepo {
  static final ProfileRepo _instance = ProfileRepo._internal();
  ProfileRepo._internal();
  factory ProfileRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();
  final ProfileDataSaverHelper _dataSaver = ProfileDataSaverHelper();

  @override
  Future<ProfileUserModel?> getProfileUserData({String? clientId}) async {
    String userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
    String id = clientId ?? GetStorage().read(LocalStorageKeyStrings.clientId).toString();

    try {
      LoggerService.log("Fetching profile data for user ID: $userId");

      final response = await _service.getRequest(
        "${EndPoint.profileUserUrl}client/$id/user/$userId",
      );

      LoggerService.log("Got response from API");

      if (response == null || response['user'] == null) {
        LoggerService.log("Invalid response structure - missing user data");
        return null;
      }

      Map<String, dynamic> userData = response['user'];

      final String userStatus = userData['status'].toString().trim() ?? "";

      if (userStatus.toLowerCase() == "inactive") {
        ToastServices.error("Error !","User is inactive — logging out...");
        logout();
        return null;
      }

      _dataSaver.saveAllProfileData(userData);

      LoggerService.log("Profile data processed successfully");

      return ProfileUserModel.fromJson(response);

    } catch (e) {
      LoggerService.log("Error in getProfileUserData: $e");
      return null;
    }
  }

  @override
  Future<AdmissionDetailsResponseModel?> getAdmissionUserData({String? clientId, String? userId}) async {
    try {
      String id = clientId ??
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      String userIds = userId ??
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();

      Map<String, dynamic> data = {"user_id": userIds, "client_id": id};

      // Print for debugging
      LoggerService.log("Fetching admission data with params: $data");
      LoggerService.log("Endpoint URL: ${EndPoint.admissionDetailsUrl}");

      try {
        final response = await _service.getRequest(
            "${EndPoint.admissionDetailsUrl}$id/getaddmissionbyuserid",
            queryParameters: data);

        LoggerService.log("API Response: $response");

        // Check if the response contains the admission data before storing
        if (response != null &&
            response['success'] == true &&
            response['admission'] != null) {
          
          final admissionData = response['admission'];

          _dataSaver.saveAdmissionDetails(admissionData);

          return AdmissionDetailsResponseModel.fromJson(response);
        } else {
          LoggerService.log("Failed to get valid admission data from response: $response");
          return null;
        }
      } on DioException catch (dioError) {
        LoggerService.log("DioException in API call: ${dioError.message}");
        LoggerService.log("Status code: ${dioError.response?.statusCode}");
        LoggerService.log("Response data: ${dioError.response?.data}");

        // Error handling suggestions:
        if (dioError.response?.statusCode == 404) {
          LoggerService.log("SOLUTION: Verify that the endpoint URL is correct. Check for typos in endpoint name");
        }

        return null;
      }
    } catch (e) {
      LoggerService.log("Error in getAdmissionUserData: $e");
      return null;
    }
  }

  @override
  Future<void> updateProfileUserData(
      Map<String, dynamic> data, String uuid, String clientId) async {
    try {
      final response = await _service.putRequest(
          "${EndPoint.profileUserUrl}client/$clientId/users/$uuid",
          body: data);
      LoggerService.log(
          "Profile update response: ${response.toString().substring(0, 100)}...");
    } catch (e) {
      LoggerService.log("Error updating profile data: $e");
    }
  }

  @override
  Future<bool> userAvailability(
      String clientId, String userId, Map<String, dynamic> payload) async {
    try {
      final response = await _service.putRequest(
        "${EndPoint.profileUserUrl}client/$clientId/user/$userId/update-availability",
        body: payload,
      );

      if (response != null) {
        return true;
      }
      return false;
    } catch (e) {
      LoggerService.log("Error updating user availability: $e");
      return false;
    }
  }

  @override
  Future<ResignationConfigurationModel?> getResignationConfiguration(
      {int page = 1,
      int limit = 10,
      String type = 'resignation_configuration'}) async {
    try {
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();

      final Map<String, dynamic> queryParams = {
        "page": page.toString(),
        "limit": limit.toString(),
        "type": type,
      };

      final response = await _service.getRequest(
        "${EndPoint.getConfigurationUrl}$clientId",
        queryParameters: queryParams,
      );

      if (response != null) {
        return ResignationConfigurationModel.fromJson(response);
      }
      return null;
    } catch (e) {
      LoggerService.log("Error getResignationConfiguration: $e");
      return null;
    }
  }

  @override
  Future<ResignationConfigurationModel?> getConfiguration(
      {int page = 1, int limit = 10}) async {
    try {
      final clientIdValue = GetStorage().read(LocalStorageKeyStrings.clientId);

      if (clientIdValue == null) {
        LoggerService.log(" Client ID is null - cannot fetch configuration");
        return null;
      }

      final String clientId = clientIdValue.toString();

      final Map<String, dynamic> queryParams = {
        "page": page.toString(),
        "limit": limit.toString(),
      };

      final response = await _service.getRequest(
        "${EndPoint.getConfigurationUrl}$clientId",
        queryParameters: queryParams,
      );

      if (response != null) {
        return ResignationConfigurationModel.fromJson(response);
      }
      return null;
    } catch (e, stackTrace) {
      return null;
    }
  }


  @override
  Future<Map<String, dynamic>> submitResignationRequest(
      Map<String, dynamic> payload) async {
    try {
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();

      final response = await _service.postRequest(
        "/auth/api/users/client/$clientId/resignation-request",
        body: payload,
      );

      return {
        'success': true,
        'message': response['message'] ?? 'Resignation submitted successfully',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message':
            e.response?.data?['message'] ?? 'Failed to submit resignation',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Something went wrong',
      };
    }
  }

  @override
  Future<GetResignationRequestModel?> getResignationRequests(
      {int page = 1, int limit = 10}) async {
    try {
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();

      final Map<String, dynamic> queryParams = {
        "page": page.toString(),
        "limit": limit.toString(),
      };

      final response = await _service.getRequest(
        "/auth/api/users/client/$clientId/resignation-request",
        queryParameters: queryParams,
      );

      if (response != null) {
        return GetResignationRequestModel.fromJson(response);
      }
      return null;
    } catch (e) {
      LoggerService.log("Error getResignationRequests: $e");
      return null;
    }
  }

  @override
  Future<bool> updateResignationRequest(
      String resignationId, Map<String, dynamic> payload) async {
    try {
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      final response = await _service.putRequest(
        "/auth/api/users/client/$clientId/resignation-request/$resignationId",
        body: payload,
      );
      if (response != null) {
        return true;
      }
      return false;
    } catch (e) {
      LoggerService.log("Error updateResignationRequest: $e");
      return false;
    }
  }

  @override
  Future<List<int>?> getResignationLetterPdfUrl({
    required String clientId,
    required String resignationId,
  }) async {
    try {
      final url = '/auth/api/users/client/$clientId/resignation-letter';

      final queryParams = {
        'admission_id': resignationId,
        'template_type': 'resignation_letter',
        'type': 'resignation_letter',
        'client_id': clientId,
      };

      final bytes =
          await _service.getPdfRequest(url, queryParameters: queryParams);

      return bytes;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> downloadResignationLetter({
    required String clientId,
    required String resignationId,
  }) async {
    try {
      final formatter = DateFormat('dd-MM-yyyy_HHmmss');
      final formattedDate = formatter.format(DateTime.now());
      final filename = 'resignation_letter_$formattedDate.pdf';

      final url = '/auth/api/users/client/$clientId/resignation-letter';

      final queryParams = {
        'admission_id': resignationId,
        'template_type': 'resignation_letter',
        'type': 'resignation_letter',
        'client_id': clientId,
      };

      final bytes =
          await _service.getPdfRequest(url, queryParameters: queryParams);

      if (bytes != null && bytes.isNotEmpty) {
        final tempFile = File('${Directory.systemTemp.path}/$filename');
        await tempFile.writeAsBytes(bytes);

        await DownloadUtility.downloadFile(
          url: tempFile.path,
          filename: filename,
        );
        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<GetMyOwnApprovalResignationRequestModel?>
      getMyOwnApprovalResignationRequests(
          {int page = 1, int limit = 10}) async {
    try {
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();

      final Map<String, dynamic> queryParams = {
        "page": page.toString(),
        "limit": limit.toString(),
      };

      final response = await _service.getRequest(
        "/auth/api/users/client/$clientId/myown-approval",
        queryParameters: queryParams,
      );

      if (response != null) {
        return GetMyOwnApprovalResignationRequestModel.fromJson(response);
      }
      return null;
    } catch (e) {
      LoggerService.log("Error getResignationRequests: $e");
      return null;
    }
  }

  @override
  Future<ResignationRequestDetailsModel?> getResignationRequestDetails(
      String clientId, String resignationRequestId) async {
    try {
      final response = await _service.getRequest(
        "/auth/api/users/client/$clientId/resignation-request/$resignationRequestId",
      );

      if (response != null) {
        return ResignationRequestDetailsModel.fromJson(response);
      }
      return null;
    } catch (e) {
      LoggerService.log("Error getResignationRequests: $e");
      return null;
    }
  }

  @override
  Future<WorkflowTriggerModel?> getResignationWorkflowTriggerData(
      {required String clientId, required String triggerId}) async {
    try {
      final response = await _service.getRequest(
        "/auth/api/workflow-trigger/client/$clientId/trigger/$triggerId",
      );
      return WorkflowTriggerModel.fromJson(response);
    } catch (e) {
      LoggerService.log("Error getResignationWorkflowTriggerData: $e");
      return null;
    }
  }

  @override
  Future<dynamic> approveResignationWorkflowTriggerRequest(
      {required String clientId,
      required String approverId,
      Map<String, dynamic>? data}) async {
    try {
      final response = await _service.putRequest(
          "/auth/api/workflow-trigger/client/$clientId/approver/$approverId",
          body: data);
      return response;
    } catch (e) {
      LoggerService.log("Error approveResignationWorkflowTriggerRequest: $e");
      return null;
    }
  }

  @override
  Future<bool> getConfigurationValue(String subType) async {
    try {
      final clientIdValue = GetStorage().read(LocalStorageKeyStrings.clientId);

      if (clientIdValue == null) {
        LoggerService.log(" Client ID is null - cannot fetch configuration for $subType");
        return false;
      }

      final String clientId = clientIdValue.toString();

      final Map<String, dynamic> queryParams = {
        "page": "1",
        "limit": "100",
      };

      final response = await _service.getRequest(
        "${EndPoint.getConfigurationUrl}$clientId",
        queryParameters: queryParams,
      );

      if (response != null && response['data'] != null) {
        final List<dynamic> configData = response['data'];

        try {
          final config = configData.firstWhere(
            (element) => element['sub_type'] == subType,
          );

          final String value = config['value']?.toString().toLowerCase().trim() ?? 'false';
          final bool result = value == 'true' || value == '1';
          return result;
          
        } catch (e) {
          return false;
        }
      } else {
        return false;
      }
    } catch (e, stackTrace) {
      LoggerService.log("Stack trace: $stackTrace");
      return false;
    }
  }

  @override
  Future<GetAllUsersResponseModel?> getHierarchyUsers(
      {required String clientId,
      int page = 1,
      int limit = 20,
      Map<String, dynamic>? data}) async {
    try {
      final response = await _service.getRequest(
          "/auth/api/attendance/client/$clientId/hierarchy-attendance",
          queryParameters: data);
      return GetAllUsersResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
Future<Map<String, dynamic>> updateUserAttendance(
    Map<String, dynamic> data, String clientId) async {
  try {
    final response = await _service.postRequest(
      "/auth/api/attendance/client/$clientId/mark-attendance",
      body: data,
    );
        return {
      'success': true,
      'message': (response != null && response['message'] != null)
          ? response['message']
          : 'Attendance saved successfully',
      'data': response,
    };
  } on DioException catch (e) {
    final errorMessage = e.response?.data['error'] ?? 
                        e.response?.data['message'] ?? 
                        'Something went wrong';
    LoggerService.error("API Error: $errorMessage");
    
    return {
      'success': false,
      'error': errorMessage,
    };
  } catch (e) {
    LoggerService.error("Unexpected Error: $e");
    return {
      'success': false,
      'error': 'Failed to update Attendance',
    };
  }
}

  @override
  Future<AttendenaceResponseModel?> getUserAttendance(Map<String, dynamic> data) async {
    try {
      final response = await _service.getRequest(
        EndPoint.attendanceGetUrl,
        queryParameters: data,
        baseUrl: EndPoint.appBaseUrl,
      );
      return AttendenaceResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }
  
  @override
  Future<Map<String, dynamic>?> removeProfilePhoto(
      Map<String, dynamic> data, String uuid, String clientId) async {
    try {
      final response = await _service.putRequest(
          "${EndPoint.profileUserUrl}client/$clientId/users/$uuid",
          body: data);
      return response is Map<String, dynamic> ? response : null;
    } catch (e) {
      LoggerService.log("Error removing profile photo: $e");
      return null;
    }
  }
  
}

