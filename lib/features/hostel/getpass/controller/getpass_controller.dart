import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart' hide Data;
import 'package:intl/intl.dart';

import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../../utils/mic/download_utility.dart';
import '../../../../utils/networks/end_point.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/get_gatepass_approvals.dart';
import '../model/getpass_response_model.dart';
import '../repo/gatepass_repo.dart';
import '../../../../features/profile/model/workflow_trigger_model.dart' hide Datum;
import 'package:go_router/go_router.dart';

class GatepassController extends GetxController {
  // Keys for GetBuilder
  final String gatepassListKey = 'gatepassListKey';
  final String createButtonKey = 'createButtonKey';
  final String createFormKey = 'createFormKey';
  final String applyButtonKey = 'applyButtonKey';
  final String approversListKey = 'approversListKey';

  // Loading states
  bool isLoading = false;
  bool isCreating = false;
  bool isPaginating = false;
  bool formSubmitted = false;
  bool initialLoaded = false;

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


  Data? approversData;
  Map<String, List<Approval>> gatepassApprovers = {};
  String? editingGatepassId;
    WorkflowTriggerModel? workflowData;
  List<Level> levels = [];
  String? workflowErrorMessage;
  String? currentTriggerId;
  final String workflowViewKey = 'workflowViewKey';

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

  final IGatepassRepo _gatepassRepo = GatepassRepo();
  // Get all gatepasses - initial load
  Future<void> getAllGatepasses() async {
    try {
      isLoading = true;
      currentPage = 1;
      gatepassList.clear();
      hasMoreData = true; // Reset pagination state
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
      initialLoaded = true;
      update([gatepassListKey]);
    } catch (e) {
      isLoading = false;
      update([gatepassListKey]);
      Get.snackbar('Error', 'Failed to fetch gatepasses: $e');
    }
  }

  // ✅ FIXED: Improved pagination to prevent scroll jumping
  Future<void> fetchMoreGatepasses(int page, int pageSize) async {
    if (isPaginating || !hasMoreData) return;

    try {
      isPaginating = true;
      // ✅ DON'T update UI here - this prevents rebuilding during fetch
      // update([gatepassListKey]); // Remove this line

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final nextPage = currentPage + 1;

      final response = await _gatepassRepo.getAllGatepasses(
        clientId: clientId,
        page: nextPage,
        limit: pageSize,
      );

      if (response != null && response.gatepasses != null && response.gatepasses!.isNotEmpty) {
        // ✅ Add new items without duplicates
        final newItems = response.gatepasses!.where((newItem) =>
            !gatepassList.any((existing) => existing.gatepassId == newItem.gatepassId)
        ).toList();

        if (newItems.isNotEmpty) {
          gatepassList.addAll(newItems);
          currentPage = nextPage;
          totalRecords = response.totalGatepasses ?? totalRecords;
          hasMoreData = gatepassList.length < totalRecords;
        } else {
          hasMoreData = false;
        }
      } else {
        hasMoreData = false;
      }

      isPaginating = false;
      // ✅ Only update UI after all data processing is complete
      update([gatepassListKey]);
      
    } catch (e) {
      isPaginating = false;
      update([gatepassListKey]);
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

      final DateFormat dateFormatter = DateFormat('yyyy-MM-dd');

      final Map<String, dynamic> gatepassData = {
        "client_id": clientId,
        "gatepass_requester": userId,
        "reason": reasonController.text.trim(),
        "start_date": '${dateFormatter.format(selectedStartDate!)}T00:00:00Z',
        "return_date": '${dateFormatter.format(selectedReturnDate!)}T00:00:00Z',
      };

      bool response = await _gatepassRepo.createGatepass(gatepassData,clientId);
      if (response) {
        ToastServices.success('Success', 'Gatepass created successfully');
        
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
        await getAllGatepasses();
        clearForm();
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

  Future<bool> downloadReceipt({
    required String paymentId,
    required String clientId,
    required String gatepassId,
  }) async {
    // Check for empty fields
    if (paymentId.isEmpty || clientId.isEmpty || gatepassId.isEmpty) {
      ToastServices.error(
        'Download Failed',
        'Missing required information. Please check payment, client, and admission details.',
      );
      return false;
    }
    final formatter = DateFormat('dd-MM-yyyy_HHmmss');
    final formattedDate = formatter.format(DateTime.now());
    final filename = 'payment_receipt_$formattedDate.pdf';
    final url =
        'https://${EndPoint.appBaseUrl}/auth/api/pdf-templates/generate';

    final queryParams = {
      'template_type': 'gatepass',
      'client_id': clientId,
      'admission_id': gatepassId,
      'payment_id': paymentId,
      'type': "gatepass"
    };

    // ToastServices.success('Download Started', 'Downloading receipt...');
    return await DownloadUtility.downloadFile(
      url: url ,
      filename: filename,
      queryParams: queryParams,
    );
  }

  Future<void> getGatepassApprovers() async {
    try {
      isLoading = true;
      update([approversListKey]);

      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();

      String gatepassId = approversData!.gatepassId;

      final response =
          await _gatepassRepo.getGatepassApprovers(clientId, gatepassId);

      if (response != null && response.data != null) {
        approversData = response.data;
      }

      isLoading = false;
      update([approversListKey]);
    } catch (e) {
      isLoading = false;
      update([approversListKey]);
      print("Error getGatepassApprovers: $e");
    }
  }

 Future<List<Approval>> getGatepassApprovals(String gatepassId, {bool forceRefresh = false}) async {
    try {
      if (!forceRefresh && gatepassApprovers.containsKey(gatepassId)) {
        return gatepassApprovers[gatepassId]!;
      }

      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();

      final response =
          await _gatepassRepo.getGatepassApprovers(clientId, gatepassId);

      if (response != null &&
          response.data != null &&
          response.data.approvals.isNotEmpty) {
        final approvals = response.data.approvals;
        gatepassApprovers[gatepassId] = approvals;
        
        update([gatepassListKey]);
        
        return approvals;
      }
      gatepassApprovers[gatepassId] = [];
      return [];
    } catch (e) {
      gatepassApprovers[gatepassId] = [];
      return [];
    }
  }
  List<Approval>? getCachedApprovals(String gatepassId) {
    return gatepassApprovers[gatepassId];
  }


  void formForEdit(Gatepass gatepass) {
    editingGatepassId = gatepass.gatepassId;
    reasonController.text = gatepass.reason ?? '';
    selectedStartDate = gatepass.startDate;
    selectedReturnDate = gatepass.returnDate;
    startDateController.text =
        gatepass.startDate != null ? formatDate(gatepass.startDate!) : '';
    returnDateController.text =
        gatepass.returnDate != null ? formatDate(gatepass.returnDate!) : '';
    formSubmitted = false;
    update([createFormKey]);
  }

   Future<void> updateGatepass(BuildContext context, String gatepassId) async {
  String clientId =
      GetStorage().read(LocalStorageKeyStrings.clientId).toString();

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

    final DateFormat dateFormatter = DateFormat('yyyy-MM-dd');

    final Map<String, dynamic> gatepassData = {
      "client_id": clientId,
      "gatepass_requester": gatepassList.first.gatepassRequester,
      "reason": reasonController.text.trim(),
      "start_date": dateFormatter.format(selectedStartDate!),
      "return_date": dateFormatter.format(selectedReturnDate!),
    };


    await _gatepassRepo.updateGatepass(
      clientId: clientId,
      gatepassId: gatepassId,
      data: gatepassData,
    );

    hideLoadingDialog();
    ToastServices.success('Success', 'Gatepass updated successfully');
    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
    await getAllGatepasses();
    clearForm();

  } catch (e) {
    hideLoadingDialog();
        ToastServices.error('Error', e.toString());
    
  } finally {
    isCreating = false;
    update([applyButtonKey]);
  }
}


  Future<void> deleteGatepass(String gatepassId) async {
    try {
      showLoadingDialog();
      final clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      final response = await _gatepassRepo.deleteGatepass(
        clientId: clientId,
        gatepassId: gatepassId,
      );
      hideLoadingDialog();
      if (response) {
        ToastServices.success('Deleted', 'Gatepass deleted successfully');
        await getAllGatepasses();
      } else {
        ToastServices.error('Error', 'Failed to delete gatepass');
      }
    } catch (e) {
      hideLoadingDialog();
      ToastServices.error('Error', e.toString());
    }
  }

  Future<void> fetchWorkflowDetails(String triggerId) async {
    currentTriggerId = triggerId;
    isLoading = true;
    workflowErrorMessage = null;
    update([workflowViewKey]);

    try {
      final clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';

      if (clientId.isEmpty) {
        workflowErrorMessage = "Client ID not found. Please relogin.";
        return;
      }

      final response = await _gatepassRepo.getWorkflowTriggerData(
        clientId: clientId,
        triggerId: triggerId,
      );

      if (response != null && response.success == true) {
        workflowData = response;
        if (response.data.isNotEmpty) {
          levels = response.data.first.levels;
          levels.sort((a, b) => (a.placementOrder).compareTo(b.placementOrder));
        } else {
          levels = [];
        }
      } else {
        workflowErrorMessage = response?.message ??
            "Failed to load workflow details.";
      }
    } catch (e) {
      workflowErrorMessage = "An error occurred: $e";
    } finally {
      isLoading = false;
      update([workflowViewKey]);
    }
  }

  Future<void> approveWorkflow(
      String approverId, String status, String comments) async {
    try {
      isLoading = true;
      update([workflowViewKey]);
      final clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';

      final Map<String, dynamic> data = {
        "status": status,
        "reason": comments,
      };

      final response = await _gatepassRepo.approveWorkflowTrigger(
        clientId: clientId,
        approverId: approverId,
        data: data,
      );

      if (response != null) {
        ToastServices.success("Success", "Request $status successfully");
        if (currentTriggerId != null) {
          await fetchWorkflowDetails(currentTriggerId!);
        }
      } else {
        ToastServices.error("Error", "Failed to update status");
      }
    } catch (e) {
      ToastServices.error("Error", "An error occurred");
    } finally {
      isLoading = false;
      update([workflowViewKey]);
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
    editingGatepassId = null;

    update([createFormKey]);
  }
}