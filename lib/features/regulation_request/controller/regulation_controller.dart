import 'dart:async';
import 'package:dio/dio.dart';
import 'package:get/state_manager.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/comoff_request_responce_model.dart';
import '../model/regulation_request_response_model.dart';
import '../repo/regulation_repo.dart';

class RegulationController extends GetxController {
  // widget rebuild key - USE SINGLE KEY FOR CONSISTENCY
  static String uiUpdate = 'regulationUpdate';

  bool isLoading = false;
  bool isPaginationLoading = false;
  int currentPage = 1;
  int pageSize = 10;
  int totalRequests = 0;
  bool hasMoreData = true;

  String selectedType = 'regularization';
  final Map<String, String> _selectedStatusByTab = {
    'regularization': 'pending',
    'comp-off': 'pending',
    'leaves': 'pending',
  };

  String getSelectedStatusForTab(String tab) {
    return _selectedStatusByTab[tab] ?? 'pending';
  }

  String get currentSelectedStatus => getSelectedStatusForTab(selectedType);

  void setSelectedStatusForCurrentTab(String status) {
    _selectedStatusByTab[selectedType] = status;
    update([uiUpdate]);
  }

  void resetAllStatusesToPending() {
    _selectedStatusByTab.updateAll((key, value) => 'pending');
    update([uiUpdate]);
  }

  final List<RegularizationRequest> allregularizationrequests = [];
  final List<CompensatoryOffRequest> allcompensatoryOffRequests = [];

  @override
  void onInit() {
    selectedType = 'regularization';
    super.onInit();
  }
  Map<String, bool> isExpandedMap = {};

  @override
  void dispose() {
    resetCardExpansion();
    super.dispose();
  }

  final RxInt expandedReasonIndex = (-1).obs;
  final RxInt expandedCancelIndex = (-1).obs;
  bool isCardExpanded(int index) => expandedReasonIndex.value == index;
  void toggleCardExpansion(int index) {
    if (expandedReasonIndex.value == index) {
      expandedReasonIndex.value = -1;
    } else {
      expandedReasonIndex.value = index;
    }
    update([RegulationController.uiUpdate]);
  }

  void resetCardExpansion() {
    expandedReasonIndex.value = -1;
    update([uiUpdate]);
  }

  bool isCancelReasonExpanded(int index) => expandedCancelIndex.value == index;

  void toggleCancelReasonExpansion(int index) {
    if (expandedCancelIndex.value == index)
      expandedCancelIndex.value = -1;
    else
      expandedCancelIndex.value = index;
    update([RegulationController.uiUpdate]);
  }

  final IRegulationRepo _regulationRepo = RegulationRepo();
  RegulationRequestResponseModel? _requestResponseModelData;

  RegulationRequestResponseModel? get regulationResponseData =>
      _requestResponseModelData;
  ComOffResponseModel? _comOffResponseModelData;

  ComOffResponseModel? get comOffResponseModelData => _comOffResponseModelData;

  Future<void> getAllRegulizationRequest({
    required int page,
    required int pageSize,
    bool reset = false,
  }) async {
    try {
      if (page == 1 || reset) {
        isLoading = true;
        allregularizationrequests.clear();
        currentPage = 1;
      } else {
        isPaginationLoading = true;
      }
      update([uiUpdate]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      String? currentUserId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      Map<String, dynamic> queryParams = {
        "page": page.toString(),
        "limit": pageSize.toString(),
        "status": getSelectedStatusForTab('regularization'),
        "client_id": clientId,
      };

      final response =
          await _regulationRepo.getAllRegulizationRequests(data: queryParams);

      if (response != null && response.regularizationRequest != null) {
        _requestResponseModelData = response;

        allregularizationrequests.addAll(response.regularizationRequest!);
        totalRequests = response.totalRegularizationRequest ??
            allregularizationrequests.length;
        hasMoreData = allregularizationrequests.length < totalRequests;
        currentPage = page;
      }
      resetCardExpansion();
    } catch (e) {
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
    } finally {
      isLoading = false;
      isPaginationLoading = false;
      update([uiUpdate]);
    }
  }
  Future<void> getAllComOffRequest({
    required int page,
    required int pageSize,
    bool reset = false,
  }) async {
    try {
      if (page == 1 || reset) {
        isLoading = true;
        allcompensatoryOffRequests.clear();
      } else {
        isPaginationLoading = true;
      }
      update([uiUpdate]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      Map<String, dynamic> queryParams = {
        "page": page.toString(),
        "limit": pageSize.toString(),
        "status": getSelectedStatusForTab('comp-off'),
        "client_id": clientId,
      };

      final response =
          await _regulationRepo.getAllComOffRequests(data: queryParams);

      if (response != null && response.compensatoryOffRequest != null) {
        _comOffResponseModelData = response;

        allcompensatoryOffRequests.addAll(response.compensatoryOffRequest!);
        totalRequests = response.totalCompensatoryOffRequest ??
            allcompensatoryOffRequests.length;
        hasMoreData = allcompensatoryOffRequests.length < totalRequests;
        currentPage = page;
      }
      resetCardExpansion();
    } catch (e) {
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
    } finally {
      isLoading = false;
      isPaginationLoading = false;
      update([uiUpdate]);
    }
  }
  // Fetch requests for pagination
  Future<void> fetchRegularizationRequests(int page, int limit) async {
    if (isPaginationLoading || !hasMoreData) return;

    await getAllRegulizationRequest(page: page, pageSize: limit);
  }

  Future<void> fetchComOffRequests(int page, int limit) async {
    if (isPaginationLoading || !hasMoreData) return;

    await getAllComOffRequest(page: page, pageSize: limit);
  }

  // Change selected type and refresh list
  void setSelectedType(String type) {
    selectedType = type;
    currentPage = 1;
    hasMoreData = true;
    if (type == 'regularization') {
      allregularizationrequests.clear();
      getAllRegulizationRequest(page: 1, pageSize: pageSize, reset: true);
    } else if (type == 'comp-off') {
      allcompensatoryOffRequests.clear();
      getAllComOffRequest(page: 1, pageSize: pageSize, reset: true);
    } else if (type == 'leaves') {
      update([uiUpdate]);
    }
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

  // Update regularization request (approve/reject)
  Future<void> updateRegulizationRequest(
    String? regulizationId,
    String status, {
    String? reason,
  }) async {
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

      // Get client ID from storage
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId == null || clientId.isEmpty) {
        hideLoadingDialog();
        ToastServices.error("Error", "Client ID is missing");
        return;
      }

      final response = await _regulationRepo.updateRegulizationRequest(
        data: data,
        clientId: clientId,
        ids: [regulizationId.toString()],
      );

      // If we reach here, the API call was successful
      await getAllRegulizationRequest(
        page: 1,
        pageSize: pageSize,
        reset: true,
      );
      ToastServices.success(
        "Success",
        "Regularization request $status successfully",
      );
    } on DioException catch (dioError) {
      final data = dioError.response?.data;
      // Extract error message from API response
      String errorMessage = 'Failed to $status regularization request';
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
        "Something went wrong. Please try again later!",
      );
    } finally{
      hideLoadingDialog();
    }
  }
 Future<void> updateComOffRequest(
    String? comoffId,
    String status, {
    String? reason,
  }) async {
    if (comoffId == null) {
      ToastServices.error("Error", "Comoff ID is missing");
      return;
    }

    try {
      showLoadingDialog();

      Map<String, dynamic> data = {"status": status};
      if (reason != null && reason.isNotEmpty) {
        data["reason"] = reason;
      }

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId == null || clientId.isEmpty) {
        hideLoadingDialog();
        ToastServices.error("Error", "Client ID is missing");
        return;
      }

      final response = await _regulationRepo.updateComOffRequest(
        data: data,
        clientId: clientId,
        ids: [comoffId.toString()],
      );

      await getAllComOffRequest(
        page: 1,
        pageSize: pageSize,
        reset: true,
      );
      ToastServices.success(
        "Success",
        "Comoff request $status successfully",
      );
    } on DioException catch (dioError) {
      final data = dioError.response?.data;
      String errorMessage = 'Failed to $status regularization request';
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
        "Something went wrong. Please try again later!",
      );
    } finally {
      hideLoadingDialog();
    }
  }
}