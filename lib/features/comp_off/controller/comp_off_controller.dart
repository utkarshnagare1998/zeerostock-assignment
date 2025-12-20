import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
 
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../repo/comp_off_repo.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
 
class CompOffController extends GetxController {
  final ICompOffRepo _repo = CompOffRepo();
 
  final String uiKey = 'compOffUi';
  static const String reasonErrorKey = 'reasonError';
  static const String managerErrorKey = 'managerError';
 
  DateTime selectedDate = DateTime.now();
  final TextEditingController reasonController = TextEditingController();
 
  String reasonError = '';
  String managerError = '';
   bool isReasonFilled = false;
 
  @override
  void onInit() {
    super.onInit();
    isReasonFilled = reasonController.text.trim().isNotEmpty;
    // Don't auto-reset form on init to allow reuse of controller
      isReasonFilled = reasonController.text.trim().isNotEmpty;

    reasonController.addListener(() {
      final filled = reasonController.text.trim().isNotEmpty;
      if (filled != isReasonFilled) {
        isReasonFilled = filled;
        update([uiKey]); // rebuild button
      }
    });
  }
   void updateReason(String value) {
    reasonError = '';
    isReasonFilled = value.trim().isNotEmpty;
    update([uiKey]); // rebuild Save button
  }
   void clearReason() {
    reasonController.clear();
    isReasonFilled = false;
    update([uiKey]);
  }
  @override
  void onClose() {
    // Don't dispose reasonController here as it will be disposed by widget
    super.onClose();
  }
 
  bool get hasSelfApproval {
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();
    return bottomNavController.hasPermissionAction('MP', 'self_leave_approver');
  }

  String? get managerName {
    final String? searched =
        GetStorage().read(LocalStorageKeyStrings.searchManagerName);
    if (searched != null && searched.trim().isNotEmpty) return searched;
    if (hasSelfApproval) {
      return GetStorage().read(LocalStorageKeyStrings.userName);
    }
    return null;
  }
 
  String? get managerId {
    final String? searchedId =
        GetStorage().read(LocalStorageKeyStrings.searchManagerId);
    if (searchedId != null && searchedId.trim().isNotEmpty) return searchedId;
    if (hasSelfApproval) {
      return GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
    }
    return null;
  }
 
  String? get clientId =>
      GetStorage().read(LocalStorageKeyStrings.clientId);
      
 
  bool validate() {
    bool isValid = true;
    if (reasonController.text.trim().isEmpty) {
      reasonError = 'Please enter reason';
      isValid = false;
    } else {
      reasonError = '';
    }
 
    if ((managerId ?? '').isEmpty) {
      // Allow submit when self-approval is enabled
      if (!hasSelfApproval) {
        managerError = 'Manager not assigned';
        isValid = false;
      } else {
        managerError = '';
      }
    } else {
      managerError = '';
    }
 
    update([reasonErrorKey, managerErrorKey]);
    return isValid;
  }
 
  void clearReasonError() {
    if (reasonError.isNotEmpty) {
      reasonError = '';
      update([reasonErrorKey]);
    }
  }
 
  // Reset form - called when bottom sheet is dismissed
  void resetForm() {
    selectedDate = DateTime.now();
    reasonController.clear();
    reasonError = '';
    managerError = '';
    update([uiKey, reasonErrorKey, managerErrorKey]);
  }
 
  Future<void> submit() async {
    if (!validate()) return;

    String clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
   
    final payload = {
      'client_id': clientId,
      'approver_by': [managerId],
      'date': DateFormat('yyyy-MM-dd').format(selectedDate),
      'type': 'comp-off',
      'reason': reasonController.text.trim(),
    };

    showLoadingDialog();
    try {
      final ok = await _repo.applyCompOff(data: payload,clientId: clientId);
      hideLoadingDialog();
     
      if (ok) {
        // Close the bottom sheet first
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
        // Form will be cleared by dispose() method when sheet closes
        ToastServices.success('Success', 'Compensatory request submitted successfully!');
      } else {
        // Close bottom sheet first, then show error toast
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
        Future.delayed(const Duration(milliseconds: 300), () {
          ToastServices.error('Error', 'Failed to submit');
        });
      }
    } on DioException catch (dioError) {
      hideLoadingDialog();
      final data = dioError.response?.data;
      // Extract error message from API response
      String errorMessage = 'Failed to submit';
      if (data != null) {
        if (data['message'] != null) {
          errorMessage = data['message'].toString();
        } else if (data['error'] != null) {
          errorMessage = data['error'].toString();
        } else if (data['detail'] != null) {
          errorMessage = data['detail'].toString();
        }
      } else if (dioError.message != null && dioError.message!.isNotEmpty) {
        errorMessage = dioError.message!;
      }
      // Close bottom sheet first, then show error toast
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      Future.delayed(const Duration(milliseconds: 300), () {
        ToastServices.error('Error', errorMessage);
      });
    } catch (_) {
      hideLoadingDialog();
      // Close bottom sheet first, then show error toast
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      Future.delayed(const Duration(milliseconds: 300), () {
        ToastServices.error('Error', 'Something went wrong');
      });
    }
  }

  // Update comp off request (approve/reject)
  Future<void> updateCompOffRequest(
    String? compOffId,
    String status, {
    String? reason,
  }) async {
    if (compOffId == null) {
      ToastServices.error("Error", "Comp Off ID is missing");
      return;
    }

    try {
      showLoadingDialog();

      Map<String, dynamic> data = {"status": status};
      if (reason != null && reason.isNotEmpty) {
        data["reason"] = reason;
      }

      // Get client ID from storage
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId == null || clientId.isEmpty) {
        hideLoadingDialog();
        ToastServices.error("Error", "Client ID is missing");
        return;
      }

      final response = await _repo.updateCompOffRequest(
        data: data,
        clientId: clientId,
        ids: [compOffId.toString()],
      );

      // If we reach here, the API call was successful
      ToastServices.success(
        "Success",
        "Comp Off request $status successfully",
      );
    } on DioException catch (dioError) {
      final data = dioError.response?.data;
      // Extract error message from API response
      String errorMessage = 'Failed to $status comp off request';
      if (data != null) {
        if (data['message'] != null) {
          errorMessage = data['message'].toString();
        } else if (data['error'] != null) {
          errorMessage = data['error'].toString();
        } else if (data['detail'] != null) {
          errorMessage = data['detail'].toString();
        }
      } else if (dioError.message != null && dioError.message!.isNotEmpty) {
        errorMessage = dioError.message!;
      }
      ToastServices.error('Error', errorMessage);
    } catch (e) {
      ToastServices.error(
        "Error",
        "Oops! Something went wrong. Please try again.",
      );
    } finally {
      hideLoadingDialog();
    }
  }
}