import 'dart:async';
import 'package:get/state_manager.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/regulation_request_response_model.dart';
import '../repo/regulation_repo.dart';

class RegulationController extends GetxController {
  // widget rebuild key - USE SINGLE KEY FOR CONSISTENCY
  final String uiUpdate = 'regulationUpdate';

  bool isLoading = true;
  int currentPage = 1;
  int pageSize = 10;
  int totalRequests = 0;
  bool hasMoreData = true;
  bool isPaginationLoading = false;

  String selectedType = 'regularization';

  final List<RegularizationRequest> allregularizationrequests = [];

  @override
  void onInit() {
    // Reset tab selection to default (Regularization tab)
    selectedType = 'regularization';
    super.onInit();
  }

final IRegulationRepo _regulationRepo = RegulationRepo();
  RegulationRequestResponseModel? _requestResponseModelData;

  RegulationRequestResponseModel? get regulationResponseData =>
      _requestResponseModelData;

  Future getAllRegulizationRequest(
      {required int page, required int pageSize}) async {
    try {
      isLoading = true;
      if (page == 1) allregularizationrequests.clear();
      update([uiUpdate]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> queryParams = {
        "status": "pending",
        "page": page.toString(),
        "limit": pageSize.toString(),
        "client_id": clientId,
        "type": selectedType,
      };

      final response =
          await _regulationRepo.getAllRegulizationRequests(data: queryParams);

      if (response != null && response.regularizationRequest != null) {
        _requestResponseModelData = response;

        allregularizationrequests.addAll(response.regularizationRequest!);
        totalRequests = response.totalRegularizationRequest ??
            allregularizationrequests.length;
        hasMoreData = allregularizationrequests.length < totalRequests;
      }
      isLoading = false;
      update([uiUpdate]);
      
    } catch (e) {
      isLoading = false;
      update([uiUpdate]);
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
    }
  }
  
  // Fetch requests for pagination
  Future<void> fetchRegularizationRequests(int page, int limit) async {
    if (isPaginationLoading || !hasMoreData) return;

    try {
      isPaginationLoading = true;
      update([uiUpdate]);
      await getAllRegulizationRequest(page: page, pageSize: limit);
      isPaginationLoading = false;
      currentPage = page;
      update([uiUpdate]);
    } catch (e) {
      isPaginationLoading = false;
      update([uiUpdate]);
      ToastServices.error(
          'Error', 'Failed to fetch more regularize requests: $e');
    }
  }

  // Change selected type and refresh list
  void setSelectedType(String type) {
    if (selectedType == type) return;
    selectedType = type;
    currentPage = 1;
    hasMoreData = true;
    getAllRegulizationRequest(page: 1, pageSize: pageSize);
  }

  // Reset tab selection to default (Regularization tab)
  void resetToDefaultTab() {
    selectedType = 'regularization';
    currentPage = 1;
    hasMoreData = true;
    allregularizationrequests.clear();
    totalRequests = 0;
    update([uiUpdate]);
  }

  // Add approve leave functionality
  Future<void> updateRegulizationRequest(String? regulizationId, String status,
      {String? reason}) async {
    if (regulizationId == null) {
      ToastServices.error("Error", "Regularization ID is missing");
      return;
    }

    try {
      showLoadingDialog();

      Map<String, dynamic> data = {"status": status};
      if (reason != null && reason.isNotEmpty) {
        data["reason"] = reason;
      }

      final response = await _regulationRepo.updateRegulizationRequest(
          data: data, regulizationId: regulizationId.toString());

      if (response) {
        await getAllRegulizationRequest(page: currentPage,pageSize: pageSize);
        ToastServices.success(
            "Success", "Regularization request $status successfully");
      } else {
        ToastServices.error("Error", "Failed to $status regularization request");
      }
    } catch (e) {
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
    } finally {
      hideLoadingDialog();
    }
  }
}
