import 'dart:io';

import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../asset_managment/model/get_manager_id_model.dart';
import '../model/get_count_response_model.dart';
import '../model/get_manager_response_model.dart' hide Datum;
import '../model/hybrid_request_data_model.dart' hide Datum;
import '../model/leave_master_model.dart';
import '../model/get_leave_request_details_model.dart';
import '../model/leave_request_response_model.dart';
import '../model/regularization_response_model.dart';
import '../model/compensatory_off_response_model.dart';
import '../model/update_leave_request_model.dart';
import '../model/get_hybrid_requests_model.dart' hide Datum;
import '../model/invalid_attendance_response_model.dart';
import '../model/get_cancel_outdoor_requests_model.dart';
import '../model/get_outdoor_duty_requests_model.dart';

abstract class ILeaveRepo {
  Future<LeaveMasterResponseModel?> getLeaveData({required Map<String, dynamic> data});
  Future<LeaveRequestResponseModel?> getLeaveRequest({required Map<String, dynamic> data,required String clientId});
  Future<dynamic> applyLeave({required Map<String, dynamic> data, required String clientId});
  Future<GetManagerResponseModel?> getManagerResponse();
  Future<LeaveCountResponseModel?> getLeaveRequestCount(
      {required Map<String, dynamic> data,required String clientId});
  Future<bool> updateLeaveStatus(
      {required Map<String, dynamic> data, required String leaveId});
  Future<RegularizationResponseModel?> getRegularizationData(
      {required Map<String, dynamic> data});
  Future<CompensatoryOffResponseModel?> getCompensatoryOffData(
      {required Map<String, dynamic> data});
  Future<GetHybridRequestsModel?> getHybridRequestsData(
      {required Map<String, dynamic> data});
  Future<dynamic> submitHybridWorkRequest(
      {required Map<String, dynamic> data, required String clientId});
  Future<dynamic> updateHybridWorkRequest(
      {required Map<String, dynamic> data, required String clientId, required String id});
  Future<dynamic> deleteHybridWorkRequest(
      {required String clientId, required String id});
  Future<HybridrequestDataModel?> getHybridRequestDetails({required String clientId, required String id});
  Future<RegularizationData?> getRegularizationDetails({required String regularizationId});
  Future<bool> updateRegularizationRequest({required Map<String, dynamic> data, required String regularizationId});
  Future<bool> cancelRegularization({required Map<String, dynamic> data});
  Future<InvalidAttendanceResponseModel?> getInvalidAttendanceRequests(
      {required Map<String, dynamic> data});
  Future<dynamic> deleteInvalidAttendanceRequest(
      {required String clientId, required String requestId});
  Future<UpdateLeaveRequestModel?> updateLeave(
      {required String leaveId, required String clientId});

  Future<GetOutdoorDutyRequestsModel?> getOutdoorDutyRequests(
      {required Map<String, dynamic> data});
  Future<dynamic> applyOutdoorDuty(
      {required Map<String, dynamic> data, required String clientId});
  Future<dynamic> updateOutdoorDutyRequest(
      {required String clientId, required String requestId, required Map<String, dynamic> data});
  Future<dynamic> deleteOutdoorDutyRequest(
      {required String clientId, required String requestId});
  Future<GetCancelOutdoorDutyRequestsModel?> getOutdoorDutyDetails(
      {required String clientId, required String requestId});
  Future<dynamic> cancelOutdoorDutyRequest(
      {required String clientId, required String requestId, required Map<String, dynamic> data});
  Future<dynamic> getOutdoorDutyWorkflow(
      {required String clientId, required String triggerId});

  Future<GetLeaveRequestDetailsModel?> fetchLeaveDetails(
      {required String leaveId, required String clientId});

  Future<UpdateLeaveRequestModel?> submitUpdatedLeave({
    required String leaveId,
    required Map<String, dynamic> data,
    required String clientId,
  });
  Future<bool> deleteLeave(
      {required String leaveId, required Map<String, dynamic> data,required String clientId});
  Future<DocumentUploadData?> documentAttachment({
    required String clientId,
    required String leaveId,
    required File file,
    Function(double progress)? onProgress,
  });
  Future<String?> getPresignedUrl({
    required String leaveDocumentUrl,
  });
  Future<Map<String, dynamic>?> calculateLeaveDays({
    required Map<String, dynamic> data,
    required String clientId,
  });
  Future<GetManagerIdModel?> getManagerId({String? clientId, String? userId});
}

class LeaveRepo implements ILeaveRepo {
  static final _instance = LeaveRepo._internal();
  LeaveRepo._internal();
  factory LeaveRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<LeaveMasterResponseModel?> getLeaveData({required Map<String, dynamic> data}) async {
    try {
      final response = await _service.getRequest(EndPoint.leaveMasterUrl, queryParameters: data);
      return LeaveMasterResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<LeaveRequestResponseModel?> getLeaveRequest({required Map<String, dynamic> data, required String clientId}) async {
    try {
      final response = await _service.getRequest("${EndPoint.leaveUrl}client/$clientId", queryParameters: data);
      return LeaveRequestResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future applyLeave({required Map<String, dynamic> data,required String clientId}) async {
    try {
      final response = await _service.postRequest("${EndPoint.leaveUrl}client/$clientId", body: data);
      LoggerService.log("Apply Leave Response: $response");
      return response;
    } on DioException catch (e) {
      String errorMessage = 'Something went wrong';

      if (e.response?.data != null) {
        final responseData = e.response!.data;
        if (responseData is Map<String, dynamic>) {
          errorMessage = responseData['message'] ??
              responseData['error'] ??
              'Something went wrong';
        } else {
          errorMessage = responseData.toString();
        }
      } else {
        errorMessage = e.message ?? 'Unknown network error';
      }

      LoggerService.error(" API Error (applyLeave): $errorMessage");
      throw errorMessage;
    } catch (e) {
      LoggerService.error(" Unexpected Error (applyLeave): $e");
      throw e;
    }
  }

  @override
  Future<GetManagerResponseModel?> getManagerResponse() async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      final response = await _service.getRequest(
        "${EndPoint.getManagerResponseUrl}/client/$clientId",
      );
      return GetManagerResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<LeaveCountResponseModel?> getLeaveRequestCount({required Map<String, dynamic> data , required String clientId}) async {
    try {
      final response = await _service.getRequest("${EndPoint.leaveCountUrl}$clientId/leaves-statistics", queryParameters: data);
      return LeaveCountResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> updateLeaveStatus({required Map<String, dynamic> data, required String leaveId}) async {
    try {
      final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      await _service.putRequest("${EndPoint.leaveApproveRejectRequestsUrl}$clientId/status/$leaveId", body: data);
      return true;
    } catch (e) {
      LoggerService.log("Error in updateLeaveStatus: $e");
      return false;
    }
  }

  @override
  Future<RegularizationResponseModel?> getRegularizationData({required Map<String, dynamic> data}) async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      final response = await _service.getRequest(
        "${EndPoint.regulizationRequestUrl}/client/$clientId/myown",
        queryParameters: data,
      );
      return RegularizationResponseModel.fromJson(response);
    } catch (e) {
      LoggerService.log("Error in getRegularizationData: $e");
      return null;
    }
  }

  @override
  Future<CompensatoryOffResponseModel?> getCompensatoryOffData({required Map<String, dynamic> data}) async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      final response = await _service.getRequest(
        "${EndPoint.comoffRequestUrl}$clientId/myowncompoff",
        queryParameters: data,
      );
      return CompensatoryOffResponseModel.fromJson(response);
    } catch (e) {
      LoggerService.log("Error in getCompensatoryOffData: $e");
      return null;
    }
  }

  @override
  Future<GetHybridRequestsModel?> getHybridRequestsData({required Map<String, dynamic> data}) async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      final response = await _service.getRequest(
        "${EndPoint.hybridWorkRequestUrl}$clientId",
        queryParameters: data,
      );
      return GetHybridRequestsModel.fromJson(response);
    } catch (e) {
      LoggerService.log("Error in getHybridRequestsData: $e");
      return null;
    }
  }

  @override
  Future<dynamic> submitHybridWorkRequest({required Map<String, dynamic> data, required String clientId}) async {
    try {
      final response = await _service.postRequest(
        "${EndPoint.hybridWorkRequestUrl}$clientId",
        body: data,
      );
      return response;
    } on DioException catch (e) {
      String errorMessage = 'Something went wrong';
      if (e.response?.data != null) {
        final responseData = e.response!.data;
        if (responseData is Map<String, dynamic>) {
          errorMessage = responseData['message'] ?? responseData['error'] ?? 'Something went wrong';
        } else {
          errorMessage = responseData.toString();
        }
      } else {
        errorMessage = e.message ?? 'Unknown network error';
      }
      throw errorMessage;
    } catch (e) {
      throw e.toString();
    }
  }

  @override
  Future<dynamic> updateHybridWorkRequest({required Map<String, dynamic> data, required String clientId, required String id}) async {
    try {
      final response = await _service.putRequest(
        "${EndPoint.hybridWorkRequestUrl}$clientId/request/$id",
        body: data,
      );
      return response;
    } on DioException catch (e) {
      String errorMessage = 'Something went wrong';
      if (e.response?.data != null) {
        final responseData = e.response!.data;
        if (responseData is Map<String, dynamic>) {
          errorMessage = responseData['message'] ?? responseData['error'] ?? 'Something went wrong';
        } else {
          errorMessage = responseData.toString();
        }
      } else {
        errorMessage = e.message ?? 'Unknown network error';
      }
      throw errorMessage;
    } catch (e) {
      throw e.toString();
    }
  }

  @override
  Future<dynamic> deleteHybridWorkRequest({required String clientId, required String id}) async {
    try {
      final response = await _service.deleteRequest(
        "${EndPoint.hybridWorkRequestUrl}$clientId/request/$id",
      );
      return response;
    } on DioException catch (e) {
      String errorMessage = 'Something went wrong';
      if (e.response?.data != null) {
        final responseData = e.response!.data;
        if (responseData is Map<String, dynamic>) {
          errorMessage = responseData['message'] ?? responseData['error'] ?? 'Something went wrong';
        } else {
          errorMessage = responseData.toString();
        }
      } else {
        errorMessage = e.message ?? 'Unknown network error';
      }
      throw errorMessage;
    } catch (e) {
      throw e.toString();
    }
  }

  @override
  Future<HybridrequestDataModel?> getHybridRequestDetails({required String clientId, required String id}) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.hybridWorkRequestUrl}$clientId/request/$id",
      );
      if (response != null && response['success'] == true && response['data'] != null) {
        final List<dynamic> dataList = response['data'];
        if (dataList.isNotEmpty) {
          return HybridrequestDataModel.fromJson(dataList.first);
        }
      }
      return null;
    } catch (e) {
      LoggerService.error(" Error in getHybridRequestDetails: $e");
      return null;
    }
  }

  @override
  Future<RegularizationData?> getRegularizationDetails({required String regularizationId}) async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      final response = await _service.getRequest(
        "${EndPoint.regulizationRequestUrl}/client/$clientId/regularization/$regularizationId",
      );
      final Map<String, dynamic> map = response is Map<String, dynamic> ? response : {};
      final dynamic data = map['data'] ?? response;
      if (data is Map<String, dynamic>) {
        return RegularizationData.fromJson(data);
      }
      return null;
    } catch (e) {
      LoggerService.log("Error in getRegularizationDetails: $e");
      return null;
    }
  }

  @override
  Future<bool> updateRegularizationRequest({required Map<String, dynamic> data, required String regularizationId}) async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      await _service.putRequest(
        "${EndPoint.regulizationRequestUrl}/client/$clientId/regularization/$regularizationId",
        body: data,
      );
      return true;
    } catch (e) {
      LoggerService.log("Error in updateRegularizationRequest: $e");
      return false;
    }
  }

  @override
  Future<bool> cancelRegularization({required Map<String, dynamic> data}) async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      await _service.putRequest(
        "${EndPoint.regulizationRequestUrl}/client/$clientId/approve",
        body: data,
      );
      return true;
    } catch (e) {
      LoggerService.log("Error in cancelRegularization: $e");
      return false;
    }
  }

  @override
  Future<InvalidAttendanceResponseModel?> getInvalidAttendanceRequests({required Map<String, dynamic> data}) async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      final response = await _service.getRequest(
        "${EndPoint.invalidAttendanceRequestUrl}$clientId",
        queryParameters: data,
      );
      return InvalidAttendanceResponseModel.fromJson(response);
    } catch (e) {
      LoggerService.log("Error in getInvalidAttendanceRequests: $e");
      return null;
    }
  }

  @override
  Future<bool> deleteInvalidAttendanceRequest({required String clientId, required String requestId}) async {
    try {
      final response = await _service.deleteRequest(
        "${EndPoint.invalidAttendanceRequestUrl}$clientId/request/$requestId",
      );
      if (response != null && response is Map) {
        return response['success'] == true;
      }
      return true; // If no error thrown by _service, assume success
    } catch (e) {
      LoggerService.log("Error in deleteInvalidAttendanceRequest: $e");
      rethrow;
    }
  }

  @override
  Future<GetOutdoorDutyRequestsModel?> getOutdoorDutyRequests({required Map<String, dynamic> data}) async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      final String url = "${EndPoint.outdoorDutyRequestUrl}$clientId";
      
      final response = await _service.getRequest(
        url,
        queryParameters: data,
      );
      
      
      if (response == null) {
        return null;
      }
      
      return GetOutdoorDutyRequestsModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future applyOutdoorDuty({required Map<String, dynamic> data, required String clientId}) async {
    try {
      final response = await _service.postRequest("${EndPoint.outdoorDutyRequestUrl}$clientId", body: data);
      return response;
    } on DioException catch (e) {
      String errorMessage;
      if (e.response?.data != null) {
        final responseData = e.response!.data;
        if (responseData is Map<String, dynamic>) {
          errorMessage = responseData['message'] ?? responseData['error'];
        } else {
          errorMessage = responseData.toString();
        }
      } else {
        errorMessage = e.message.toString();
      }
      throw errorMessage;
    } catch (e) {
      throw e.toString();
    }
  }

  @override
  Future updateOutdoorDutyRequest({required String clientId, required String requestId, required Map<String, dynamic> data}) async {
    try {
      final response = await _service.putRequest("${EndPoint.outdoorDutyRequestDetailsUrl}$clientId/request/$requestId", body: data);
      return response;
    } on DioException catch (e) {
      String errorMessage;
      if (e.response?.data != null) {
        final responseData = e.response!.data;
        if (responseData is Map<String, dynamic>) {
          errorMessage = responseData['message'] ?? responseData['error'];
        } else {
          errorMessage = responseData.toString();
        }
      } else {
        errorMessage = e.message.toString();
      }
      throw errorMessage;
    } catch (e) {
      throw e.toString();
    }
  }

  @override
  Future deleteOutdoorDutyRequest({required String clientId, required String requestId}) async {
    try {
      final response = await _service.deleteRequest("${EndPoint.outdoorDutyRequestDetailsUrl}$clientId/request/$requestId");
      return response;
    } on DioException catch (e) {
      String errorMessage;
      if (e.response?.data != null) {
        final responseData = e.response!.data;
        if (responseData is Map<String, dynamic>) {
          errorMessage = responseData['message'] ?? responseData['error'];
        } else {
          errorMessage = responseData.toString();
        }
      } else {
        errorMessage = e.message.toString();
      }
      throw errorMessage;
    } catch (e) {
      throw e.toString();
    }
  }

  @override
  Future<GetCancelOutdoorDutyRequestsModel?> getOutdoorDutyDetails({required String clientId, required String requestId}) async {
    try {
      final response = await _service.getRequest("${EndPoint.outdoorDutyRequestDetailsUrl}$clientId/request/$requestId");
      if (response != null) {
        return GetCancelOutdoorDutyRequestsModel.fromJson(response);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future getOutdoorDutyWorkflow({required String clientId, required String triggerId}) async {
    try {
      final response = await _service.getRequest("${EndPoint.workflowTriggerUrl}$clientId/trigger/$triggerId");
      return response;
    } catch (e) {
      return null;
    }
  }

  @override
  Future cancelOutdoorDutyRequest({required String clientId, required String requestId, required Map<String, dynamic> data}) async {
    try {
      final response = await _service.putRequest("${EndPoint.outdoorDutyRequestDetailsUrl}$clientId/request/$requestId", body: data);
      return response;
    } on DioException catch (e) {
      String errorMessage;
      if (e.response?.data != null) {
        final responseData = e.response!.data;
        if (responseData is Map<String, dynamic>) {
          errorMessage = responseData['message'] ?? responseData['error'];
        } else {
          errorMessage = responseData.toString();
        }
      } else {
        errorMessage = e.message ?? 'Unknown network error';
      }
      throw errorMessage;
    } catch (e) {
      throw e.toString();
    }
  }

  @override
  Future<UpdateLeaveRequestModel?> updateLeave({
    required String leaveId,
    required String clientId
  }) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.updateLeave}client/$clientId/leave/$leaveId",
      );
      LoggerService.log("Update Leave (GET prefill) Response: $response");
      return UpdateLeaveRequestModel.fromJson(response);
    } catch (e) {
      LoggerService.log("Error in updateLeave (prefill): $e");
      return null;
    }
  }

  @override
  Future<GetLeaveRequestDetailsModel?> fetchLeaveDetails(
      {required String leaveId, required String clientId}) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.updateLeave}client/$clientId/leave/$leaveId",
      );

      if (response != null && response is Map<String, dynamic>) {
        if (response['leaveRequest'] == null &&
            response['leave_request'] != null) {
          response['leaveRequest'] = response['leave_request'];
        }
        if (response['leaveRequest'] == null && response['data'] != null) {
          if (response['data'] is Map<String, dynamic>) {
            if (response['data']['id'] != null) {
              response['leaveRequest'] = response['data'];
            }
            else if (response['data']['leave_request'] != null) {
              response['leaveRequest'] = response['data']['leave_request'];
            } else if (response['data']['leaveRequest'] != null) {
              response['leaveRequest'] = response['data']['leaveRequest'];
            }
          }
        }
      }

      return GetLeaveRequestDetailsModel.fromJson(response);
    } catch (e) {
      LoggerService.log("Error in updateLeave (prefill): $e");
      return null;
    }
  }

  @override
  Future<UpdateLeaveRequestModel?> submitUpdatedLeave({
    required String leaveId,
    required String clientId,
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await _service.putRequest(
        "${EndPoint.updateLeave}client/$clientId/leave/$leaveId",
        body: data,
      );
      if (response is Map<String, dynamic>) {
        final leaveRequest = response['leaveRequest'] ?? response['leave_request'];
        if (leaveRequest is Map<String, dynamic>) {
          if (leaveRequest['leave_attachment_mapping'] == null) {
            leaveRequest['leave_attachment_mapping'] = [];
          }
          response['leaveRequest'] = leaveRequest;
        }
      }

      try {
        return UpdateLeaveRequestModel.fromJson(response);
      } catch (e) {
        return UpdateLeaveRequestModel(
          success: true,
          message: "Leave request updated successfully",
          leaveRequest: null,
        );
      }
    } on DioException catch (e) {
      String errorMessage = 'Something went wrong';
      if (e.response?.data != null) {
        final responseData = e.response!.data;
        if (responseData is Map<String, dynamic>) {
          errorMessage = responseData['message'] ?? responseData['error'] ?? 'Something went wrong';
        } else {
          errorMessage = responseData.toString();
        }
      } else {
        errorMessage = e.message ?? 'Unknown network error';
      }
      LoggerService.error(" API Error (submitUpdatedLeave): $errorMessage");
      throw errorMessage;
    } catch (e) {
      LoggerService.error(" Unexpected Error (submitUpdatedLeave): $e");
      throw e.toString();
    }
  }

  @override
  Future<bool> deleteLeave({required String leaveId, required Map<String, dynamic> data,required String clientId}) async {
    try {
      await _service.deleteRequest(
        "${EndPoint.deleteLeaveUrl}client/$clientId/leave/$leaveId",
        body: data,
      );
      return true;
    } on DioException catch (e) {
      String errorMessage = 'Something went wrong';
      if (e.response?.data != null) {
        final responseData = e.response!.data;
        if (responseData is Map<String, dynamic>) {
          errorMessage = responseData['message'] ?? responseData['error'] ?? 'Something went wrong';
        } else {
          errorMessage = responseData.toString();
        }
      } else {
        errorMessage = e.message ?? 'Unknown network error';
      }
      LoggerService.error(" API Error (deleteLeave): $errorMessage");
      throw errorMessage;
    } catch (e) {
      LoggerService.error(" Unexpected Error (deleteLeave): $e");
      throw 'Failed to delete leave. Please try again.';
    }
  }

  @override
  Future<DocumentUploadData?> documentAttachment({
    required String clientId,
    required String leaveId,
    required File file,
    Function(double progress)? onProgress,
  }) async {
    try {
      final response = await _service.postFileRequest(
        '${EndPoint.leaveApproveRejectRequestsUrl}$clientId/leave/$leaveId/attachments',
        filePath: file.path,
        onProgress: onProgress,
      );

      if (response == null) {
        throw Exception("No response from server");
      }

      if (response is Map<String, dynamic>) {
        if (response['success'] == false) {
          final message = response['message'] ?? "Upload failed.";
          throw Exception(message);
        }
      }

      return DocumentUploadData.fromJson(response);
    
    } catch (e) {
      LoggerService.error("Upload failed: $e");
      rethrow;
    }
  }

  Future<String?> getPresignedUrl({
    required String leaveDocumentUrl,
  }) async {
    try {
      LoggerService.log(
          "Requesting presigned URL for document: $leaveDocumentUrl");

      final response = await _service.postRequest(
        "/auth/api/assignments/presigned-url",
        body: {
          "key": leaveDocumentUrl,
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
  @override
  Future<Map<String, dynamic>?> calculateLeaveDays({required Map<String, dynamic> data, required String clientId}) async {
    try {
      final response = await _service.postRequest("${EndPoint.leaveApproveRejectRequestsUrl}$clientId/no-of-days", body: data);

      if (response != null && response['success'] == true && response['data'] != null) {
        return response['data'] as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      LoggerService.error("Error in calculateLeaveDays: $e");
      return null;
    }
  }

  @override
  Future<GetManagerIdModel?> getManagerId(
      {String? clientId, String? userId}) async {
    try {
      final response = await _service.getRequest(
        "/auth/api/users/client/$clientId/users/$userId",
      );
      return GetManagerIdModel.fromJson(response);
    } catch (e) {
      return null;
    }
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
    dynamic rawData = json['data'] ?? json;

    if (rawData is List && rawData.isNotEmpty) {
      rawData = rawData.first;
    }

    if (rawData is! Map<String, dynamic>) {
      throw Exception("Invalid upload response format: $rawData");
    }

    final dynamic keyValue = rawData['key'] ??
        rawData['attachment_key'] ??
        rawData['file_key'] ??
        rawData['key_value'] ??
        '';

    final key = keyValue.toString();

    LoggerService.log("DocumentUploadData.fromJson → key: $key");
    LoggerService.log("DocumentUploadData.fromJson → full data: $rawData");

    return DocumentUploadData(
      url: rawData['url'] ?? '',
      key: key,
      filename: rawData['filename'] ?? '',
      mimetype: rawData['mimetype'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        "url": url,
        "key": key,
        "filename": filename,
        "mimetype": mimetype,
      };
}