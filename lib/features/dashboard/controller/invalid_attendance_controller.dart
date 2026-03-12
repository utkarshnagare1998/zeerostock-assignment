import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/dependency_locator.dart';
import 'package:office_book_app/utils/networks/end_point.dart';
import 'package:office_book_app/utils/networks/network_service.dart';
import 'package:office_book_app/features/leave/controller/leave_controller.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';

class InvalidAttendanceController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final dateController = TextEditingController();
  final reasonController = TextEditingController();
  bool isEditMode = false;
  String? requestId;
  String? attendanceId;
  String? _rawDate;
  final NetworkService _networkService = getIt<NetworkService>();

  void initialize({String? id, String date = '', bool isEdit = false, String? reqId, String? reason}) {
    attendanceId = id;
    _rawDate = date;
    isEditMode = isEdit;
    requestId = reqId;
    dateController.text = DateTimeConversion.formatDateDynamic(date, outputFormat: 'dd/MM/yyyy'); 
    
    if (isEditMode && reason != null) {
      reasonController.text = reason;
    } else {
      reasonController.clear();
    }
    update();
  }

  @override
  void onClose() {
    dateController.dispose();
    reasonController.dispose();
    super.onClose();
  }



  Future<void> submitRequest(BuildContext context) async {
    if (formKey.currentState?.validate() ?? false) {
      if (dateController.text.isEmpty) {
        ToastServices.error('Error', 'Please select date');
        return;
      }
      
      if (attendanceId == null || attendanceId!.isEmpty) {
        ToastServices.error('Error', 'Attendance ID is missing');
        return;
      }

      FocusScope.of(context).unfocus();
      
      try {
        String clientId = GetStorage().read(LocalStorageKeyStrings.clientId) ?? '';
        
        // Ensure client ID is available
        if (clientId.isEmpty) {
          ToastServices.error('Error', 'Client ID not found');
          return;
        }

        final Map<String, dynamic> body = {
          "attendance_id": attendanceId,
          "date": _rawDate,
          "reason": reasonController.text.trim()
        };

        dynamic response;
        if (isEditMode && requestId != null) {
          // Update existing request
          response = await _networkService.putRequest(
            '${EndPoint.invalidAttendanceRequestUrl}$clientId/request/$requestId',
            body: body,
          );
        } else {
          // Create new request
          response = await _networkService.postRequest(
            '${EndPoint.invalidAttendanceRequestUrl}$clientId',
            body: body,
          );
        }

        if (response != null && response['success'] == true) {
          ToastServices.success('Success', response['message'] ?? (isEditMode ? 'Request updated successfully' : 'Invalid attendance request created successfully'));
          
          // Refresh the list in LeaveController if it exists
          if (Get.isRegistered<LeaveController>()) {
            Get.find<LeaveController>().getInvalidAttendanceData(isInitial: true);
          }
          
          LocalStorageKeyStrings.appNavKey.currentContext?.pop();
        } else {
          ToastServices.error('Error', response?['message'] ?? 'Failed to submit request');
        }
      } on DioException catch (e) {
        String errorMsg = e.toString();
        if (e.response?.statusCode == 400) {
          errorMsg = "Request already exists for this date";
        } else if (e.response?.data is Map) {
          errorMsg = e.response?.data['message'] ?? e.response?.data['error'] ?? e.toString();
        }
        ToastServices.error('Error', errorMsg);
      } catch (e) {
        ToastServices.error('Error', e.toString());
      }
    }
  }
}
