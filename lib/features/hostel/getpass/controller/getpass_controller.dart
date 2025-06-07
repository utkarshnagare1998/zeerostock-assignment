import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';

import '../model/getpass_response_model.dart';
import '../repo/gatepass_repo.dart';
import 'package:go_router/go_router.dart';

class GatepassController extends GetxController {
  // Keys for GetBuilder
  final String gatepassListKey = 'gatepassListKey';
  final String createButtonKey = 'createButtonKey';
  final String createFormKey = 'createFormKey';
  final String applyButtonKey = 'applyButtonKey';

  // Loading states
  bool isLoading = false;
  bool isCreating = false;

  // Form controllers
  final TextEditingController reasonController = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController returnDateController = TextEditingController();

  // Selected dates
  DateTime? selectedStartDate;
  DateTime? selectedReturnDate;

  // Data
  GatepassResponse? gatepassResponse;

  @override
  void onInit() {
    super.onInit();
    getAllGatepasses();
  }

  @override
  void onClose() {
    reasonController.dispose();
    startDateController.dispose();
    returnDateController.dispose();
    super.onClose();
  }

  final GatepassRepo _gatepassRepo = GatepassRepo();

  // Get all gatepasses
  Future<void> getAllGatepasses() async {
    try {
      isLoading = true;
      update([gatepassListKey]);

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      gatepassResponse =
          await _gatepassRepo.getAllGatepasses(clientId: clientId);
      isLoading = false;
      update([gatepassListKey]);
    } catch (e) {
      isLoading = false;
      update([gatepassListKey]);
      Get.snackbar('Error', 'Failed to fetch gatepasses: $e');
    }
  }

  // Refresh data
  Future<void> refreshData() async {
    await getAllGatepasses();
  }

  // Set start date
  void setStartDate(DateTime date) {
    selectedStartDate = date;
    startDateController.text =DateTimeConversion.formatDateTime(date);

    // Clear return date if it's before start date
    if (selectedReturnDate != null && selectedReturnDate!.isBefore(date)) {
      selectedReturnDate = null;
      returnDateController.clear();
    }

    update([createFormKey]);
  }

  // Set return date
  void setReturnDate(DateTime date) {
    selectedReturnDate = date;
    returnDateController.text = DateTimeConversion.formatDateTime(date);
    update([createFormKey]);
  }

  // Create gatepass
Future<void> createGatepass(BuildContext context) async {
  String clienId=GetStorage().read(LocalStorageKeyStrings.clientId).toString();
  String userId=GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
  try {
    if (reasonController.text.trim().isEmpty) {
      ToastServices.error('Error', 'Please enter reason');
      return;
    }

    if (reasonController.text.trim().length < 3) {
      ToastServices.error('Error', 'Reason must be at least 3 characters');
      return;
    }

    if (selectedStartDate == null) {
      ToastServices.error('Error', 'Please select start date');
      return;
    }

    if (selectedReturnDate == null) {
      ToastServices.error('Error', 'Please select return date');
      return;
    }

    if (selectedReturnDate!.isBefore(selectedStartDate!)) {
      ToastServices.error('Error', 'Return date cannot be before start date');
      return;
    }

    showLoadingDialog();
    isCreating = true;
    update([applyButtonKey]);

    final Map<String, dynamic> gatepassData = {
      "client_id": clienId,
      "gatepass_requester": userId,
      "reason": reasonController.text.trim(),
      "start_date": selectedStartDate!.toIso8601String(),
      "return_date": selectedReturnDate!.toIso8601String(),
    };

    bool response = await _gatepassRepo.createGatepass(gatepassData);
    if (response) {
      ToastServices.success('Success', 'Gatepass created successfully');
      clearForm();
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      await getAllGatepasses();
    } else {
      ToastServices.error('Error', 'Failed to create gatepass');
    }
  } catch (e) {
    ToastServices.error('Error', e.toString());
  } finally {
    hideLoadingDialog();
    isCreating = false;
    update([applyButtonKey]);
  }
}

  // Clear form
  void clearForm() {
    reasonController.clear();
    startDateController.clear();
    returnDateController.clear();
    selectedStartDate = null;
    selectedReturnDate = null;
    update([createFormKey]);
  }
}
