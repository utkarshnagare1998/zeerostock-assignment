import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../../utils/date_conversion.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../../../../utils/widgets/loader/show_loading_dialog.dart';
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
  bool isPaginating = false;
  bool formSubmitted = false;

  // Pagination properties
  int currentPage = 1;
  int pageSize = 10;
  int totalRecords = 0;
  bool hasMoreData = true;

  // Form controllers
  final TextEditingController reasonController = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController returnDateController = TextEditingController();

  // Selected dates
  DateTime? selectedStartDate;
  DateTime? selectedReturnDate;

  // Data - Changed to List to support pagination
  List<Gatepass> gatepassList = [];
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

  // Get all gatepasses - initial load
  Future<void> getAllGatepasses() async {
    try {
      isLoading = true;
      currentPage = 1;
      gatepassList.clear();
      update([gatepassListKey]);

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await _gatepassRepo.getAllGatepasses(
        clientId: clientId,
        page: currentPage,
        limit: pageSize,
      );

      if (response != null) {
        gatepassResponse = response;
        gatepassList = response.gatepasses ?? [];
        totalRecords = response.totalGatepasses ?? 0;
        hasMoreData = gatepassList.length < totalRecords;
      }

      isLoading = false;
      update([gatepassListKey]);
    } catch (e) {
      isLoading = false;
      update([gatepassListKey]);
      Get.snackbar('Error', 'Failed to fetch gatepasses: $e');
    }
  }

  // Fetch more data for pagination
  Future<void> fetchMoreGatepasses(int page, int pageSize) async {
    if (isPaginating || !hasMoreData) return;

    try {
      isPaginating = true;
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await _gatepassRepo.getAllGatepasses(
        clientId: clientId,
        page: page,
        limit: pageSize,
      );

      if (response != null && response.gatepasses != null) {
        // Append new data to existing list
        gatepassList.addAll(response.gatepasses!);
        currentPage = page;
        totalRecords = response.totalGatepasses ?? 0;
        hasMoreData = gatepassList.length < totalRecords;
        update([gatepassListKey]);
      }

      isPaginating = false;
    } catch (e) {
      isPaginating = false;
      Get.snackbar('Error', 'Failed to load more gatepasses: $e');
    }
  }

  // Refresh data
  Future<void> refreshData() async {
    await getAllGatepasses();
  }

  String formatDate(DateTime date) {
    return DateFormat('dd-MM-yyyy').format(date);
  }

  // Set start date
  void setStartDate(DateTime date) {
    selectedStartDate = date;
    startDateController.text = formatDate(date);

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
    returnDateController.text = formatDate(date);
    update([createFormKey]);
  }

  // Create gatepass
  Future<void> createGatepass(BuildContext context) async {
    String clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId).toString();
    String userId =
        GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();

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
        "client_id": clientId,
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
    formSubmitted = false;

    update([createFormKey]);
  }
}
