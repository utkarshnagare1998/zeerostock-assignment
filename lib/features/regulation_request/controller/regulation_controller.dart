import 'dart:async';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../leave_request/controller/leave_request_controller.dart';
import '../model/comoff_request_responce_model.dart';
import '../model/regulation_request_response_model.dart';
import '../repo/regulation_repo.dart';

class RegulationController extends GetxController {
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
    // Always clear selections when filter changes
    clearSelectionsForCurrentTab();
    update([uiUpdate]);
  }

  void resetAllStatusesToPending() {
    _selectedStatusByTab.updateAll((key, value) => 'pending');
    update([uiUpdate]);
  }

  final List<RegularizationRequest> allregularizationrequests = [];
  final List<CompensatoryOffRequest> allcompensatoryOffRequests = [];

  // Bulk selection state per tab
  final Set<String> _selectedRegularizationIds = {};
  final Set<String> _selectedComOffIds = {};
  bool _masterRegularizationChecked = false;
  bool _masterComOffChecked = false;
  // Track if selection mode is active (checkboxes should be visible)
  bool _regularizationSelectionMode = false;
  bool _comOffSelectionMode = false;

  bool get masterCheckedForCurrentTab =>
      selectedType == 'regularization' ? _masterRegularizationChecked : _masterComOffChecked;

  bool get hasAnySelectionInCurrentTab =>
      selectedType == 'regularization' ? _selectedRegularizationIds.isNotEmpty : _selectedComOffIds.isNotEmpty;

  // Checkboxes should be visible if selection mode is active
  bool get shouldShowCheckboxesForCurrentTab =>
      selectedType == 'regularization' ? _regularizationSelectionMode : _comOffSelectionMode;

  void clearSelectionsForCurrentTab() {
    if (selectedType == 'regularization') {
      _selectedRegularizationIds.clear();
      _masterRegularizationChecked = false;
      _regularizationSelectionMode = false;
    } else if (selectedType == 'comp-off') {
      _selectedComOffIds.clear();
      _masterComOffChecked = false;
      _comOffSelectionMode = false;
    }
    update([uiUpdate]);
  }

  void clearAllSelections() {
    _selectedRegularizationIds.clear();
    _masterRegularizationChecked = false;
    _regularizationSelectionMode = false;
    
    _selectedComOffIds.clear();
    _masterComOffChecked = false;
    _comOffSelectionMode = false;
    
    update([uiUpdate]);
  }

  bool _isRegularizationEligibleForBulk(RegularizationRequest r) {
    if ((r.status ?? '').toLowerCase() != 'pending') return false;
    final logs = r.logs;
    String? totalHours;
    if (logs != null && logs is List && logs.isNotEmpty) {
      for (final log in logs) {
        if (log is Map && log.containsKey('total_hours')) {
          totalHours = log['total_hours']?.toString();
          break;
        }
      }
    }
    final shiftTotalTime = r.shift?.totalTime;
    if (totalHours == null || shiftTotalTime == null || totalHours.isEmpty || shiftTotalTime.isEmpty) {
      return true; // no red condition if missing
    }
    int parseMinutes(String t) {
      final parts = t.split(':');
      if (parts.length >= 2) {
        final h = int.tryParse(parts[0]) ?? 0;
        final m = int.tryParse(parts[1]) ?? 0;
        return h * 60 + m;
      }
      return 0;
    }
    final totalMin = parseMinutes(totalHours);
    final shiftMin = parseMinutes(shiftTotalTime);
    // If hours are red (total < shift) it's NOT eligible
    return totalMin >= shiftMin;
  }

  // Expose for UI
  bool canSelectRegularization(RegularizationRequest r) => _isRegularizationEligibleForBulk(r);

  void toggleMasterCheckboxForCurrentTab(bool value) {
    if (selectedType == 'regularization') {
      _masterRegularizationChecked = value;
      _selectedRegularizationIds.clear();
      if (value) {
        _regularizationSelectionMode = true; // Enable selection mode only when checked
        for (final r in allregularizationrequests) {
          if (_isRegularizationEligibleForBulk(r) && (r.id != null)) {
            _selectedRegularizationIds.add(r.id!);
          }
        }
      } else {
        // When unchecked, disable selection mode if no selections exist
        _regularizationSelectionMode = false;
      }
      // Update master state based on actual selections
      _updateMasterCheckboxState();
    } else if (selectedType == 'comp-off') {
      _masterComOffChecked = value;
      _selectedComOffIds.clear();
      if (value) {
        _comOffSelectionMode = true; // Enable selection mode only when checked
        for (final r in allcompensatoryOffRequests) {
          if ((r.status ?? '').toLowerCase() == 'pending' && (r.id != null)) {
            _selectedComOffIds.add(r.id!);
          }
        }
      } else {
        // When unchecked, disable selection mode if no selections exist
        _comOffSelectionMode = false;
      }
      // Update master state based on actual selections
      _updateMasterCheckboxState();
    }
    update([uiUpdate]);
  }

  // Update master checkbox to reflect if ALL eligible items are selected
  void _updateMasterCheckboxState() {
    if (selectedType == 'regularization') {
      final eligibleIds = <String>[];
      for (final r in allregularizationrequests) {
        if (_isRegularizationEligibleForBulk(r) && (r.id != null)) {
          eligibleIds.add(r.id!);
        }
      }
      _masterRegularizationChecked = eligibleIds.isNotEmpty && 
          eligibleIds.every((id) => _selectedRegularizationIds.contains(id));
    } else if (selectedType == 'comp-off') {
      final eligibleIds = <String>[];
      for (final r in allcompensatoryOffRequests) {
        if ((r.status ?? '').toLowerCase() == 'pending' && (r.id != null)) {
          eligibleIds.add(r.id!);
        }
      }
      _masterComOffChecked = eligibleIds.isNotEmpty && 
          eligibleIds.every((id) => _selectedComOffIds.contains(id));
    }
  }

  bool isCardSelected(String id) {
    return selectedType == 'regularization'
        ? _selectedRegularizationIds.contains(id)
        : _selectedComOffIds.contains(id);
  }

  void toggleCardSelection(String id, bool selected) {
    if (selectedType == 'regularization') {
      _regularizationSelectionMode = true; 
      if (selected) {
        _selectedRegularizationIds.add(id);
      } else {
        _selectedRegularizationIds.remove(id);
      }
      _updateMasterCheckboxState();
      if (_selectedRegularizationIds.isEmpty) {
        _regularizationSelectionMode = false;
        _masterRegularizationChecked = false;
      }
    } else if (selectedType == 'comp-off') {
      _comOffSelectionMode = true; 
      if (selected) {
        _selectedComOffIds.add(id);
      } else {
        _selectedComOffIds.remove(id);
      }
      _updateMasterCheckboxState();
      if (_selectedComOffIds.isEmpty) {
        _comOffSelectionMode = false;
        _masterComOffChecked = false;
      }
    }
    update([uiUpdate]);
  }

  @override
  void onInit() {
    selectedType = 'regularization';
    super.onInit();
  }
  Map<String, bool> isExpandedMap = {};

  int expandedReasonIndex = -1;
  int expandedCancelIndex = -1;

  bool isCardExpanded(int index) => expandedReasonIndex == index;

  void toggleCardExpansion(int index) {
    if (expandedReasonIndex == index) {
      expandedReasonIndex = -1;
    } else {
      expandedReasonIndex = index;
    }
    update([uiUpdate]);
  }

  void resetCardExpansion() {
    expandedReasonIndex = -1;
    expandedCancelIndex = -1;
    update([uiUpdate]);
  }

  bool isCancelReasonExpanded(int index) => expandedCancelIndex == index;

  void toggleCancelReasonExpansion(int index) {
    if (expandedCancelIndex == index) {
      expandedCancelIndex = -1;
    } else {
      expandedCancelIndex = index;
    }
    update([uiUpdate]);
  }

  @override
  void dispose() {
    expandedReasonIndex = -1;
    expandedCancelIndex = -1;
    super.dispose();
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
        
        if (selectedType == 'regularization' && _selectedRegularizationIds.isNotEmpty) {
          final existingIds = allregularizationrequests
              .map((r) => r.id)
              .where((id) => id != null)
              .cast<String>()
              .toSet();
          _selectedRegularizationIds.retainWhere((id) => existingIds.contains(id));
          
          if (_selectedRegularizationIds.isEmpty) {
            _regularizationSelectionMode = false;
            _masterRegularizationChecked = false;
          } else {
            _updateMasterCheckboxState();
          }
        }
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
        
        if (selectedType == 'comp-off' && _selectedComOffIds.isNotEmpty) {
          final existingIds = allcompensatoryOffRequests
              .map((r) => r.id)
              .where((id) => id != null)
              .cast<String>()
              .toSet();
          _selectedComOffIds.retainWhere((id) => existingIds.contains(id));
          
          if (_selectedComOffIds.isEmpty) {
            _comOffSelectionMode = false;
            _masterComOffChecked = false;
          } else {
            _updateMasterCheckboxState();
          }
        }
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
  Future<void> fetchRegularizationRequests(int page, int limit) async {
    if (isPaginationLoading || !hasMoreData) return;

    await getAllRegulizationRequest(page: page, pageSize: limit);
  }

  Future<void> fetchComOffRequests(int page, int limit) async {
    if (isPaginationLoading || !hasMoreData) return;

    await getAllComOffRequest(page: page, pageSize: limit);
  }

  void setSelectedType(String type) {
    clearSelectionsForCurrentTab();
    
    selectedType = type;
    _selectedStatusByTab[type] = 'pending';
    currentPage = 1;
    hasMoreData = true;
    
    allregularizationrequests.clear();
    allcompensatoryOffRequests.clear();
    
    if (type == 'regularization') {
      getAllRegulizationRequest(page: 1, pageSize: pageSize, reset: true);
    } else if (type == 'comp-off') {
      getAllComOffRequest(page: 1, pageSize: pageSize, reset: true);
    } else if (type == 'leaves') {
      final LeaveRequestController leaveCtrl = Get.find<LeaveRequestController>();
      leaveCtrl.setSelectedStatus('pending');
      leaveCtrl.clearSelections(); 
      leaveCtrl.getAllLeaveRequest();
    }
    update([uiUpdate]);
  }

  void resetToDefaultTab() {
    selectedType = 'regularization';
    currentPage = 1;
    hasMoreData = true;
    allregularizationrequests.clear();
    totalRequests = 0;
    clearSelectionsForCurrentTab();
    update([uiUpdate]);
  }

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

      await getAllRegulizationRequest(
        page: 1,
        pageSize: pageSize,
        reset: true,
      );
      
      update([uiUpdate]);
      
      ToastServices.success(
        "Success",
        "Regularization request $status successfully",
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
    } finally{
      hideLoadingDialog();
    }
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

  Future<String> fetchApproverName(String regularizationId) async {
    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId == null || clientId.isEmpty) {
        return managerName ?? 'Manager not Assigned';
      }

      final response = await _regulationRepo.getRegularizationDetails(
        clientId: clientId,
        regularizationId: regularizationId,
      );

      if (response != null) {
        final approved = response['approved'] ?? 
                        response['Approved'] ?? 
                        response['approver'] ?? 
                        response['Approver'];
        
        if (approved != null) {
          if (approved is Map) {
            final firstName = (approved['first_name'] ?? approved['firstName'] ?? '').toString();
            final lastName = (approved['last_name'] ?? approved['lastName'] ?? '').toString();
            
            String capitalize(String str) {
              if (str.isEmpty) return str;
              return str[0].toUpperCase() + (str.length > 1 ? str.substring(1).toLowerCase() : '');
            }
            
            final formattedFirstName = capitalize(firstName);
            final formattedLastName = capitalize(lastName);
            final approverName = '$formattedFirstName $formattedLastName'.trim();
            
            if (approverName.isNotEmpty && approverName != ' ') {
              return approverName;
            }
          }
          else if (approved is String && approved.isNotEmpty) {
            return approved;
          }
        }
        
        final nameField = response['name'] ?? response['approver_name'] ?? response['approverName'];
        if (nameField != null && nameField is String && nameField.isNotEmpty) {
          return nameField;
        }
      }
      
      final String? storedManagerName = managerName;
      if (storedManagerName != null && storedManagerName.isNotEmpty) {
        return storedManagerName;
      }
      
      return 'Manager not Assigned';
    } catch (e) {
      final String? storedManagerName = managerName;
      if (storedManagerName != null && storedManagerName.isNotEmpty) {
        return storedManagerName;
      }
      return 'Manager not Assigned';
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

  Future<void> bulkApproveSelected() async {
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    if (clientId == null || clientId.isEmpty) {
      ToastServices.error("Error", "Client ID is missing");
      return;
    }
    try {
      showLoadingDialog();
      if (selectedType == 'regularization') {
        final ids = _selectedRegularizationIds.toList();
        if (ids.isEmpty) return;
        await _regulationRepo.updateRegulizationRequest(
          data: {"status": "approved"},
          clientId: clientId,
          ids: ids,
        );
        await getAllRegulizationRequest(page: 1, pageSize: pageSize, reset: true);
      } else if (selectedType == 'comp-off') {
        final ids = _selectedComOffIds.toList();
        if (ids.isEmpty) return;
        await _regulationRepo.updateComOffRequest(
          data: {"status": "approved"},
          clientId: clientId,
          ids: ids,
        );
        await getAllComOffRequest(page: 1, pageSize: pageSize, reset: true);
      }
      clearSelectionsForCurrentTab();
      ToastServices.success("Success", "Requests approved successfully");
    } on DioException catch (e) {
      ToastServices.error('Error', e.message ?? 'Approval failed');
    } catch (_) {
      ToastServices.error('Error', 'Something went wrong. Please try again later!');
    } finally {
      hideLoadingDialog();
    }
  }
}